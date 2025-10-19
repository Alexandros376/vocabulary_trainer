import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vokabeltrainer/addVocab.dart';
import 'package:vokabeltrainer/training.dart';

class VocabListPage extends StatefulWidget {
  final String setName;
  final bool isDarkMode;
  
  const VocabListPage({super.key, required this.setName, required this.isDarkMode});

  @override
  State<VocabListPage> createState() => _VocabListPageState();
}

class _VocabListPageState extends State<VocabListPage> {
  List<String> vocabList = [];
  int? totalVocabulary;
  @override
  void initState() {
    super.initState();
    _loadVocabList();
    _showInfo();
  }

  Future<void> _showInfo() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool schwierigInfoGegeben = await prefs.getBool('schwierigInfoGegeben') ?? false;

  if(widget.setName == 'schwierig') {
    if(schwierigInfoGegeben == false) {
      bool hideDialogChecked = false;

showDialog(
  context: context,
  builder: (BuildContext context) {
    return StatefulBuilder( // ← Damit Checkbox-Zustand funktioniert
      builder: (context, setState) {
        return AlertDialog(
          title: Text('Personalisiertes Set'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Dieses Set kann nicht gelöscht werden.\n'
                'Falsch beantwortete Vokabeln werden hier gesammelt, sie können aber jederzeit wieder gelöscht werden. '
                'Du kannst auch selber Vokabeln hinzufügen.',
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: Text('Dieses Fenster nicht mehr anzeigen?')),
                  Checkbox(
                    value: hideDialogChecked,
                    onChanged: (bool? value) {
                      setState(() {
                        hideDialogChecked = value ?? false;
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                // ⬇️ Speichern, wenn Checkbox aktiviert ist
                if (hideDialogChecked) {
                  SharedPreferences.getInstance().then((prefs) {
                    prefs.setBool('schwierigInfoGegeben', true);
                  });
                }
                Navigator.of(context).pop();
              },
              child: Text('OK', style: TextStyle(color: Colors.white)),
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all(Colors.blueAccent),
              ),
            ),
          ],
        );
      },
    );
  },
);

    }
  }
  }

  Future<void> _loadVocabList() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      vocabList = prefs.getStringList(widget.setName) ?? [];
    });
  }

  Future<void> _addVocabPair(String word, String translations) async {
    if (word.isNotEmpty && translations.isNotEmpty) {
      List<String> translationList =
          translations.split(',').map((e) => e.trim()).toList();
      String vocabEntry = '$word - ${translationList.join(', ')}';

      vocabList.add(vocabEntry);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(widget.setName, vocabList);

      // Korrigierte Speicherung der totalVocabulary
      int currentTotal = prefs.getInt('totalVocabulary') ?? 0;
      currentTotal += 1;
      await prefs.setInt('totalVocabulary', currentTotal);

      setState(() {
        totalVocabulary = currentTotal;
      });
    }
  }

  Future<void> _deleteVocabWord(int index) async {
    String vocabWord = vocabList[index];

    // Bestätigungsdialog
    bool confirm = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Vokabel löschen'),
          content: Text('Willst du "$vocabWord" wirklich löschen?'),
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
              onPressed: () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                Navigator.of(context).pop(true);
                int questDayCounter = prefs.getInt('questDayCounter') ?? 0;
                    int changedQuestDayCounter =prefs.getInt('changedQuestDayCounter') ?? 0;

                    // Tag vergangen?
                    if (questDayCounter > changedQuestDayCounter) {
                      prefs.setInt('newVocabsToday', 0);
                    } else {
                      int newVocabsToday = prefs.getInt('newVocabsToday') ?? 0;
                      if (newVocabsToday <= 0) {
                      prefs.setInt('newVocabsToday', 0);
                      } else {
                        prefs.setInt('newVocabsToday', newVocabsToday - 1);
                      }
                    }
                    int newVocabsToday = prefs.getInt('newVocabsToday') ?? 1;
                    print('-_-_-_ Vokabeln heute: $newVocabsToday');
              },
              child: Text('Löschen'),
              style: ButtonStyle(
                backgroundColor:
                    WidgetStateProperty.resolveWith<Color?>((states) {
                  return Colors.red;
                }),
                foregroundColor:
                    WidgetStateProperty.resolveWith<Color?>((states) {
                  return Colors.white;
                }),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return; // Abbruch

    vocabList.removeAt(index);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(widget.setName, vocabList);
    setState(() {});
  }

  Future<void> _editVocabWord(
      int index, String currentWord, String currentTranslations) async {
    TextEditingController wordController =
        TextEditingController(text: currentWord);
    TextEditingController translationController =
        TextEditingController(text: currentTranslations);

    bool confirmed = await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Vokabel bearbeiten'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: wordController,
                    decoration: InputDecoration(labelText: 'Wort'),
                  ),
                  TextField(
                    controller: translationController,
                    decoration: InputDecoration(
                        labelText: 'Übersetzung(en) (mit Komma trennen)'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text('Abbrechen'),
                  style: ButtonStyle(
                    backgroundColor:
                        WidgetStateProperty.resolveWith<Color?>((states) {
                      return Colors.red;
                    }),
                    foregroundColor:
                        WidgetStateProperty.resolveWith<Color?>((states) {
                      return Colors.white;
                    }),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text('Speichern'),
                  style: ButtonStyle(
                    backgroundColor:
                        WidgetStateProperty.resolveWith<Color?>((states) {
                      return Colors.blueAccent;
                    }),
                    foregroundColor:
                        WidgetStateProperty.resolveWith<Color?>((states) {
                      return Colors.white;
                    }),
                  ),
                ),
              ],
            );
          },
        ) ??
        false;

    if (confirmed) {
      String newWord = wordController.text.trim();
      String newTranslations = translationController.text.trim();
      if (newWord.isNotEmpty && newTranslations.isNotEmpty) {
        vocabList[index] = '$newWord - $newTranslations';
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setStringList(widget.setName, vocabList);
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.setName == 'schwierig' ? 'personalized'.tr() : widget.setName,
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListView.builder(
          itemCount: vocabList.length,
          itemBuilder: (context, index) {
            List<String> parts = vocabList[index].split(' - ');
            String word = parts[0];
            String translations = parts.length > 1 ? parts[1] : '';

            return Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                title: Text(
                  word,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  translations,
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    _deleteVocabWord(index);
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    int currentTotal = prefs.getInt('totalVocabulary') ?? 0;
                    currentTotal -= 1;
                    await prefs.setInt('totalVocabulary', currentTotal);

                    setState(() {
                      totalVocabulary = currentTotal;
                    });
                  },
                ),
                onTap: () => _editVocabWord(index, word, translations),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddVocabPage(),
            ),
          );

          if (result != null) {
            String newWord = result['word'];
            String newTranslations = result['translations'];
            _addVocabPair(newWord, newTranslations);
          }
        },
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.blueAccent,
        child: TextButton(
          onPressed: () {
            if (vocabList.length > 0) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    Training(vocabList: vocabList, setName: widget.setName, isDarkMode: widget.isDarkMode,),
              ),
            );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Schreibe zuerst Vokabeln ein!"),
          duration: Duration(seconds: 2),
        ),
      );
            }
          },
          child: Text('training'.tr(),
              style: TextStyle(fontSize: 18, color: Colors.white)),
        ),
      ),
    );
  }
}
