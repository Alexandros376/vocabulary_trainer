import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

class Reward extends StatefulWidget {
  final bool xp;
  final bool gems;
  final bool step;
  final bool streak;
  final int rounds;
  final bool plusStreak;
  final String setName;
  final int Trainingsart;
  final bool chest;
  final bool word_hint;
  final bool is_reward_booster_on;
  final int combo;
  
  final bool give_super_combo;
  
  final bool give_time_booster;
  
  final bool give_word_tip;
  
  final bool give_shield;
  
  final bool give_time_freeze;
  
  final bool give_reward_booster;

  const Reward({
    super.key,
    required this.xp,
    required this.gems,
    required this.step,
    required this.streak,
    required this.rounds,
    required this.plusStreak,
    required this.setName,
    required this.Trainingsart,
    required this.chest,
    required this.word_hint,
    required this.is_reward_booster_on,
    required this.combo, required this.give_super_combo, required this.give_time_booster, required this.give_word_tip, required this.give_shield, required this.give_time_freeze, required this.give_reward_booster,
  });

  @override
  State<Reward> createState() => _RewardState();
}

class _RewardState extends State<Reward> {
  late int Trainingsart;
  int xp = 0;
  int gems = 0;
  int steps = 0;
  int streak = 1;
  int chests = 1;
  bool chest = true;
  late bool word_hint = widget.word_hint;
  late bool give_super_combo = widget.give_super_combo;
  late bool give_time_booster = widget.give_time_booster;
  late bool give_reward_booster = widget.give_reward_booster;
  late bool give_shield = widget.give_shield;
  late bool give_time_freeze = widget.give_time_freeze;
  late bool plusStreak = widget.plusStreak;
  late List<Map<String, dynamic>> rewards;
  late PageController _pageController;
  int currentRewardIndex = 0;
  late List<bool> _animationState;
  List<String>? vocabList;
  bool _isLoading = true;
  int? multiplier;
  int? multiplier1;
  int? word_hint_amount;
  int? stepsToday;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _initPrefs();
    checkTodaysQuests();
  }

  Future<void> checkTodaysQuests() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    DateTime now = DateTime.now();
    String lastReplacedString = prefs.getString('lastReplaced') ?? '';
    DateTime lastReplaced = lastReplacedString.isNotEmpty
        ? DateTime.parse(lastReplacedString)
        : now.subtract(Duration(days: 1));
    int questDayCounter = prefs.getInt('questDayCounter') ?? 0;
    int changedQuestDayCounter = prefs.getInt('changedQuestDayCounter') ?? 0;

    // Tag Vergangen?
    if (questDayCounter > changedQuestDayCounter) {
      prefs.setInt('changedQuestDayCounter', questDayCounter + 1);
      // questfortschritt => reset
      // 1 Step trotzdem danach noch addieren

      print('Statuslol: 1');

      prefs.setInt('stepsToday', steps);
      prefs.setInt('wordsLearnedToday', vocabList?.length ?? 1);
      prefs.setInt('lessonsToday', 1);
      if (widget.Trainingsart == 3) {
        prefs.setInt('timeTrainingToday', widget.rounds);
      }
    } else {
      stepsToday = await prefs.getInt('stepsToday') ?? 1;
      int totalSteps = stepsToday! + (widget.rounds);
      await prefs.setInt('stepsToday', totalSteps);
      totalSteps = await prefs.getInt('stepsToday') ?? 0;

      int wordsToday = prefs.getInt('wordsLearnedToday') ?? 1;
      int lessonsToday = prefs.getInt('lessonsToday') ?? 1;
      int timeTrainingToday = prefs.getInt('timeTrainingToday') ?? 1;

      prefs.setInt('wordsLearnedToday', wordsToday + (vocabList?.length ?? 1));
      wordsToday = prefs.getInt('wordsLearnedToday') ?? 1;
      prefs.setInt('lessonsToday', lessonsToday + 1);
      print('Statuslol words: $wordsToday');

      if (widget.Trainingsart == 3) {
        prefs.setInt('timeTrainingToday', timeTrainingToday + widget.rounds);
      }
    }
    if (prefs.getBool('firstTry') == true) {
      prefs.setBool('realFirstTry', true);
      if (prefs.getBool('firstTry') == false) {
        prefs.setBool('realFirstTry', false);
      }
    }
  }

  Future<void> _initPrefs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool firstTry = await prefs.getBool('firstTry') ?? true;
    print('-_-_-_ first try: $firstTry');
    if (firstTry == true) {
      await prefs.setBool('realFirstTry', true);
    } else {
      await prefs.setBool('realFirstTry', false);
    }

    prefs.remove('firstTry');

    int currentChests = prefs.getInt('chests') ?? 0;
    vocabList = prefs.getStringList(widget.setName) ?? [];

    print('Trainingsart: ${widget.Trainingsart}');

    multiplier = (widget.Trainingsart == 1)
        ? 6
        : (widget.Trainingsart == 2)
            ? 1
            : (widget.Trainingsart == 3)
                ? 4
                : (widget.Trainingsart == 69)
                    ? 1
                    : 1;

    multiplier1 = (widget.Trainingsart == 1)
        ? 6
        : (widget.Trainingsart == 2)
            ? 0
            : (widget.Trainingsart == 3)
                ? 4
                : (widget.Trainingsart == 69)
                    ? 2
                    : 1;

    print('Erster multiplier: $multiplier');

    multiplier =
        widget.is_reward_booster_on == true ? multiplier! * 2 : multiplier;
    multiplier1 =
        widget.is_reward_booster_on == true ? multiplier1! * 2 : multiplier1;

    print('Zweiter multiplier: $multiplier & $multiplier1');
    


  // --------------------------------------------------------------

    widget.combo >= 1
  ? multiplier = (multiplier! * pow(widget.combo, 1.1)).round()
  : null;

  widget.combo >= 1 ? multiplier1 = 1 : null;

  widget.combo >= 1
  ? multiplier1 = (multiplier1! * pow(widget.combo, 1.1)).round()
  : null;

  // --------------------------------------------------------------

  

    print('multiplier noch später: $multiplier & $multiplier1');
    print('multiplier combo: ${widget.combo}');

    setState(() {
      int vocabLength = vocabList?.length ?? 0;

// Spezieller Fallback für Trainingsart 69
      if (widget.Trainingsart == 69 && vocabLength < 20) {
        vocabLength = 18;
      }

      xp = max(
          (widget.rounds * 15 * (vocabLength * 0.05) * multiplier!).round(), 1);

      gems = max(
          (widget.rounds * 5 * (vocabLength * 0.05) * multiplier1!).round(), 0);
      steps = widget.rounds;
      word_hint_amount = 1;
      streak = 1;
      chests = 1;
      prefs.setString('lastStreakSet', DateTime.now().toIso8601String());
      print('Trainingsart: xp: $xp');
      print('Trainingsart: gems: $gems');
    });

    if (currentChests < 2 && widget.Trainingsart != 69) {
      await prefs.setInt('chests', currentChests + 1);
      print('-_-_- chests erhöht auf ${currentChests + 1}');
      chest = true;
    } else {
      print('-_-_- chests ist bereits bei Maximum ($currentChests)');
      chest = false;
    }
    setState(() {});
    print('-_-_- chest: $chest');

    _initializeRewards();
    await _setRewards();

    setState(() {
      _isLoading = false; // Ladeanzeige beenden
      _animationState = List.filled(rewards.length, false);

      // Erste Karte soll sofort animiert erscheinen
      if (rewards.isNotEmpty) {
        Future.delayed(const Duration(milliseconds: 300), () {
          setState(() {
            _animationState[0] = true;
          });
        });
      }
    });
  }

  Future<void> _setRewards() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    int currentXp = prefs.getInt('xp') ?? 0;
    int currentGems = prefs.getInt('gems') ?? 0;
    int currentWordHints = prefs.getInt('wordHint') ?? 0;
    int bonus_rewards = prefs.getInt('bonus_rewards') ?? 0;
    int freezes = prefs.getInt('freezes') ?? 0;

    int shields = prefs.getInt('shields') ?? 0;
    int chest_boosters = prefs.getInt('chest_boosters') ?? 0;
    int super_combo = prefs.getInt('super_combo') ?? 0;

    await prefs.setInt('xp', currentXp + xp);
    await prefs.setInt('gems', currentGems + gems);
    await prefs.setInt('wordHint', currentWordHints + word_hint_amount!);
    if(widget.give_reward_booster) {
      await prefs.setInt('bonus_rewards', bonus_rewards + 1);
    }
    if(widget.give_time_freeze) {
      await prefs.setInt('freezes', freezes + 1);
    }
    if(widget.give_shield) {
      await prefs.setInt('shields', bonus_rewards + 1);
    }
    if(widget.give_time_booster) {
      await prefs.setInt('chest_boosters', chest_boosters + 1);
    }
    if(widget.give_super_combo) {
      await prefs.setInt('super_combo', super_combo + 1);
    }

    print('-_-_- xp: ${currentXp + xp}, gems: ${currentGems + gems}');
    print('-_-_-_ wordHints: ${currentWordHints + word_hint_amount!}');
    // await prefs.setInt('chests', 0);
  }

  void _initializeRewards() {
    List<Map<String, dynamic>> tempRewards = [];
    if (widget.xp) {
      tempRewards.add(
          {'title': '${'xp'.tr()}: +$xp', 'icon': Icons.star, 'color': Colors.orange});
    }
    if (widget.gems) {
      tempRewards.add({
        'title': '${'gems'.tr()}: +$gems',
        'icon': Icons.diamond,
        'color': Colors.blue
      });
    }
    if (widget.word_hint) {
      tempRewards.add({
        'title': '${'word_hint'.tr()}: $word_hint_amount',
        'icon': Icons.lightbulb,
        'color': Colors.yellow
      });
    }
    if (widget.give_reward_booster) {
      tempRewards.add({
        'title': '${'reward_booster'.tr()}: 1',
        'icon': Icons.flash_on,
        'color': const Color.fromARGB(255, 255, 125, 3)
      });
    }





    if (widget.give_time_freeze) {
      tempRewards.add({
        'title': '${'time_freeze'.tr()}: 1',
        'icon': Icons.ac_unit,
        'color': Colors.blue
      });
    }
    if (widget.give_shield) {
      tempRewards.add({
        'title': '${'shield'.tr()}: 1',
        'icon': Icons.shield,
        'color': Colors.grey
      });
    }
    if (widget.give_time_booster) {
      tempRewards.add({
        'title': '${'time_booster'.tr()}: 1',
        'icon': Icons.watch,
        'color': Colors.red
      });
    }




    if (widget.step) {
      tempRewards.add({
        'title': '${'steps'.tr()}: +$steps',
        'icon': Icons.directions_walk,
        'color': Colors.purple
      });
    }
    if (widget.plusStreak) {
      tempRewards.add({
        'title': '${'Streak'.tr()}: +$streak',
        'icon': Icons.local_fire_department,
        'color': Colors.orange
      });
    }
    if (widget.chest && chest) {
      tempRewards.add({
        'title': '${'chests'.tr()}: +$chests',
        'icon': Icons.add_box,
        'color': Colors.orange
      });
      print('-_-_- chest: $chest');
    }

    rewards = tempRewards;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: Text('reward'.tr(),
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? Center(
              child:
                  CircularProgressIndicator()) // Zeigt Ladeanimation, bis _initPrefs fertig ist
          : rewards.isEmpty
              ? Center(child: Text("no_rewards_available".tr()))
              : PageView.builder(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: rewards.length,
                  itemBuilder: (context, index) {
                    return AnimatedScale(
                      scale: _animationState[index] ? 1.0 : 0.0, // Pop-Effekt
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOutBack,
                      child: RewardCard(
                        title: rewards[index]['title'],
                        icon: rewards[index]['icon'],
                        color: rewards[index]['color'],
                        onContinue: _onContinue,
                      ),
                    );
                  },
                ),
      bottomNavigationBar: BottomAppBar(
        child: ElevatedButton(
          onPressed: _onContinue,
          child: Text("continue".tr()),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
      ),
    );
  }

  void _onContinue() {
    if (currentRewardIndex < rewards.length - 1) {
      setState(() {
        currentRewardIndex++;
      });

      // Verzögerung für Pop-Animation der neuen Karte
      Future.delayed(const Duration(milliseconds: 200), () {
        setState(() {
          _animationState[currentRewardIndex] = true;
        });
      });

      _pageController.animateToPage(
        currentRewardIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pop(context);
      widget.Trainingsart != 69 ? Navigator.pop(context) : null;
      // Trainingsart != 69 ? Navigator.pop(context) : null;
    }
  }
}

class RewardCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onContinue;

  const RewardCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: MediaQuery.of(context).size.width / 1.5,
            height: MediaQuery.of(context).size.height / 2,
            child: Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 80, color: color),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
