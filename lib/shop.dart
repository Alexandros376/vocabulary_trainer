import 'dart:async';
import 'dart:ui';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ntp/ntp.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vokabeltrainer/chest_closed.dart';
import 'package:vokabeltrainer/gem_animation.dart';
import 'dart:math';
import 'package:vokabeltrainer/reward.dart';
import 'dart:convert';

class Shop extends StatefulWidget {
  final bool isDarkMode;

  const Shop({
    super.key,
    required this.isDarkMode,
  });

  @override
  State<Shop> createState() => _ShopState();
}

Color getPrimaryColor(bool isDarkMode) {
  return isDarkMode ? Colors.grey[800]! : Colors.blueAccent;
}

class _ShopState extends State<Shop> {
  late Timer _loopTimer;
  bool _isExpanded = false;
  int? gems = 0;
  int? chests;
  bool opened1 = false;
  bool? isOpen1;
  bool? isOpen2;
  DateTime? twoHoursLater1;
  DateTime? openingDate1;
  Duration? difference1;
  bool opened2 = false;
  DateTime? openingDate2;
  DateTime? twoHoursLater2;
  Duration? difference2;
  QuestSystem questSystem = QuestSystem();
  late Quest currentQuest1;
  late Quest currentQuest2;
  late Quest currentQuest3;
  bool quest1Erledigt = false;
  bool erledigt1 = false;
  bool quest2Erledigt = false;
  bool erledigt2 = false;
  bool quest3Erledigt = false;
  bool erledigt3 = false;
  bool showAnimation = false;
  final Random random = Random();
  final List<QuestItem> itemPool = [
    QuestItem(
        icon: Icons.flash_on,
        factor: 2,
        description: 'Bonus rewards',
        price: 35), // Doppel rewards für 15 min
    QuestItem(
      icon: Icons.ac_unit,
      factor: 3,
      description: 'Time Freeze',
      price: 25,
    ),
    // QuestItem(icon: Icons.star, factor: 3, description: 'Power Boost', price: 20), // weiß noch nicht
    QuestItem(
        icon: Icons.shield,
        factor: 1,
        description: 'Shield',
        price:
            30), // popt up wenn man einen Fehler macht - Fehler wird verziehen
    QuestItem(
        icon: Icons.lightbulb, factor: 2, description: 'Word Tip', price: 40),
    QuestItem(
        icon: Icons.timer, factor: 1, description: 'Time booster', price: 45),
    QuestItem(
        icon: Icons.local_fire_department,
        factor: 2,
        description: 'Super Combo',
        price: 40), // 3 fach xp für 100% Trainings
    QuestItem(icon: Icons.diamond, factor: 1, description: '30 Gems', price: 0),
  ];

  List<QuestItem>? dailyItems;

  List<QuestItem> getRandomDailyItems() {
    itemPool.shuffle();
    return itemPool.take(6).toList();
  }

  Map<QuestItem, double> _itemOpacities = {};

  int? freezes;
  int? bonus_reward;
  int? shield;
  int? wordHint;
  int? chest_boosters;
  int? super_combo;

  List<int>? chestItems;

  bool isSlot1 = false;
  bool isSlot2 = false;

  Timer? countdownTimer;
  Duration remainingTime = Duration.zero;
  int _loopSeconds = 0;
  // Dieser _targetTime wird nicht weiter verwendet, aber bleibt als "alte Funktion" erhalten
  DateTime _targetTime = DateTime.now().add(Duration(seconds: 20));
  late Timer _timer;
  DateTime _now = DateTime.now();

  // isAd

  @override
  void initState() {
    super.initState();
    placeChests();
    chestprefs();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        getTime();
      });
    });

    // Loop-Timer, der jede Sekunde prüft, ob die Zielzeit erreicht ist.
    _loopTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        _loopSeconds++;
      });

      // Prüfe, ob die erste Box abgelaufen ist
      if (twoHoursLater1 != null) {
        Duration diff = twoHoursLater1!.difference(_now);
        if (diff.inSeconds <= 0) {
          setState(() {
            isOpen1 = true;
          });
          // _loopTimer.cancel(); // Stopp den Timer, wenn das Ziel erreicht ist
          twoHoursLater1 = null;
          setIsOpen(1);
        }
      }

      // Prüfe, ob die zweite Box abgelaufen ist
      if (twoHoursLater2 != null) {
        Duration diff = twoHoursLater2!.difference(_now);
        if (diff.inSeconds <= 0) {
          setState(() {
            isOpen2 = true;
          });
          setIsOpen(2);
          // claimBox2(); // Sofort den Reward beanspruchen
        }
      }
    });
    currentQuest1 = questSystem.getRandomQuest();
    currentQuest2 = questSystem.getRandomQuest();
    currentQuest3 = questSystem.getRandomQuest();
    getNewQuest();
    loadAssets();
    questStatusChecken();
    setupDailyItems();
    print('Daily Items: $dailyItems');
  }

  @override
  void dispose() {
    super.dispose();
    _timer.cancel();
    _loopTimer.cancel();
  }

  void getTime() async {
    _now = await getNow();
  }

  Future<DateTime> getNow() async {
    DateTime now = await NTP.now();
    return now;
  }

  Future<void> setIsOpen(x) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (x == 1) {
      prefs.setBool('isOpen1', true);
    } else if (x == 2) {
      prefs.setBool('isOpen2', true);
    } else {
      print('fehler...');
    }
  }

  Future<void> chestprefs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    opened1 = prefs.getBool('opened1') ?? false;
    opened2 = prefs.getBool('opened2') ?? false;

    String? openingDate1String = prefs.getString('openingDate1');
    String? twoHoursLater1String = prefs.getString('twoHoursLater1');
    String? openingDate2String = prefs.getString('openingDate2');
    String? twoHoursLater2String = prefs.getString('twoHoursLater2');

    if (openingDate1String != null) {
      openingDate1 = DateTime.parse(openingDate1String);
    }
    if (twoHoursLater1String != null) {
      twoHoursLater1 = DateTime.parse(twoHoursLater1String);
    }
    if (openingDate2String != null) {
      openingDate2 = DateTime.parse(openingDate2String);
    }
    if (twoHoursLater2String != null) {
      twoHoursLater2 = DateTime.parse(twoHoursLater2String);
    }
  }

  Future<void> boostChests() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    chest_boosters = await prefs.getInt('chest_boosters') ?? 0;
    print("testhallo");

    setState(() async {
      // 1 Stunde abziehen
      twoHoursLater1 = twoHoursLater1!.subtract(Duration(minutes: 30));
      twoHoursLater2 = twoHoursLater2!.subtract(Duration(minutes: 30));

      prefs.setString('twoHoursLater1', twoHoursLater1!.toIso8601String());
      prefs.setString('twoHoursLater2', twoHoursLater2!.toIso8601String());
      prefs.setInt('chest_boosters', chest_boosters! - 1);
      chest_boosters = prefs.getInt('chest_boosters') ?? 0;

      // Optional: Wenn Zeit jetzt abgelaufen ist, direkt öffnen
      if (twoHoursLater1!.isBefore(await NTP.now())) {
        isOpen1 = true;
        isOpen2 = true;
      }
    });
  }

  Future<void> openBox1() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    openingDate1 = await NTP.now();
    twoHoursLater1 = openingDate1!.add(Duration(hours: 2));
    difference1 = twoHoursLater1!.difference(_now);

    // Speichern der Zeiten
    await prefs.setString('openingDate1', openingDate1!.toIso8601String());
    await prefs.setString('twoHoursLater1', twoHoursLater1!.toIso8601String());
    await prefs.setBool('opened1', true);

    setState(() {
      opened1 = true;
    });
  }

  Future<void> openBox2() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    openingDate2 = await NTP.now();
    twoHoursLater2 = openingDate2!.add(Duration(hours: 2));
    difference2 = twoHoursLater2!.difference(_now);

    // Speichern der Zeiten
    await prefs.setString('openingDate2', openingDate2!.toIso8601String());
    await prefs.setString('twoHoursLater2', twoHoursLater2!.toIso8601String());
    await prefs.setBool('opened2', true);

    setState(() {
      opened2 = true;
    });
  }

  // -------- Chests ---------
  Future<void> placeChests() async {
    print("isSlot");

    final prefs = await SharedPreferences.getInstance();

    int chests = prefs.getInt('chests') ?? 0;
    bool tempIsSlot1 = prefs.getBool('isSlot1') ?? false;
    bool tempIsSlot2 = prefs.getBool('isSlot2') ?? false;

    print("chests: $chests");

    if (chests <= 0) {
      prefs.setInt('chests', 0);
      // return;
    } else {
      if (chests == 1) {
        if (tempIsSlot2) {
        } else {
          prefs.setBool('isSlot1', true);
        }
      }
      if (chests == 2) {
        // if (tempIsSlot2) {
        prefs.setBool('isSlot2', true);
        // } else {
        prefs.setBool('isSlot2', true);
        prefs.setBool('isSlot1', true);
        // }
      }
      if (chests != 2 && chests != 1) {
        prefs.setBool('isSlot2', false);
        prefs.setBool('isSlot1', false);
      }
    }
    setState(() {
      isSlot1 = prefs.getBool('isSlot1') ?? false;
      isSlot2 = prefs.getBool('isSlot2') ?? false;
    });

    print("isSlot1: $isSlot1");
    print("isSlot2: $isSlot2");
  }
  // -------- Chests ---------

  Future<void> setupDailyItems() async {
    final prefs = await SharedPreferences.getInstance();
    final String? lastReset = prefs.getString('lastResetDate');

    if (lastReset != null) {
      final lastResetDate = DateTime.parse(lastReset);
      final now = await NTP.now();

      if (now.year == lastResetDate.year &&
          now.month == lastResetDate.month &&
          now.day == lastResetDate.day) {
        final items = await loadDailyItems();
        print('LOAD DAILY ITEMS: $items'); // HIER
        setState(() {
          dailyItems = items;
        });
        return;
      }
    }

    // Andernfalls neue Items generieren und speichern
    final items = getRandomDailyItems();
    await saveDailyItems(items);
    setState(() {
      dailyItems = items;
    });
    print('DAILY ITEMS LOADED: ${dailyItems?.length}');
  }

  Future<void> saveDailyItems(List<QuestItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> itemJson =
        items.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList('dailyItems', itemJson);
    await prefs.setString('lastResetDate', (await NTP.now()).toIso8601String());
    print('SAVED ITEMS: $itemJson');
  }

  Future<List<QuestItem>> loadDailyItems() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? itemJson = prefs.getStringList('dailyItems');
    if (itemJson == null) return [];

    return itemJson.map((str) {
      final Map<String, dynamic> json = jsonDecode(str);
      return QuestItem.fromJson(json);
    }).toList();
  }

  Map<String, dynamic> eval(String str) {
    str = str
        .replaceAll('{', '{"')
        .replaceAll(': ', '": ')
        .replaceAll(', ', ', "')
        .replaceAll('": "', '": "');
    return Map<String, dynamic>.from(
        Uri.splitQueryString(str.replaceAll('"', '').replaceAll(', ', '&')));
  }

  Future<void> claimReward(int gems, int card) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    setState(() async {
      int currentGems = prefs.getInt('gems') ?? 0;

      // await prefs.setString('currentQuestTitle3', currentQuest3.title);

      String erledigtKey = 'erledigt$card';
      await prefs.setBool(erledigtKey, true);
      await prefs.setInt('gems', currentGems + gems);
      bool erledigtStatus = prefs.getBool(erledigtKey) ?? false;
      int updatedGems = prefs.getInt('gems') ?? 0;
      setState(() {
        prefs.setBool(erledigtKey, true);

        if (erledigtKey == 'erledigt1') {
          erledigt1 = true;
        }
        if (erledigtKey == 'erledigt2') {
          erledigt2 = true;
        }
        if (erledigtKey == 'erledigt3') {
          erledigt3 = true;
        }
      });
    });
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Reward(
          combo: 0,
          is_reward_booster_on: false,
          Trainingsart: 70,
          xp: false,
          setName: "",
          gems: true,
          step: false,
          streak: false,
          chest: false,
          rounds: 1,
          plusStreak: false,
          word_hint: false,
          give_super_combo: false,
          give_time_booster: false,
          give_word_tip: false,
          give_shield: false,
          give_time_freeze: false,
          give_reward_booster: false,
        ),
      ),
    );

    setState(() {
      showAnimation = true; // Animation aktivieren
    });

    // Verzögerung für die Animation
    await Future.delayed(Duration(seconds: 2));

    setState(() {
      showAnimation = false; // Animation deaktivieren nach der Verzögerung
    });
  }

  Future<void> questStatusChecken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print('statuslol: lol');

    String quest1_name = prefs.getString('currentQuestTitle1') ?? '';
    String quest2_name = prefs.getString('currentQuestTitle2') ?? '';
    String quest3_name = prefs.getString('currentQuestTitle3') ?? '';

    int stepsToday = prefs.getInt('stepsToday') ?? 0;
    int wordsLearnedToday = prefs.getInt('wordsLearnedToday') ?? 0;
    int diagrammGestern = prefs.getInt('spot6') ?? 0;
    int diagrammHeute = prefs.getInt('spot7') ?? 0;
    int lessonsToday = prefs.getInt('lessonsToday') ?? 0;
    int newVocabsToday = prefs.getInt('newVocabsToday') ?? 1;
    bool firstTry = prefs.getBool('realFirstTry') ?? false;
    int timeTrainingToday = prefs.getInt('timeTrainingToday') ?? 0;

    if (quest1_name == 'Ready, SET, go!') {
      if (stepsToday >= 8) {
        quest1Erledigt = true;
      }
    }
    if (quest2_name == 'Ready, SET, go!') {
      if (stepsToday >= 8) {
        quest2Erledigt = true;
      }
    }
    if (quest3_name == 'Ready, SET, go!') {
      if (stepsToday >= 8) {
        quest3Erledigt = true;
      }
    }

    if (quest1_name == 'Lerne 10 NEUE Wörter') {
      if (wordsLearnedToday >= 10) {
        quest1Erledigt = true;
      }
    }
    if (quest2_name == 'Lerne 10 NEUE Wörter') {
      if (wordsLearnedToday >= 10) {
        quest2Erledigt = true;
      }
    }
    if (quest3_name == 'Lerne 10 NEUE Wörter') {
      if (wordsLearnedToday >= 10) {
        quest3Erledigt = true;
      }
    }

    if (quest1_name == 'Immer besser werden') {
      if (diagrammHeute > diagrammGestern) {
        quest1Erledigt = true;
      }
    }
    if (quest2_name == 'Immer besser werden') {
      if (diagrammHeute > diagrammGestern) {
        quest2Erledigt = true;
      }
    }
    if (quest3_name == 'Immer besser werden') {
      if (diagrammHeute > diagrammGestern) {
        quest3Erledigt = true;
      }
    }

    if (quest1_name == '10-fach hält am besten') {
      if (lessonsToday >= 10) {
        quest1Erledigt = true;
      }
    }
    if (quest2_name == '10-fach hält am besten') {
      if (lessonsToday >= 10) {
        quest2Erledigt = true;
      }
    }
    if (quest3_name == '10-fach hält am besten') {
      if (lessonsToday >= 10) {
        quest3Erledigt = true;
      }
    }

    // 3 lektionen auf Zeit
    if (quest1_name == 'Sprinten') {
      if (timeTrainingToday >= 3) {
        quest1Erledigt = true;
      }
    }
    if (quest2_name == 'Sprinten') {
      if (timeTrainingToday >= 3) {
        quest2Erledigt = true;
      }
    }
    if (quest3_name == 'Sprinten') {
      if (timeTrainingToday >= 3) {
        quest3Erledigt = true;
      }
    }

    // 15 Vokabeln einschreiben

    if (quest1_name == 'Offen für alles') {
      if (newVocabsToday >= 15) {
        quest1Erledigt = true;
      }
    }
    if (quest2_name == 'Offen für alles') {
      if (newVocabsToday >= 15) {
        quest2Erledigt = true;
      }
    }
    if (quest3_name == 'Offen für alles') {
      if (newVocabsToday >= 15) {
        quest3Erledigt = true;
      }
    }

    // Lektion am 1. Versuch

    if (quest1_name == 'First Try!') {
      if (firstTry == true) {
        quest1Erledigt = true;
        prefs.remove('realFirstTry');
      }
    }
    if (quest2_name == 'First Try!') {
      if (firstTry == true) {
        quest2Erledigt = true;
        prefs.remove('realFirstTry');
      }
    }
    if (quest3_name == 'First Try!') {
      if (firstTry == true) {
        quest3Erledigt = true;
        prefs.remove('realFirstTry');
      }
    }
  }

  Future<void> getNewQuest() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    DateTime now = DateTime.now();
    String lastQuestCheckString = prefs.getString('LastQuestCheck') ?? '';
    DateTime lastQuestCheck = lastQuestCheckString.isNotEmpty
        ? DateTime.parse(lastQuestCheckString)
        : now.subtract(Duration(days: 1));

    // Tag vergangen?
    if (now.difference(lastQuestCheck).inHours >= 24) {
      await prefs.setBool('erledigt1', false);
      erledigt1 = prefs.getBool('erledigt1') ?? false;

      await prefs.setBool('erledigt2', false);
      erledigt2 = prefs.getBool('erledigt2') ?? false;

      await prefs.setBool('erledigt3', false);
      erledigt3 = prefs.getBool('erledigt3') ?? false;

      await prefs.setInt('wordsLearnedToday', 0);
      //erledigt1 und quest1Erledigt
      print('statuslol: 1');
      // Prüfe auf mindestens 24 Stunden statt `inDays`
      List<Quest> availableQuests = questSystem.getAllQuests();
      prefs.setInt(
          'questDayCounter', await prefs.getInt('questDayCounter') ?? 0 + 1);

      if (availableQuests.length < 3) {
        print("Nicht genug eindeutige Quests");
        return;
      }

      availableQuests.shuffle();
      Quest quest1 = availableQuests[0];
      Quest quest2 = availableQuests[1];
      Quest quest3 = availableQuests[2];

      int attempt = 0;
      while (quest1.title == quest2.title ||
          quest1.title == quest3.title ||
          quest2.title == quest3.title) {
        print("Duplikat gefunden! Versuche neu zu mischen...");
        attempt++;
        availableQuests.shuffle();
        quest1 = availableQuests[0];
        quest2 = availableQuests[1];
        quest3 = availableQuests[2];

        if (attempt > 10) {
          print('Zu viele Duplikate, versuche es später erneut.');
          return;
        }
      }

      // Speichern, aber **außerhalb von `setState()`**
      await prefs.setString('currentQuestTitle1', quest1.title);
      await prefs.setString('currentQuestTitle2', quest2.title);
      await prefs.setString('currentQuestTitle3', quest3.title);
      await prefs.setString(
          'LastQuestCheck', now.toIso8601String()); // **WICHTIG**

      setState(() {
        currentQuest1 = quest1;
        currentQuest2 = quest2;
        currentQuest3 = quest3;
      });

      print(
          "Neue Quests generiert: ${currentQuest1.title}, ${currentQuest2.title}, ${currentQuest3.title}");
    } else {
      print('statuslol: 2');
      // Gespeicherte Quests abrufen
      setState(() {
        currentQuest1 = questSystem.questPool.firstWhere(
          (quest) => quest.title == prefs.getString('currentQuestTitle1'),
          orElse: () =>
              Quest(title: "Standard-Quest 1", description: "", price: 0),
        );

        currentQuest2 = questSystem.questPool.firstWhere(
          (quest) => quest.title == prefs.getString('currentQuestTitle2'),
          orElse: () =>
              Quest(title: "Standard-Quest 2", description: "", price: 0),
        );

        currentQuest3 = questSystem.questPool.firstWhere(
          (quest) => quest.title == prefs.getString('currentQuestTitle3'),
          orElse: () =>
              Quest(title: "Standard-Quest 3", description: "", price: 0),
        );
      });

      print(
          "Bereits gespeicherte Quests geladen: ${currentQuest1.title}, ${currentQuest2.title}, ${currentQuest3.title}");
    }
  }

  void cantReplace(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("sorry".tr()),
          content: Text("quest_replace_only_once".tr()),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Fenster schließen
              },
              child: Text("ok".tr()),
            ),
          ],
        );
      },
    );
  }

  void noMoney(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("sorry".tr()),
          content: Text("not_enough_gems".tr()),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Fenster schließen
                Navigator.of(context).pop();
              },
              child: Text("ok".tr()),
            ),
          ],
        );
      },
    );
  }

  Future<void> replaceDialog1(BuildContext context) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("really_replace"),
          content: Text("costs_15_gems".tr()),
          actions: <Widget>[
            TextButton(
              onPressed: () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                int gems = prefs.getInt('gems') ?? 0;
                DateTime now = DateTime.now();
                if (gems >= 15) {
                  setState(() {
                    Quest quest1_before = currentQuest1;
                    do {
                      currentQuest1 = questSystem.getRandomQuest();
                    } while (quest1_before == currentQuest1 ||
                        currentQuest1 == currentQuest2 ||
                        currentQuest1 == currentQuest3);
                  });
                  setState(() async {
                    await prefs.setString(
                        'currentQuestTitle1', currentQuest1.title);
                    await prefs.setString(
                        'lastReplaced', now.toIso8601String());
                  });
                  prefs.setInt('gems', gems - 15);
                  Navigator.of(context).pop(); // Fenster schließen
                } else {
                  noMoney(context);
                }
                Navigator.of(context).pop();
              },
              child: Text("ok".tr()),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Fenster schließen
              },
              child: Text("cancel".tr()),
            ),
          ],
        );
      },
    );
  }

  Future<void> replaceDialog2(BuildContext context) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("really_replace".tr()),
          content: Text("costs_15_gems".tr()),
          actions: <Widget>[
            TextButton(
              onPressed: () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                int gems = prefs.getInt('gems') ?? 0;
                DateTime now = DateTime.now();
                if (gems >= 15) {
                  setState(() {
                    Quest quest2_before = currentQuest2;
                    do {
                      currentQuest2 = questSystem.getRandomQuest();
                    } while (quest2_before == currentQuest2 ||
                        currentQuest2 == currentQuest1 ||
                        currentQuest2 == currentQuest3);
                  });
                  setState(() async {
                    await prefs.setString(
                        'currentQuestTitle2', currentQuest2.title);
                    await prefs.setString(
                        'lastReplaced', now.toIso8601String());
                  });
                  prefs.setInt('gems', gems - 15);
                  Navigator.of(context).pop(); // Fenster schließen
                } else {
                  noMoney(context);
                }
                Navigator.of(context).pop();
              },
              child: Text("ok".tr()),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Fenster schließen
              },
              child: Text("cancel".tr()),
            ),
          ],
        );
      },
    );
  }

  Future<void> replaceDialog3(BuildContext context) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("really_replace".tr()),
          content: Text("costs_15_gems".tr()),
          actions: <Widget>[
            TextButton(
              onPressed: () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                int gems = prefs.getInt('gems') ?? 0;
                DateTime now = DateTime.now();
                if (gems >= 15) {
                  setState(() {
                    Quest quest3_before = currentQuest3;
                    do {
                      currentQuest3 = questSystem.getRandomQuest();
                    } while (quest3_before == currentQuest3 ||
                        currentQuest3 == currentQuest2 ||
                        currentQuest3 == currentQuest1);
                  });
                  setState(() async {
                    await prefs.setString(
                        'currentQuestTitle3', currentQuest3.title);
                    await prefs.setString(
                        'lastReplaced', now.toIso8601String());
                  });
                  prefs.setInt('gems', gems - 15);
                  Navigator.of(context).pop(); // Fenster schließen
                } else {
                  noMoney(context);
                }
                Navigator.of(context).pop();
              },
              child: Text("ok".tr()),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Fenster schließen
              },
              child: Text("cancel".tr()),
            ),
          ],
        );
      },
    );
  }

  Future<void> replaceQuest1() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    DateTime now = DateTime.now();
    String lastReplacedString = prefs.getString('lastReplaced') ?? '';
    DateTime lastReplaced = lastReplacedString.isNotEmpty
        ? DateTime.parse(lastReplacedString)
        : now.subtract(Duration(days: 1));

    if (now.difference(lastReplaced).inHours >= 24) {
      replaceDialog1(context);
    } else {
      cantReplace(context);
    }
  }

  Future<void> replaceQuest2() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    DateTime now = DateTime.now();
    String lastReplacedString = prefs.getString('lastReplaced') ?? '';
    DateTime lastReplaced = lastReplacedString.isNotEmpty
        ? DateTime.parse(lastReplacedString)
        : now.subtract(Duration(days: 1));

    if (now.difference(lastReplaced).inHours >= 24) {
      replaceDialog2(context);
    } else {
      cantReplace(context);
    }
  }

  Future<void> replaceQuest3() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    DateTime now = DateTime.now();
    String lastReplacedString = prefs.getString('lastReplaced') ?? '';
    DateTime lastReplaced = lastReplacedString.isNotEmpty
        ? DateTime.parse(lastReplacedString)
        : now.subtract(Duration(days: 1));

    if (now.difference(lastReplaced).inHours >= 24) {
      replaceDialog3(context);
    } else {
      cantReplace(context);
    }
  }

  Future<void> loadAssets() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    gems = prefs.getInt('gems') ?? 0;
    chests = prefs.getInt('chests') ?? 0;
    print('chests2: $chests');
    opened1 = prefs.getBool('opened1') ?? false;
    opened2 = prefs.getBool('opened2') ?? false;
    isOpen1 = prefs.getBool('isOpen1') ?? false;
    isOpen2 = prefs.getBool('isOpen2') ?? false;
    erledigt1 = prefs.getBool('erledigt1') ?? false;
    erledigt2 = prefs.getBool('erledigt2') ?? false;
    erledigt3 = prefs.getBool('erledigt3') ?? false;
    freezes = prefs.getInt('freezes') ?? 0;
    bonus_reward = prefs.getInt('bonus_rewards') ?? 0;
    shield = prefs.getInt('shields') ?? 0;
    wordHint = prefs.getInt('wordHint') ?? 0;
    chest_boosters = prefs.getInt('chest_boosters') ?? 0;
    super_combo = prefs.getInt('super_combo') ?? 0;
    setState(() {});
  }

  List<int> generateChestItems() {
    // Pool kopieren und mischen
    final numbers = List.generate(3, (_) => random.nextInt(6) + 1);

    return numbers;
  }

  Future<void> claimBox1() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    bool opened1 = prefs.getBool('opened1') ?? false;
    bool isOpen1 = prefs.getBool('isOpen1') ?? false;
    print("-_-_ $opened1, $isOpen1");
    // if (opened1 && isOpen1) {
    chests = (chests ?? 1) - 1;
    await prefs.setInt('chests', chests!);
    await prefs.setBool('opened1', false);
    await prefs.setBool('isOpen1', false);
    await prefs.setBool('isSlot1', false);

    if (isSlot1 == false && isSlot2 == false) {
      setState(() {
        chests = 0;
      });
      await prefs.setInt('chests', 0);
    }

    setState(() {
      isSlot1 = false;
      opened1 = false;
      isOpen1 = false;
    });

    bool reward_booster = false;
    bool time_freeze = false;
    bool shield = false;
    bool word_tip = false;
    bool time_booster = false;
    bool super_combo = false;

    chestItems = generateChestItems();
    print("äöü $chestItems");
    if (chestItems!.contains(1)) {
      print('Reward Booster');
      reward_booster = true;
    }
    if (chestItems!.contains(2)) {
      print('Time Freeze');
      time_freeze = true;
    }
    if (chestItems!.contains(3)) {
      print('Shield');
      shield = true;
    }
    if (chestItems!.contains(4)) {
      print('Word Tip');
      word_tip = true;
    }
    if (chestItems!.contains(5)) {
      print('Time Booster');
      time_booster = true;
    }
    if (chestItems!.contains(6)) {
      print('Super Combo');
      super_combo = true;
    }

    // Belohnung wurde sofort abgeholt, zeige SnackBar
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Reward(
          give_reward_booster: reward_booster,
          give_time_freeze: time_freeze,
          give_shield: shield,
          give_word_tip: word_tip,
          give_time_booster: false,
          give_super_combo: super_combo,
          combo: 0,
          is_reward_booster_on: false,
          Trainingsart: 69,
          xp: false,
          setName: '',
          gems: true,
          step: false,
          streak: false,
          chest: false,
          rounds: 1,
          plusStreak: false,
          word_hint: true,
        ),
      ),
    );
    // }
  }

  Future<void> claimBox2() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool opened2 = prefs.getBool('opened2') ?? false;
    bool isOpen2 = prefs.getBool('isOpen2') ?? false;
    if (opened2 && isOpen2) {
      chests = chests! - 1;
      await prefs.setInt('chests', chests!);
      await prefs.setBool('opened2', false);
      await prefs.setBool('isOpen2', false);
      await prefs.setBool('isSlot2', false);

      setState(() {
        isSlot2 = false;
        opened2 = false;
        isOpen2 = false;
      });

      bool reward_booster = false;
      bool time_freeze = false;
      bool shield = false;
      bool word_tip = false;
      bool time_booster = false;
      bool super_combo = false;

      chestItems = generateChestItems();
      print("äöü $chestItems");
      if (chestItems!.contains(1)) {
        print('Reward Booster');
        reward_booster = true;
      }
      if (chestItems!.contains(2)) {
        print('Time Freeze');
        time_freeze = true;
      }
      if (chestItems!.contains(3)) {
        print('Shield');
        shield = true;
      }
      if (chestItems!.contains(4)) {
        print('Word Tip');
        word_tip = true;
      }
      if (chestItems!.contains(5)) {
        print('Time Booster');
        time_booster = true;
      }
      if (chestItems!.contains(6)) {
        print('Super Combo');
        super_combo = true;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => Reward(
            give_reward_booster: reward_booster,
            give_time_freeze: time_freeze,
            give_shield: shield,
            give_word_tip: word_tip,
            give_time_booster: false,
            give_super_combo: super_combo,
            combo: 0,
            is_reward_booster_on: false,
            Trainingsart: 69,
            xp: false,
            setName: '',
            gems: true,
            step: false,
            streak: false,
            chest: false,
            rounds: 1,
            plusStreak: false,
            word_hint: true,
          ),
        ),
      );
    }
    // wenn box 1 false ist, dann box 2 alles clearen
    print("chests: $chests");
    // if (chests == 1) {
    //   setState(() {
    //     opened1 = false;
    //     isOpen1 = false;
    //     prefs.setInt('chests', 0);
    //     prefs.setBool('opened1', false);
    //     prefs.setBool('isOpen1', false);
    //   });
    // }
  }

  Future<void> saveShopState(List<QuestItem> items, int gems) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> itemJson =
        items.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList('shopItems', itemJson);
    await prefs.setInt('gems', gems);
  }

  Future<void> loadShopState() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? itemJson = prefs.getStringList('shopItems');
    final int? savedGems = prefs.getInt('gems');

    if (itemJson != null) {
      dailyItems = itemJson.map((str) {
        final Map<String, dynamic> json = jsonDecode(str);
        return QuestItem.fromJson(json);
      }).toList();
    }

    setState(() {
      gems = savedGems ?? 0;
    });
  }

  void handleItemTap(QuestItem item) async {
    final prefs = await SharedPreferences.getInstance();

    final bool isAdItem = item.icon == Icons.diamond && item.price == 0;

    // Prüfen ob genug Gems vorhanden (nur für normale Items)
    if (!isAdItem && gems! < item.price) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("not_enough_gems2".tr()),
          backgroundColor: Colors.redAccent,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    // Belohnung oder Zahlung durchführen
    if (isAdItem) {
      // Simuliere Werbeanzeige und belohne
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text("watch_ad".tr()),
          content: Text("watched_and_earned".tr()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("ok".tr()),
            ),
          ],
        ),
      );

      setState(() {
        gems = gems! + 30;
        prefs.setInt('gems', gems!);
      });
    } else {
      // Normales Item mit Preis
      setState(() {
        gems = gems! - item.price;
        prefs.setInt('gems', gems!);

        if (item.description == 'Word Tip') {
          int wordHints = prefs.getInt('wordHint') ?? 0;
          prefs.setInt('wordHint', wordHints + 1);
        }
        if (item.description == 'Time Freeze') {
          int freezes = prefs.getInt('freezes') ?? 0;
          prefs.setInt('freezes', freezes + 1);
        }
        if (item.description == 'Bonus rewards') {
          int bonus_rewards = prefs.getInt('bonus_rewards') ?? 0;
          prefs.setInt('bonus_rewards', bonus_rewards + 1);
        }
        if (item.description == 'Shield') {
          int shields = prefs.getInt('shields') ?? 0;
          prefs.setInt('shields', shields + 1);
        }
        if (item.description == 'Time booster') {
          chest_boosters = prefs.getInt('chest_boosters') ?? 0;
          prefs.setInt('chest_boosters', chest_boosters! + 1);
        }
        if (item.description == 'Super Combo') {
          super_combo = prefs.getInt('super_combo') ?? 0;
          prefs.setInt('super_combo', super_combo! + 1);
        }
      });
    }

    // Popup anzeigen
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("bought_item".tr()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(item.icon, size: 50, color: Colors.blue),
            SizedBox(height: 10),
            Text(item.description),
            Text("${'factor'.tr()}: ${item.factor}"),
            Text(isAdItem
                ? "30_gem_reward".tr()
                : "${'price'.tr()}: ${item.price} ${'gems'.tr()}"),
          ],
        ),
        actions: [
          TextButton(
            child: Text("ok".tr()),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );

    // Faktor anpassen
    setState(() {
      if (item.factor > 1) {
        item.factor--;
      } else {
        dailyItems!.remove(item);
      }
    });

    await saveDailyItems(dailyItems!);
  }

  Widget buildQuestCard(QuestItem item) {
    return AnimatedOpacity(
      key: ValueKey(item), // wichtig für korrektes Entfernen
      opacity: item.factor <= 0 ? 0 : 1,
      duration: Duration(milliseconds: 500),
      child: item.factor <= 0
          ? SizedBox.shrink()
          : GestureDetector(
              onTap: () => handleItemTap(item),
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.28,
                height: MediaQuery.of(context).size.height * 0.2,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        Icon(item.icon, size: 30, color: Colors.blue),
                        SizedBox(height: 8),
                        Text(
                          item.description,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('x${item.factor}',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            Row(
                              children: [
                                item.price > 0
                                    ? Icon(Icons.diamond,
                                        size: 16, color: Colors.lightBlue)
                                    : SizedBox(),
                                SizedBox(width: 4),
                                Text(item.price > 0
                                    ? 'x${item.price}'
                                    : 'ad'.tr()),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Spacer(), // Leert den linken Bereich, um "Shop" zu zentrieren
            Text(
              "shop".tr(),
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            const Spacer(), // Sorgt für zentrierten Text
            Row(
              children: [
                const Icon(Icons.diamond,
                    color: Colors.lightBlue), // Dein Gem-Icon
                const SizedBox(width: 4), // Abstand zwischen Icon und Text
                Text(
                  gems.toString(),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              color: widget.isDarkMode == true
                  ? Colors.grey[800]
                  : Colors.blueAccent[100],
              child: ListTile(
                title: Text('inventory'.tr()),
                trailing:
                    Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
                onTap: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
              ),
            ),

            // Das einklappbare Menü
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Container(
                padding: const EdgeInsets.all(5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.withOpacity(
                                  0.1), // leichter grauer Hintergrund
                              borderRadius: BorderRadius.circular(
                                  8), // optional für abgerundete Ecken
                            ),
                            child: ListTile(
                              title: Text('${'time_freezes'.tr()}:'),
                              leading: Icon(Icons.ac_unit, color: Colors.blue),
                              trailing: Text(
                                'x$freezes',
                                style: TextStyle(fontSize: 22),
                              ),
                            ),
                          ),
                          ListTile(
                            title: Text('${'reward_boosters'.tr()}:',
                                style: TextStyle(fontSize: 14.6)),
                            leading: Icon(Icons.flash_on,
                                color: Color.fromARGB(255, 255, 200, 0)),
                            trailing: Text('x$bonus_reward',
                                style: TextStyle(fontSize: 22)),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.withOpacity(
                                  0.1), // leichter grauer Hintergrund
                              borderRadius: BorderRadius.circular(
                                  8), // optional für abgerundete Ecken
                            ),
                            child: 
                          ListTile(
                              title: Text('${'shields'.tr()}:'),
                              leading: Icon(Icons.shield, color: Colors.brown),
                              trailing: Text('x$shield',
                                  style: TextStyle(fontSize: 22))),),
                          ListTile(
                              title: Text('${'word_hints'.tr()}:'),
                              leading: Icon(Icons.lightbulb,
                                  color: Color.fromARGB(255, 255, 200, 0)),
                              trailing: Text('x$wordHint',
                                  style: TextStyle(fontSize: 22))),
                                  Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.withOpacity(
                                  0.1), // leichter grauer Hintergrund
                              borderRadius: BorderRadius.circular(
                                  8), // optional für abgerundete Ecken
                            ),
                            child: 
                          ListTile(
                              title: Text('${'chest_boosters'.tr()}:'),
                              leading: Icon(Icons.timer),
                              trailing: Text('x$chest_boosters',
                                  style: TextStyle(fontSize: 22))),),
                          ListTile(
                              title: Text('${'super_combos'.tr()}:'),
                              leading: Icon(
                                Icons.local_fire_department,
                                color: Colors.orange,
                              ),
                              trailing: Text('x$super_combo',
                                  style: TextStyle(fontSize: 22))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              crossFadeState: _isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
            ),

            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'gems'.tr(),
                      style: GoogleFonts.fredoka(
                        fontSize: 26,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.3,
                          height: MediaQuery.of(context).size.height * 0.2,
                          child: Card(
                              child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              children: [
                                Expanded(
                                  // Lässt den Inhalt in der Mitte bleiben
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment
                                        .center, // Zentriert in Expanded
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.diamond,
                                            color: Colors.lightBlue,
                                            size: 35,
                                            shadows: [
                                              Shadow(offset: Offset(0.6, 0.6))
                                            ],
                                          ),
                                          SizedBox(width: 10),
                                          Text(
                                            '1K',
                                            style: TextStyle(
                                                fontSize: 24,
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text('\$1.99'), // Bleibt unten
                              ],
                            ),
                          )),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.3,
                          height: MediaQuery.of(context).size.height * 0.2,
                          child: Card(
                              child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              children: [
                                SizedBox(height: 17),
                                Expanded(
                                  // Lässt den Inhalt in der Mitte bleiben
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment
                                        .center, // Zentriert in Expanded
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.diamond,
                                            color: Colors.lightBlue,
                                            size: 35,
                                            shadows: [
                                              Shadow(offset: Offset(0.6, 0.6))
                                            ],
                                          ),
                                          SizedBox(width: 10),
                                          Text(
                                            '5K',
                                            style: TextStyle(
                                                fontSize: 24,
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(
                                    height: 16), // Optionaler Abstand
                                Text(
                                  '\$9.50',
                                  style: TextStyle(
                                    decoration: TextDecoration.lineThrough,
                                    decorationColor: Colors.red,
                                    color: Colors.red,
                                  ),
                                ),
                                Text('\$5.99'), // Bleibt unten
                              ],
                            ),
                          )),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.3,
                          height: MediaQuery.of(context).size.height * 0.2,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                children: [
                                  Expanded(
                                    // Lässt den Inhalt in der Mitte bleiben
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment
                                          .center, // Zentriert in Expanded
                                      children: [
                                        SizedBox(height: 17),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                              Icons.diamond,
                                              color: Colors.lightBlue,
                                              size: 35,
                                              shadows: [
                                                Shadow(offset: Offset(0.6, 0.6))
                                              ],
                                            ),
                                            SizedBox(width: 5),
                                            Text(
                                              '10K',
                                              style: TextStyle(
                                                  fontSize: 24,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(
                                      height: 16), // Optionaler Abstand
                                  Text(
                                    '\$19.00',
                                    style: TextStyle(
                                      decoration: TextDecoration.lineThrough,
                                      decorationColor: Colors.red,
                                      color: Colors.red,
                                    ),
                                  ),
                                  Text('\$9.99'), // Bleibt unten
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'quests'.tr(),
                      style: GoogleFonts.fredoka(
                        fontSize: 26,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              elevation: 5,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 16),
                                child: SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.25,
                                  width: double.infinity,
                                  child: erledigt1 == false
                                      ? Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Text(
                                              currentQuest1.title ==
                                                      "Lerne 10 NEUE Wörter"
                                                  ? "10".tr()
                                                  : currentQuest1.title ==
                                                          "Immer besser werden"
                                                      ? "become_better_everyday"
                                                          .tr()
                                                      : currentQuest1.title ==
                                                              "10-fach hält am besten"
                                                          ? "ten_times".tr()
                                                          : currentQuest1
                                                                      .title ==
                                                                  "Sprinten"
                                                              ? "sprint".tr()
                                                              : currentQuest1
                                                                          .title ==
                                                                      "Offen für alles"
                                                                  ? "open_for_everything"
                                                                      .tr()
                                                                  : currentQuest1
                                                                              .title ==
                                                                          "Ready, SET, go!"
                                                                      ? "ready_set_go"
                                                                          .tr()
                                                                      : "",
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.blue[800],
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                            SizedBox(height: 10),
                                            Text(
                                              currentQuest1.title ==
                                                      "Lerne 10 NEUE Wörter"
                                                  ? "10_desc".tr()
                                                  : currentQuest1.title ==
                                                          "Immer besser werden"
                                                      ? "BBED".tr()
                                                      : currentQuest1.title ==
                                                              "10-fach hält am besten"
                                                          ? "10times_desc".tr()
                                                          : currentQuest1
                                                                      .title ==
                                                                  "Sprinten"
                                                              ? "sprint_desc"
                                                                  .tr()
                                                              : currentQuest1
                                                                          .title ==
                                                                      "Offen für alles"
                                                                  ? "open_for_anything_desc"
                                                                      .tr()
                                                                  : currentQuest1
                                                                              .title ==
                                                                          "Ready, SET, go!"
                                                                      ? "rsg_desc"
                                                                          .tr()
                                                                      : "",
                                              textAlign: TextAlign.center,
                                              style: TextStyle(fontSize: 16),
                                            ),
                                            SizedBox(height: 15),
                                            Text(
                                              "💎 ${currentQuest1.price}",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                                color: Colors.blue,
                                              ),
                                            ),
                                            SizedBox(height: 20),
                                            SizedBox(
                                              width: double.infinity,
                                              child: ElevatedButton(
                                                onPressed: quest1Erledigt ==
                                                        true
                                                    ? () => claimReward(
                                                        currentQuest1.price, 1)
                                                    : replaceQuest1,
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors.blue,
                                                  foregroundColor: Colors.white,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                  ),
                                                  padding: EdgeInsets.symmetric(
                                                      vertical: 14),
                                                  textStyle:
                                                      TextStyle(fontSize: 16),
                                                ),
                                                child: Text(
                                                  quest1Erledigt == true
                                                      ? "claim_reward".tr()
                                                      : "get_new_quest".tr(),
                                                ),
                                              ),
                                            )
                                          ],
                                        )
                                      : Expanded(
                                          child: Center(
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment
                                                  .center, // Zentriert die Inhalte vertikal
                                              children: [
                                                Text(
                                                  'done_come_back_tmrw'.tr(),
                                                  style: TextStyle(
                                                    fontSize: 17.2,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                if (showAnimation)
                                                  GemsFlyingAnimation(),
                                              ],
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                            ),
                            Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              elevation: 5,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 16),
                                child: SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.25,
                                  width: double.infinity,
                                  child: erledigt2 == false
                                      ? Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Text(
                                              currentQuest2.title ==
                                                      "Lerne 10 NEUE Wörter"
                                                  ? "10".tr()
                                                  : currentQuest2.title ==
                                                          "Immer besser werden"
                                                      ? "become_better_everyday"
                                                          .tr()
                                                      : currentQuest2.title ==
                                                              "10-fach hält am besten"
                                                          ? "ten_times".tr()
                                                          : currentQuest2
                                                                      .title ==
                                                                  "Sprinten"
                                                              ? "sprint".tr()
                                                              : currentQuest2
                                                                          .title ==
                                                                      "Offen für alles"
                                                                  ? "open_for_everything"
                                                                      .tr()
                                                                  : currentQuest2
                                                                              .title ==
                                                                          "Ready, SET, go!"
                                                                      ? "ready_set_go"
                                                                          .tr()
                                                                      : "",
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.blue[800],
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                            SizedBox(height: 10),
                                            Text(
                                              currentQuest2.title ==
                                                      "Lerne 10 NEUE Wörter"
                                                  ? "10_desc".tr()
                                                  : currentQuest2.title ==
                                                          "Immer besser werden"
                                                      ? "BBED".tr()
                                                      : currentQuest2.title ==
                                                              "10-fach hält am besten"
                                                          ? "10times_desc".tr()
                                                          : currentQuest2
                                                                      .title ==
                                                                  "Sprinten"
                                                              ? "sprint_desc"
                                                                  .tr()
                                                              : currentQuest2
                                                                          .title ==
                                                                      "Offen für alles"
                                                                  ? "open_for_anything_desc"
                                                                      .tr()
                                                                  : currentQuest2
                                                                              .title ==
                                                                          "Ready, SET, go!"
                                                                      ? "rsg_desc"
                                                                          .tr()
                                                                      : "",
                                              textAlign: TextAlign.center,
                                              style: TextStyle(fontSize: 16),
                                            ),
                                            SizedBox(height: 15),
                                            Text(
                                              "💎 ${currentQuest2.price}",
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                                color: Colors.blue,
                                              ),
                                            ),
                                            SizedBox(height: 20),
                                            SizedBox(
                                              width: double.infinity,
                                              child: ElevatedButton(
                                                onPressed: quest2Erledigt ==
                                                        true
                                                    ? () => claimReward(
                                                        currentQuest2.price, 2)
                                                    : replaceQuest2,
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors.blue,
                                                  foregroundColor: Colors.white,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                  ),
                                                  padding: EdgeInsets.symmetric(
                                                      vertical: 14),
                                                  textStyle:
                                                      TextStyle(fontSize: 16),
                                                ),
                                                child: Text(
                                                  quest2Erledigt == true
                                                      ? "claim_reward".tr()
                                                      : "get_new_quest".tr(),
                                                ),
                                              ),
                                            )
                                          ],
                                        )
                                      : Expanded(
                                          child: Center(
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment
                                                  .center, // Zentriert die Inhalte vertikal
                                              children: [
                                                Text(
                                                  'done_come_back_tmrw'.tr(),
                                                  style: TextStyle(
                                                    fontSize: 17.2,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                if (showAnimation)
                                                  GemsFlyingAnimation(),
                                              ],
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                            ),
                            Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              elevation: 5,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 16),
                                child: SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.25,
                                  width: double.infinity,
                                  child: erledigt3 == false
                                      ? Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Text(
                                              currentQuest3.title ==
                                                      "Lerne 10 NEUE Wörter"
                                                  ? "10".tr()
                                                  : currentQuest3.title ==
                                                          "Immer besser werden"
                                                      ? "become_better_everyday"
                                                          .tr()
                                                      : currentQuest3.title ==
                                                              "10-fach hält am besten"
                                                          ? "ten_times".tr()
                                                          : currentQuest3
                                                                      .title ==
                                                                  "Sprinten"
                                                              ? "sprint".tr()
                                                              : currentQuest3
                                                                          .title ==
                                                                      "Offen für alles"
                                                                  ? "open_for_everything"
                                                                      .tr()
                                                                  : currentQuest3
                                                                              .title ==
                                                                          "Ready, SET, go!"
                                                                      ? "ready_set_go"
                                                                          .tr()
                                                                      : "",
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.blue[800],
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                            SizedBox(height: 10),
                                            Text(
                                              currentQuest3.title ==
                                                      "Lerne 10 NEUE Wörter"
                                                  ? "10_desc".tr()
                                                  : currentQuest3.title ==
                                                          "Immer besser werden"
                                                      ? "BBED".tr()
                                                      : currentQuest3.title ==
                                                              "10-fach hält am besten"
                                                          ? "10times_desc".tr()
                                                          : currentQuest3
                                                                      .title ==
                                                                  "Sprinten"
                                                              ? "sprint_desc"
                                                                  .tr()
                                                              : currentQuest3
                                                                          .title ==
                                                                      "Offen für alles"
                                                                  ? "open_for_anything_desc"
                                                                      .tr()
                                                                  : currentQuest3
                                                                              .title ==
                                                                          "Ready, SET, go!"
                                                                      ? "rsg_desc"
                                                                          .tr()
                                                                      : "",
                                              textAlign: TextAlign.center,
                                              style: TextStyle(fontSize: 16),
                                            ),
                                            SizedBox(height: 15),
                                            Text(
                                              "💎 ${currentQuest3.price}",
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                                color: Colors.blue,
                                              ),
                                            ),
                                            SizedBox(height: 20),
                                            SizedBox(
                                              width: double.infinity,
                                              child: ElevatedButton(
                                                onPressed: quest3Erledigt ==
                                                        true
                                                    ? () => claimReward(
                                                        currentQuest3.price, 3)
                                                    : replaceQuest3,
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors.blue,
                                                  foregroundColor: Colors.white,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                  ),
                                                  padding: EdgeInsets.symmetric(
                                                      vertical: 14),
                                                  textStyle:
                                                      TextStyle(fontSize: 16),
                                                ),
                                                child: Text(
                                                  quest3Erledigt == true
                                                      ? "claim_reward".tr()
                                                      : "get_new_quest".tr(),
                                                ),
                                              ),
                                            )
                                          ],
                                        )
                                      : Expanded(
                                          child: Center(
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment
                                                  .center, // Zentriert die Inhalte vertikal
                                              children: [
                                                Text(
                                                  'done_come_back_tmrw'.tr(),
                                                  style: TextStyle(
                                                    fontSize: 17.2,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                if (showAnimation)
                                                  GemsFlyingAnimation(),
                                              ],
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'daily_deals'.tr(),
                      style: GoogleFonts.fredoka(
                        fontSize: 26,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: (dailyItems ?? [])
                            .take(3)
                            .map((item) => buildQuestCard(item))
                            .toList(),
                      ),
                      SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: (dailyItems ?? [])
                            .skip(3)
                            .take(3)
                            .map((item) => buildQuestCard(item))
                            .toList(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'chests'.tr(),
                      style: GoogleFonts.fredoka(
                        fontSize: 26,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.47,
                          height: MediaQuery.of(context).size.height * 0.355,
                          child: GestureDetector(
                            onTap: () {
                              if (isSlot1) {
                                if (opened1 == false) {
                                  openBox1();
                                }
                                if ((opened1 == true) && (isOpen1 ?? false)) {
                                  claimBox1();
                                }
                              }
                            },
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.only(
                                    top: 20, left: 8, right: 8),
                                child: Column(
                                  children: [
                                    (isSlot1)
                                        ? (Column(children: [
                                            chest_closed(),
                                            (opened1 != true)
                                                ? TextButton(
                                                    onPressed: () => openBox1(),
                                                    child: Text('open'.tr()))
                                                : (isOpen1 ?? false)
                                                    ? TextButton(
                                                        onPressed: () =>
                                                            claimBox1(),
                                                        child: Text('claim'))
                                                    : SizedBox(),
                                          ]))
                                        : (SizedBox()),
                                    (opened1 == true && isOpen1 != true)
                                        ? Text(
                                            () {
                                              Duration diff =
                                                  twoHoursLater1?.difference(
                                                          DateTime.now()) ??
                                                      Duration.zero;
                                              if (diff.isNegative)
                                                diff = Duration.zero;

                                              final hours = diff.inHours;
                                              final minutes =
                                                  (diff.inMinutes % 60)
                                                      .toString()
                                                      .padLeft(2, '0');
                                              final seconds =
                                                  (diff.inSeconds % 60)
                                                      .toString()
                                                      .padLeft(2, '0');

                                              return '$hours:$minutes:$seconds';
                                            }(),
                                            style: const TextStyle(
                                              fontFamily: 'monospace',
                                              color: Color.fromARGB(
                                                  255, 0, 177, 27),
                                              fontWeight: FontWeight.w900,
                                            ),
                                          )
                                        : SizedBox(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.47,
                          height: MediaQuery.of(context).size.height * 0.355,
                          child: GestureDetector(
                            onTap: () {
                              if (isSlot2) {
                                if (opened2 == false) {
                                  openBox2();
                                }
                                if ((isOpen2 ?? false) == true) {
                                  print('hallo');
                                  claimBox2();
                                }
                              }
                            },
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.only(
                                    top: 20, left: 8, right: 8),
                                child: Column(
                                  children: [
                                    (isSlot2)
                                        ? Column(
                                            children: [
                                              chest_closed(),
                                              (opened2 != true)
                                                  ? TextButton(
                                                      onPressed: () =>
                                                          openBox2(),
                                                      child: Text('open'.tr()))
                                                  : (isOpen2 ?? false)
                                                      ? TextButton(
                                                          onPressed: () =>
                                                              claimBox2(),
                                                          child: Text('claim'))
                                                      : SizedBox(),
                                            ],
                                          )
                                        : SizedBox(),
                                    (opened2 == true && isOpen2 != true)
                                        ? Text(
                                            () {
                                              Duration diff =
                                                  twoHoursLater2?.difference(
                                                          DateTime.now()) ??
                                                      Duration.zero;
                                              if (diff.isNegative)
                                                diff = Duration.zero;

                                              final hours = diff.inHours;
                                              final minutes =
                                                  (diff.inMinutes % 60)
                                                      .toString()
                                                      .padLeft(2, '0');
                                              final seconds =
                                                  (diff.inSeconds % 60)
                                                      .toString()
                                                      .padLeft(2, '0');

                                              return '$hours:$minutes:$seconds';
                                            }(),
                                            style: const TextStyle(
                                              fontFamily: 'monospace',
                                              color: Color.fromARGB(
                                                  255, 0, 177, 27),
                                              fontWeight: FontWeight.w900,
                                            ),
                                          )
                                        : SizedBox(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if ((opened1 == true && isOpen1 != true) ||
                      (opened2 == true && isOpen2 != true)) ...[
                    Padding(
                      padding: const EdgeInsets.only(left: 8, right: 8),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            backgroundColor: widget.isDarkMode == true
                                ? Color.fromARGB(255, 48, 48, 48)
                                : Colors.blueAccent,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            if ((chest_boosters ?? 0) > 0) {
                              boostChests();
                            }
                          },
                          child: Text(
                              '${'use'.tr()} ${'time_boost'.tr()} (x$chest_boosters)'),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final dashWidth = 8.0;
    final dashSpace = 4.0;
    final radius = 16.0;

    // Nur als Hilfsbasis – wird nicht direkt gezeichnet
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );

    final path = Path()..addRRect(rect);
    final dashedPath = _dashPath(path, dashWidth, dashSpace);

    canvas.drawPath(dashedPath, paint);
  }

  Path _dashPath(Path source, double dashWidth, double dashSpace) {
    final Path dashed = Path();
    for (final PathMetric metric in source.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final double end = distance + dashWidth;
        dashed.addPath(
          metric.extractPath(distance, end.clamp(0.0, metric.length)),
          Offset.zero,
        );
        distance += dashWidth + dashSpace;
      }
    }
    return dashed;
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class Quest {
  String title;
  String description;
  int price;
  bool completed;

  Quest({
    required this.title,
    required this.description,
    required this.price,
    this.completed = false,
  });

  @override
  bool operator ==(Object other) {
    return other is Quest &&
        other.title == title &&
        other.description == description &&
        other.price == price;
  }

  @override
  int get hashCode => title.hashCode ^ description.hashCode ^ price.hashCode;
}

class QuestSystem {
  List<Quest> questPool = [
    Quest(
        title: "Lerne 10 NEUE Wörter",
        description: "Erweitere dein Vokabular um 10 Begriffe.",
        price: 20),
    Quest(
        title: "Immer besser werden",
        description: "Schneide im Dashboard Diagramm besser ab als gestern",
        price: 30),
    Quest(
        title: "10-fach hält am besten",
        description: "Schließe 10 Lektionen ab.",
        price: 40),
    Quest(
        title: "Sprinten",
        description: "Schließe 3 Lektionen im Spiel auf Zeit ab.",
        price: 10),
    Quest(
        title: "Offen für alles",
        description: "Schreibe 15 neue Vokabeln ein",
        price: 10),
    Quest(
        title: "Ready, SET, go!",
        description: "Erhöhe 8 mal die Stufe eines Sets",
        price: 30),
  ];

  Quest getRandomQuest() {
    Random random = Random();
    return questPool[random.nextInt(questPool.length)];
  }

  List<Quest> getAllQuests() {
    return List.from(questPool);
  }
}

class QuestItem {
  final IconData icon;
  int factor; // statt String
  final int price;
  final String description;

  QuestItem({
    required this.icon,
    required this.factor,
    required this.price,
    required this.description,
  });

  Map<String, dynamic> toJson() => {
        'icon': icon.codePoint,
        'iconFontFamily': icon.fontFamily,
        'factor': factor,
        'description': description,
        'price': price,
      };

  factory QuestItem.fromJson(Map<String, dynamic> json) {
    return QuestItem(
      icon: IconData(json['icon'], fontFamily: json['iconFontFamily']),
      factor: json['factor'],
      description: json['description'],
      price: json['price'],
    );
  }
}
