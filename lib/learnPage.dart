import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:vokabeltrainer/setMaker.dart';
import 'package:vokabeltrainer/vocabListPage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LearnPage extends StatefulWidget {
  final bool isDarkMode;

  const LearnPage({super.key, required this.isDarkMode});

  @override
  _LearnPageState createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  List<String> sets = [];
  Map<String, int> setLevels = {}; // Speichert Stufen pro Set

  @override
  void initState() {
    super.initState();
    _loadVocabSets();
    _initFirstTime();
  }

  Future<void> _initFirstTime() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('initialized') != true) {
      sets.add('schwierig');
      await prefs.setStringList('vocabSets', sets);
      prefs.setBool('initialized', true);
      setState(() {});
    }
  }

  Future<void> _loadVocabSets() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> storedSets = prefs.getStringList('vocabSets') ?? [];

    Map<String, int> loadedLevels = {};
    for (String setName in storedSets) {
      int level = prefs.getInt('set_level_$setName') ?? 0;
      loadedLevels[setName] = level;
    }

    setState(() {
      sets = storedSets;
      setLevels = loadedLevels;
    });
  }

  Future<void> _addNewSet(String setName) async {
    if (setName.isNotEmpty && !sets.contains(setName)) {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      sets.add(setName);
      setLevels[setName] = 0;

      await prefs.setStringList('vocabSets', sets);
      await prefs.setInt('set_level_$setName', 0);

      print("DEBUG: Neues Set '$setName' mit Stufe 0 hinzugefügt");

      setState(() {});
    }
  }

  Future<void> _deleteVocabSet(int index) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String setName = sets[index];

    // AlertDialog anzeigen
    bool confirm = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Vokabelset löschen'),
          content: Text('Willst du "$setName" wirklich löschen?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Abbrechen'),
              style: ButtonStyle(
                backgroundColor:
                    WidgetStateProperty.resolveWith<Color?>((states) {
                  return Colors.blue;
                }),
                foregroundColor:
                    WidgetStateProperty.resolveWith<Color?>((states) {
                  return Colors.white;
                }),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Löschen'),
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith<Color?>(
                  (states) {
                    return Colors.red;
                  },
                ),
                foregroundColor: WidgetStateProperty.resolveWith<Color?>(
                  (states) {
                    return Colors.white;
                  },
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return; // Abgebrochen

    sets.removeAt(index);
    setLevels.remove(setName);

    await prefs.setStringList('vocabSets', sets);
    await prefs.remove('set_level_$setName');

    print("DEBUG: Set '$setName' gelöscht");

    setState(() {});
  }

  Future<void> increaseSetLevel(String setName) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int currentLevel = prefs.getInt('set_level_$setName') ?? 0;
    int newLevel = currentLevel + 1;

    await prefs.setInt('set_level_$setName', newLevel);
    print("DEBUG: Stufe von '$setName' auf $newLevel erhöht");

    setState(() {
      setLevels[setName] = newLevel;
    });
  }

  /// Öffnet die Vokabel-Seite für ein Set
  void _onItemTapped(int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VocabListPage(
          setName: sets[index],
          isDarkMode: widget.isDarkMode,
        ),
      ),
    ).then((_) => _loadVocabSets()); // Aktualisiere nach Rückkehr
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("voc_sets".tr(),
            style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: sets.isEmpty
            ? Center(
                child: Text(
                  "no_sets_yet".tr(),
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              )
            : ListView.builder(
                itemCount: sets.length,
                itemBuilder: (context, index) {
                  String setName = sets[index];
                  int level = setLevels[setName] ?? 0;

                  return Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      title: Row(
                        children: [
                          // hier
                          Flexible(
  child: Text(
    setName == 'schwierig' ? 'personalized'.tr() : setName,
    style: const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
    softWrap: true,
    overflow: TextOverflow.clip, // Wichtig!
  ),
),


                          const SizedBox(width: 15),
                          setName != 'schwierig'
                              ? Text(
                                  'level'.tr(),
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: level <= 2
                                        ? Colors.red
                                        : (level <= 6
                                            ? Colors.orange
                                            : Colors.green),
                                  ),
                                )
                              : Text(''),
                          setName != 'schwierig'
                              ? Text(
                                  ' $level',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: level <= 2
                                        ? Colors.red
                                        : (level <= 6
                                            ? Colors.orange
                                            : Colors.green),
                                  ),
                                )
                              : Text(''),
                        ],
                      ),
                      leading: const Icon(Icons.book, color: Colors.blue),
                      trailing: setName != 'schwierig'
                          ? IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteVocabSet(index),
                            )
                          : null,
                      onTap: () => _onItemTapped(index),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        onPressed: () async {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Setmaker(),
            ),
          ).then((_) =>
              _loadVocabSets()); // Stelle sicher, dass die Sets aktualisiert werden
        },
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
    );
  }
}
