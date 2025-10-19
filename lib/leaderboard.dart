import 'dart:math';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vokabeltrainer/chatroom.dart';

class Leaderboard extends StatefulWidget {
  const Leaderboard({super.key});

  @override
  State<Leaderboard> createState() => _LeaderboardState();
}

class _LeaderboardState extends State<Leaderboard> {
  int weltLiga = 0;
  String? name;
  String? username;
  List<Player> leaderboard = [];
  List<Player> ligaLeaderboard = [];
  bool isLoading = true;
  int? xp;
  bool ligaGeladen = false;
  List<Player> weltLeaderboard = [];
  List<Player>? randomPlayers;
  int liga = 1;
  Object? playerLeague;
  int? messages;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPrefs();
      _checkSignUp();
      _loadLeaderboard();
      checkWeeklyReward();
      _printTest();
      _loadMessages();
    });
  }

  void change_name() async {
    final prefs = await SharedPreferences.getInstance();
    final controller = TextEditingController();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('enter_name'.tr()),
              content: TextField(
                controller: controller,
                decoration: InputDecoration(hintText: 'your_name'.tr()),
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    if (controller.text.trim().isEmpty) return;

                    final newName = controller.text.trim();
                    final username = prefs.getString('username');

                    if (username == null) {
                      print("Kein gespeicherter Benutzername gefunden.");
                      return;
                    }

                    try {
                      await Supabase.instance.client
                          .from('users')
                          .update({'name': newName}).eq('username', username);

                      await prefs.setString('name', newName);

                      print("Name erfolgreich aktualisiert.");
                      Navigator.pop(dialogContext);
                    } catch (e) {
                      print("Fehler beim Aktualisieren des Namens: $e");
                    }
                  },
                  child: Text('continue'.tr()),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text("cancel".tr()),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _loadMessages() async {
    final prefs = await SharedPreferences.getInstance();
    int readMessages = prefs.getInt('readMessages') ?? 0;

    final response =
        await Supabase.instance.client.from('messages').select('username');

    setState(() {
      messages =
          List<Map<String, dynamic>>.from(response).length - readMessages;
      isLoading = false;
    });
    print('test: $messages');
  }

  Future<void> _printTest() async {
    int result = await checkUserIds();
    print("-_-_- $result");
  }

  Future<int> checkUserIds() async {
    final userIds =
        await Supabase.instance.client.from('users').select('league');

    Map<int, int> frequencyMap = {};

    for (var userId in userIds) {
      int leagueId = userId['league'];
      frequencyMap[leagueId] = (frequencyMap[leagueId] ?? 0) + 1;
    }

    int i = 1;
    while (true) {
      if (frequencyMap[i] == null || frequencyMap[i]! < 20) {
        print('-_-_- Zahl $i kommt weniger als 20 mal vor');
        return i;
      }
      i++;
    }
  }

  int _getWeekNumber(DateTime date) {
    final firstDayOfYear = DateTime(date.year, 1, 1);
    final daysOffset = firstDayOfYear.weekday - 1;
    final firstMonday = firstDayOfYear.subtract(Duration(days: daysOffset));
    final difference = date.difference(firstMonday).inDays;
    return (difference / 7).ceil();
  }

  Future<void> checkWeeklyReward() async {
    final prefs = await SharedPreferences.getInstance();
    final supabase = Supabase.instance.client;

    try {
      final response = await supabase.rpc('get_current_time');
      final serverNow = DateTime.parse(response.toString());

      final weekKey = '${serverNow.year}-W${_getWeekNumber(serverNow)}';
      print("Aktuelle Woche: $weekKey");

      final lastRewardedWeek = prefs.getString('lastRewardedWeek');
      print("Letzte belohnte Woche: $lastRewardedWeek");

      final userIndex = leaderboard.indexWhere((p) => p.username == username);

      if (lastRewardedWeek != weekKey && userIndex != -1 && userIndex < 7) {
        await giveWeeklyReward();
        await prefs.setString('lastRewardedWeek', weekKey);
        print("Belohnung gegeben für Woche $weekKey");
      } else {
        print("Bereits belohnt oder nicht in Top 7");
      }
    } catch (e) {
      print("Fehler beim Abrufen der Serverzeit: $e");
    }
  }

  Future<void> giveWeeklyReward() async {
    final prefs = await SharedPreferences.getInstance();

    final currentGems = prefs.getInt('gems') ?? 0;
    await prefs.setInt('gems', currentGems + 250);
    print('Wöchentliche Belohnung gegeben');

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text("🏆 Wöchentliche Belohnung erhalten! (+250 Gems)"),
      duration: Duration(seconds: 2),
    ));
  }

  Future<void> _loadPrefs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    xp = prefs.getInt('xp') ?? 0;
    final savedUsername = prefs.getString('username');

    if (savedUsername != null) {
      await Supabase.instance.client
          .from('users')
          .update({'score': xp}).eq('username', savedUsername);
    }
  }

  Future<void> _checkSignUp() async {
    final prefs = await SharedPreferences.getInstance();

    if (!prefs.containsKey('name') || !prefs.containsKey('username')) {
      await _showNameDialog(context);
    }

    setState(() {
      name = prefs.getString('name');
      username = prefs.getString('username');
    });
  }

  Future<void> _loadLeaderboard() async {
    try {
      final response = await Supabase.instance.client
          .from('users') // Deine Tabelle
          .select('name, username, score') // Felder
          .order('score', ascending: false) // Sortierung
          .limit(100); // Die Top 100 Einträge

      // Debugging: Antwort auf der Konsole ausgeben
      print("Response: $response");

      if (response != null && response is List) {
        setState(() {
          leaderboard = response.map((data) => Player.fromMap(data)).toList();
          isLoading = false;
        });
      } else {
        print("Keine Daten gefunden oder Antwortformat ist unerwartet.");
      }
    } catch (e) {
      print("Fehler beim Laden der Bestenliste: $e");
    }
  }

  Future<void> _loadLigaLeaderboard() async {
    final currentList = weltLiga == 0 ? leaderboard : ligaLeaderboard;
    final player = currentList.indexWhere((p) => p.username == username);

    final playerResponse = await Supabase.instance.client
        .from('users')
        .select('league')
        .eq('username', username as Object)
        .single(); // Holt genau einen Datensatz

    final index = currentList.indexWhere((p) => p.username == username);

    playerLeague = await playerResponse['league'];

    try {
      final response = await Supabase.instance.client
          .from('users') // Deine Tabelle
          .select('name, username, score')
          .eq('league', playerLeague!)
          .order('score', ascending: false);

      // Debugging: Antwort auf der Konsole ausgeben
      print("Response: $response");

      if (response != null && response is List) {
        setState(() {
          ligaLeaderboard =
              response.map((data) => Player.fromMap(data)).toList();
          isLoading = false;
        });
      } else {
        print("Keine Daten gefunden oder Antwortformat ist unerwartet.");
      }
    } catch (e) {
      print("Fehler beim Laden der Bestenliste: $e");
    }
  }

  Future<void> _showNameDialog(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final controller = TextEditingController();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('enter_name'.tr()),
              content: TextField(
                controller: controller,
                decoration: InputDecoration(hintText: 'your_name'.tr()),
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    if (controller.text.trim().isEmpty) return;

                    final inputName = controller.text.trim();
                    String baseUsername =
                        inputName.toLowerCase().replaceAll(' ', '_');
                    String newUsername = baseUsername;
                    int suffix = 1;

                    final existingUsers = await Supabase.instance.client
                        .from('users')
                        .select('username');

                    final existingUsernames = (existingUsers as List)
                        .map((e) => e['username'].toString())
                        .toSet();

                    while (existingUsernames.contains(newUsername)) {
                      newUsername = '$baseUsername\_$suffix';
                      suffix++;
                    }

                    await prefs.setString('name', inputName);
                    await prefs.setString('username', newUsername);

                    int result = await checkUserIds();

                    try {
                      final response =
                          await Supabase.instance.client.from('users').insert([
                        {
                          'name': inputName,
                          'username': newUsername,
                          'score': xp,
                          'league': result,
                        }
                      ]).select(); // `.select()` hinzufügen, um eine Antwort sicherzustellen

                      print("Insert Response: $response");

                      if (response == null) {
                        print("Supabase hat keine Antwort zurückgegeben!");
                        return;
                      }
                      Navigator.pop(dialogContext);
                    } catch (e) {
                      print("Exception aufgetreten: $e");
                    }
                  },
                  child: Text('continue'.tr()),
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.resolveWith<Color>(
                      (Set<WidgetState> states) {
                        return Colors.blue; // Standardfarbe
                      },
                    ),
                    foregroundColor: WidgetStateProperty.resolveWith<Color>(
                      (Set<WidgetState> states) {
                        return Colors.white; // Standardfarbe
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double spacing = 16;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'leaderboard'.tr(),
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : name == null || username == null
              ? const Center(child: CircularProgressIndicator())
              : Stack(
                  children: [
                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              const SizedBox(height: 24),
                              DefaultTabController(
                                length: 2,
                                initialIndex: weltLiga,
                                child: Column(
                                  children: [
                                    TabBar(
                                      onTap: (index) {
                                        setState(() {
                                          weltLiga = index;
                                          isLoading = true;
                                        });

                                        if (index == 1 && !ligaGeladen) {
                                          _loadLigaLeaderboard(); // Liga leaderboard laden
                                          setState(() {
                                            ligaGeladen = true;
                                          });
                                        } else {
                                          _loadLeaderboard(); // Welt leaderboard laden
                                        }
                                      },
                                      tabs: [
                                        Tab(text: '🌍 ${'world'.tr()}'),
                                        Tab(text: '🏆 ${'liga'.tr()}'),
                                      ],
                                      labelColor: Colors.blue,
                                      unselectedLabelColor: Colors.grey,
                                      indicatorColor: Colors.blue,
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                              if ((weltLiga == 0
                                      ? leaderboard
                                      : ligaLeaderboard)
                                  .any((p) => p.username == username))
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Text(
                                    "${'you_are_place'.tr()} ${((weltLiga == 0 ? leaderboard : ligaLeaderboard).indexWhere((p) => p.username == username) + 1)}"
                                    "${((weltLiga == 0 ? leaderboard : ligaLeaderboard).indexWhere((p) => p.username == username) + 1) == 1 ? 'st'.tr() : ((weltLiga == 0 ? leaderboard : leaderboard).indexWhere((p) => p.username == username) + 1) == 2 ? 'nd'.tr() : ((weltLiga == 0 ? leaderboard : leaderboard).indexWhere((p) => p.username == username) + 1) == 3 ? 'rd'.tr() : 'th'.tr()} "
                                    "${'place'.tr()} ${'of'.tr()} ${(weltLiga == 0 ? leaderboard.length : ligaLeaderboard.length)}",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.green,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: (weltLiga == 0
                                ? leaderboard.length
                                : ligaLeaderboard.length),
                            itemBuilder: (context, index) {
                              final currentList =
                                  weltLiga == 0 ? leaderboard : ligaLeaderboard;
                              final player = currentList[index];
                              final isYou = player.username == username;
                              final isTop7 = index < 7;

                              return GestureDetector(
                                onTap: () {
                                  if (isYou) {
                                    change_name();
                                  } else {
                                    print("playerscore: ${currentList[0].score}");
                                  }
                                },
                                child: Card(
                                  color: isYou ? Colors.green[100] : null,
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  child: ListTile(
                                    leading: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CircleAvatar(
                                          backgroundColor: weltLiga == 0
                                              ? Colors.blue
                                              : Colors.red,
                                          child: Text(
                                            player.username[0].toUpperCase(),
                                            style: const TextStyle(
                                                color: Colors.white),
                                          ),
                                        ),
                                      ],
                                    ),
                                    title: Text(
                                      player.name +
                                          (isYou ? " (${'you'.tr()})" : ""),
                                      style: TextStyle(
                                        fontWeight: isYou
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        color: isYou ? Colors.black : null,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${'xp'.tr()}: ${player.score}',
                                      style: TextStyle(color: Colors.grey[600]),
                                    ),
                                    trailing: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (isTop7)
                                          Transform.translate(
                                            offset: const Offset(35, -15),
                                            child: SizedBox(
                                              width: 50,
                                              child: Row(
                                                children: [
                                                  Container(
                                                    width: 50,
                                                    padding:
                                                        const EdgeInsets.all(4),
                                                    decoration: BoxDecoration(
                                                      color: Colors.blue,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                    ),
                                                    child: Row(
                                                      children: [
                                                        Icon(Icons.diamond,
                                                            color: Colors.white,
                                                            size: 16),
                                                        const SizedBox(
                                                            width: 4),
                                                        Text(
                                                          '250',
                                                          style:
                                                              const TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 12,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        Text(
                                          "#${index + 1}",
                                          style: TextStyle(
                                              color: Colors.grey[600]),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    if (weltLiga == 1)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Stack(
                            children: [
                              ElevatedButton(
                                onPressed: () async {
                                  final currentList = weltLiga == 0
                                      ? leaderboard
                                      : ligaLeaderboard;
                                  final player = currentList.indexWhere(
                                      (p) => p.username == username);

                                  final playerResponse = await Supabase
                                      .instance.client
                                      .from('users')
                                      .select('league')
                                      .eq('username', username as Object)
                                      .single();

                                  final index = currentList.indexWhere(
                                      (p) => p.username == username);

                                  playerLeague = await playerResponse['league'];

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ChatRoomPage(
                                        username: username!,
                                        leagueId: playerLeague as int,
                                      ),
                                    ),
                                  );
                                },
                                style: ButtonStyle(
                                  iconColor: WidgetStateProperty.all<Color>(
                                      Colors.white),
                                  backgroundColor:
                                      WidgetStateProperty.all<Color>(
                                          Colors.blueAccent),
                                ),
                                child: const Icon(Icons.chat),
                              ),
                              Positioned(
                                right: 0,
                                top: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 20,
                                    minHeight: 20,
                                  ),
                                  child: Text(
                                    (messages ?? 0)
                                        .toString(), // <- Ersetze das mit deiner Benachrichtigungszahl
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                  ],
                ),
    );
  }
}

class Player {
  final String name;
  final String username;
  final int score;

  Player({required this.name, required this.username, required this.score});

  // Factory method to create a Player from a map (Supabase response)
  factory Player.fromMap(Map<String, dynamic> data) {
    return Player(
      name: data['name'],
      username: data['username'],
      score: data['score'],
    );
  }
}