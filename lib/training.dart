import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vokabeltrainer/karteikarten.dart';
import 'package:vokabeltrainer/writetraining.dart';
import 'package:vokabeltrainer/timeTraining.dart';

class Training extends StatefulWidget {
  final List<String> vocabList;
  final String setName;

  final bool isDarkMode;
  const Training(
      {super.key,
      required this.vocabList,
      required this.setName,
      required this.isDarkMode});

  @override
  State<Training> createState() => _TrainingState();
}

class _TrainingState extends State<Training> {
  bool askForTranslation = true; // Standard: Übersetzung gefragt
  int selectedVocabCount = 10; // Standard: 10 Vokabeln
  int value1 = 10;
  int value2 = 20;
  bool is_reward_booster_on = false;
  bool is_super_combo_on = false;
  bool is_shield_on = false;
  int? bonus_rewards;
  int? super_combo;
  int? shields;

  @override
  void initState() {
    super.initState();
    _loadSettings();

    selectedVocabCount = widget.vocabList.length;
    value1 = selectedVocabCount <= 10 ? selectedVocabCount : 10;
    value2 = selectedVocabCount <= 50 ? selectedVocabCount : 20;
    is_reward_booster_on = false;
    is_super_combo_on = false;
  }

  // Einstellung laden
  Future<void> _loadSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      askForTranslation = prefs.getBool('askForTranslation') ?? true;
      bonus_rewards = prefs.getInt('bonus_rewards') ?? 0;
      super_combo = prefs.getInt('super_combo') ?? 0;
      shields = prefs.getInt('shields') ?? 0;
    });
  }

  // Einstellung speichern
  Future<void> _saveSettings(bool value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('askForTranslation', value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'customize'.tr(),
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Dropdown für Anzahl der Vokabeln
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'number_of_vocab'.tr(),
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                    DropdownButton<int>(
                      value: selectedVocabCount,
                      onChanged: (int? newValue) {
                        setState(() {
                          selectedVocabCount = newValue!;
                        });
                      },
                      items: [value1, value2, widget.vocabList.length]
                          .toSet()
                          .toList()
                          .map<DropdownMenuItem<int>>((int value) {
                        return DropdownMenuItem<int>(
                          value: value,
                          child: Row(
                            children: [
                              Text('$value '),
                              Text('vocabulary(pl)'.tr()),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Toggle für Trainingsmodus
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      askForTranslation
                          ? "ask_for_trans".tr()
                          : "ask_for_vocab".tr(),
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                    Switch.adaptive(
                      value: askForTranslation,
                      onChanged: (bool newValue) {
                        setState(() {
                          askForTranslation = newValue;
                        });
                        _saveSettings(newValue);
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Button für Schreibtraining
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: Colors.blueAccent,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Writetraining(
                      vocabList:
                          widget.vocabList.sublist(0, selectedVocabCount),
                      askForTranslation: askForTranslation,
                      setName: widget.setName,
                      isDarkMode: widget.isDarkMode,
                      is_reward_booster_on: is_reward_booster_on,
                      is_super_combo_on: is_super_combo_on,
                      is_shield_on: is_shield_on,
                    ),
                  ),
                );
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.edit, color: Colors.white),
                  SizedBox(width: 10),
                  Text(
                    'writing'.tr(),
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Button für Karteikarten
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: Colors.blueAccent,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FlashcardTraining(
                      vocabList:
                          widget.vocabList.sublist(0, selectedVocabCount),
                      askForTranslation: askForTranslation,
                      setName: widget.setName,
                      isDarkMode: widget.isDarkMode,
                      is_reward_booster_on: is_reward_booster_on,
                      is_super_combo_on: is_super_combo_on,
                      is_shield_on: is_shield_on,
                    ),
                  ),
                );
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.edit, color: Colors.white),
                  SizedBox(width: 10),
                  Text(
                    'flashcards'.tr(),
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Button für Blitz Quiz
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: Colors.blueAccent,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => timeTraining(
                      vocabList:
                          widget.vocabList.sublist(0, selectedVocabCount),
                      askForTranslation: askForTranslation,
                      setName: widget.setName,
                      isDarkMode: widget.isDarkMode,
                      is_reward_booster_on: is_reward_booster_on,
                      is_super_combo_on: is_super_combo_on,
                      is_shield_on: is_shield_on,
                    ),
                  ),
                );
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.edit, color: Colors.white),
                  SizedBox(width: 10),
                  Text(
                    'flash_quiz'.tr(),
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                ],
              ),
            ),
            Spacer(),



            buildPowerButton(
  isActive: is_reward_booster_on,
  itemCount: bonus_rewards,
  label: 'reward_booster'.tr(),
  icon: Icons.flash_on,
  onPressed: () async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!is_reward_booster_on) {
      if (bonus_rewards! >= 1) {
        setState(() {
          is_reward_booster_on = true;
          bonus_rewards = bonus_rewards! - 1;
          prefs.setInt('bonus_rewards', bonus_rewards ?? 0);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("you_have_no_reward_boosters".tr()),
            backgroundColor: Colors.redAccent,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  },
),

SizedBox(height: 20),

buildPowerButton(
  isActive: is_super_combo_on,
  itemCount: super_combo,
  label: 'super_combo'.tr(),
  icon: Icons.auto_awesome,
  onPressed: () async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!is_super_combo_on) {
      if (super_combo! >= 1) {
        setState(() {
          is_super_combo_on = true;
          super_combo = super_combo! - 1;
          prefs.setInt('super_combo', super_combo ?? 0);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("you_have_no_super_combo".tr()),
            backgroundColor: Colors.redAccent,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  },
),

SizedBox(height: 20),

buildPowerButton(
  isActive: is_shield_on,
  itemCount: shields,
  label: 'shield'.tr(),
  icon: Icons.shield,
  onPressed: () async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!is_shield_on) {
      if (shields! >= 1) {
        setState(() {
          is_shield_on = true;
          shields = shields! - 1;
          prefs.setInt('shields', shields ?? 0);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("you_have_no_shield".tr()),
            backgroundColor: Colors.redAccent,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  },
),
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
  Widget buildPowerButton({
  required bool isActive,
  required int? itemCount,
  required String label,
  required IconData icon,
  required VoidCallback onPressed,
}) {
  return Stack(
      alignment: Alignment.topRight,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: Duration(milliseconds: 300),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: isActive
                    ? [Colors.greenAccent.shade200, Colors.green.shade400]
                    : [Color(0xFFFFC107), Color(0xFFFFA000)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: isActive
                      ? Colors.greenAccent.withOpacity(0.6)
                      : Colors.amberAccent.withOpacity(0.6),
                  blurRadius: 20,
                  spreadRadius: 1,
                  offset: Offset(0, 6),
                )
              ],
            ),
            child: Material(
              color: Colors.transparent,  // Transparent background to remove the yellow
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: onPressed,
                borderRadius: BorderRadius.circular(20),
                splashColor: Colors.white.withOpacity(0.3),  // Ripple effect
                hoverColor: Colors.white.withOpacity(0.1),  // Hover effect
                focusColor: Colors.white.withOpacity(0.1),  // Focus effect
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: Colors.white),
                      SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          isActive
                              ? '$label ${'activated'.tr()}'
                              : '$label ',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
    
        if (!isActive)
          Positioned(
            top: -5,
            right: -5,
            child: Container(
              padding: EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Text(
                '$itemCount',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
}



}
