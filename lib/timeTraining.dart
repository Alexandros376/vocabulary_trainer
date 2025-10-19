import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vokabeltrainer/resultScreen.dart';

class timeTraining extends StatefulWidget {
  final List<String> vocabList;
  final bool askForTranslation;
  final String setName;

  final bool isDarkMode;
  final bool is_reward_booster_on;
  final bool is_super_combo_on;
  final bool is_shield_on;

  const timeTraining({
    super.key,
    required this.vocabList,
    required this.askForTranslation,
    required this.setName,
    required this.isDarkMode,
    required this.is_reward_booster_on,
    required this.is_super_combo_on,
    required this.is_shield_on,
  });

  @override
  State<timeTraining> createState() => _timeTrainingState();
}

class _timeTrainingState extends State<timeTraining> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  List<String> shuffledVocabList = [];
  String currentVocab = '';
  String currentAnswer = '';
  TextEditingController answerController = TextEditingController();
  String feedback = '';
  int correctAnswers = 0;
  int totalQuestions = 0;
  List<String> wrongVocabList = [];
  int? percentPoints;
  int rounds = 0;
  int trainingTime = 0; // Gesamtzeit in Sekunden
  Timer? _timer;
  late int totalTimeInSeconds;
  late int remainingTime;
  late Timer countdownTimer;
  bool timeIsUp = false;
  bool? plusStreak;
  int? freezes;
  bool isFrozen = false;
  double hazeOpacity = 0.8;
  int combo = 0;
  bool showShieldIcon = false;
  bool isTimerRunning = false;
  bool? a;
  List<String> schwer = [];

  @override
  void initState() {
    super.initState();
    totalTimeInSeconds = widget.vocabList.length * 5;
    remainingTime = totalTimeInSeconds;
    _startTimer();
    _shuffleVocabList();
    loadPrefs();
    if (widget.is_shield_on) {
      a = true;
    }
  }

  Future<void> showShield() async {
    setState(() {
      showShieldIcon = true;
    });

    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        showShieldIcon = false;
      });
    }
  }

  Future<void> loadPrefs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    freezes = await prefs.getInt('freezes') ?? 0;
  }

  Future<void> freeze() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    freezes = prefs.getInt('freezes') ?? 0;

    if (freezes! >= 1 && !isFrozen) {
      prefs.setInt('freezes', freezes! - 1);

      setState(() {
        isFrozen = true;
        hazeOpacity = 0.8;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("time_stops_15_sec".tr()),
          backgroundColor: Colors.blueAccent,
          duration: Duration(seconds: 2),
        ),
      );

      countdownTimer.cancel(); // Zeit stoppen
      isTimerRunning = false;

      await Future.delayed(const Duration(seconds: 15));

      if (mounted) {
        setState(() {
          isFrozen = false;
        });
        _startTimer();

        // Jetzt erst langsam den Nebel ausblenden
        Timer.periodic(const Duration(milliseconds: 100), (fadeTimer) {
          setState(() {
            hazeOpacity -= 0.05;
            if (hazeOpacity <= 0) {
              hazeOpacity = 0;
              fadeTimer.cancel();
            }
          });
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("not_enough_freezes".tr()),
          backgroundColor: Colors.redAccent,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _shuffleVocabList() {
    shuffledVocabList = List.from(widget.vocabList);
    shuffledVocabList.shuffle(Random());
    correctAnswers = 0;
    totalQuestions = shuffledVocabList.length;
    trainingTime = totalQuestions * 4; // 4 Sekunden pro Vokabel
    remainingTime = trainingTime;
    _getNextVocab();
  }

  void _startTimer() {
    if (isTimerRunning || isFrozen)
      return; // ⛔ Nur starten, wenn nicht eingefroren oder schon aktiv

    isTimerRunning = true;
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingTime > 0) {
        setState(() {
          remainingTime--;
        });
      } else {
        timer.cancel();
        isTimerRunning = false;
        if (!timeIsUp) {
          setState(() {
            timeIsUp = true;
          });
          _showResult();
        }
      }
    });
  }

  void _getNextVocab() {
    if (shuffledVocabList.isEmpty && !timeIsUp) {
      shuffledVocabList = List.from(widget.vocabList);
      shuffledVocabList.shuffle(Random());
    }

    if (shuffledVocabList.isNotEmpty) {
      String vocabPair = shuffledVocabList.removeLast();
      List<String> parts = vocabPair.split(' - ');
      if (widget.askForTranslation) {
        currentVocab = parts[0];
        currentAnswer = parts[1];
      } else {
        currentVocab = parts[1];
        currentAnswer = parts[0];
      }
      setState(() {});
    } else {
      _showResult();
    }
  }

  Future<void> _updateStats() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Vokabeln-Statistik aktualisieren
    int total = prefs.getInt('totalVocabulary') ?? 0;
    total += correctAnswers;
    prefs.setInt('totalVocabulary', total);

    // Streak-Logik
    String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    String? lastStudyDate = prefs.getString('lastStudyDate');
    int lastTimestamp = prefs.getInt('lastStudyTimestamp') ?? 0;
    int currentTimestamp = DateTime.now().millisecondsSinceEpoch ~/
        1000; // Unix-Timestamp (Sekunden)

    if (lastStudyDate == null) {
      // Erste Lektion überhaupt → Streak startet bei 1
      prefs.setInt('streak', 1);
      prefs.setString('lastStudyDate', today);
      prefs.setInt('lastStudyTimestamp', currentTimestamp);
      plusStreak = true;
    } else {
      DateTime lastDate = DateFormat('yyyy-MM-dd').parse(lastStudyDate);
      DateTime currentDate = DateTime.now();
      int difference = currentDate.difference(lastDate).inDays;
      plusStreak = false;

      if (difference == 1 && currentTimestamp - lastTimestamp >= 12 * 3600) {
        // Wenn genau 1 Tag vergangen ist UND mindestens 12 Stunden vergangen sind → Streak +1
        int streak = (prefs.getInt('streak') ?? 0) + 1;
        prefs.setInt('streak', streak);
        plusStreak = true;
      } else if (difference > 1) {
        // Wenn mehr als 1 Tag vergangen ist, Streak auf 0 zurücksetzen
        prefs.setInt('streak', 0);
        plusStreak = true;
      }
    }

    // Speichere das heutige Datum und den aktuellen Zeitstempel
    prefs.setString('lastStudyDate', today);
    prefs.setInt('lastStudyTimestamp', currentTimestamp);
  }

  void _showResult() async {
    countdownTimer.cancel();
    _updateStats();
    double percentage =
        (totalQuestions > 0) ? (correctAnswers / totalQuestions) * 100 : 0.0;

    // Navigiere zum ResultScreen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResultScreen(
          is_super_combo_on: widget.is_super_combo_on,
          combo: combo,
          is_reward_booster_on: widget.is_reward_booster_on,
          setName: widget.setName,
          correctAnswers: correctAnswers,
          totalQuestions: totalQuestions,
          rounds: 1,
          percentage: (totalQuestions > 0)
              ? (correctAnswers / totalQuestions) * 100
              : 0.0,
          onRetry: _shuffleVocabList,
          onRepeatErrors: wrongVocabList.isNotEmpty
              ? () {
                  setState(() {
                    shuffledVocabList = List.from(wrongVocabList);
                    wrongVocabList.clear();
                  });
                  _getNextVocab();
                }
              : null,
          plusStreak: plusStreak!,
          Trainingsart: 3,
        ),
      ),
    );
  }

  Future<void> _checkAnswer() async {
    List<String> correctTranslations =
        currentAnswer.split(',').map((e) => e.trim().toLowerCase()).toList();
    List<String> userAnswers = answerController.text
        .trim()
        .split(',')
        .map((e) => e.trim().toLowerCase())
        .toList();

    bool isCorrect = userAnswers.any((userAnswer) =>
        correctTranslations.any((translation) => userAnswer == translation));

    SharedPreferences prefs = await SharedPreferences.getInstance();
    int totalLearned = prefs.getInt('totalLearned') ?? 0;
    schwer = prefs.getStringList('schwierig') ?? [];

    if (isCorrect) {
      setState(() {
        feedback = 'correct'.tr().toUpperCase();
        correctAnswers++;
        prefs.setInt('totalLearned', totalLearned + 1);
        widget.is_super_combo_on ? combo++ : null;
      });
    } else {
      setState(() {
        feedback = 'wrong'
            .tr()
            .toUpperCase(); // Wird nur angezeigt, aber nicht gezählt
        if (widget.is_shield_on == false && a == true) {
          combo = 0;
        } else {
          correctAnswers++;
          prefs.setInt('totalLearned', totalLearned + 1);
          widget.is_super_combo_on ? combo++ : null;
          showShield();
          a = true;
        }

        if (!schwer.contains('$currentVocab - $currentAnswer')) {
          schwer.add('$currentVocab - $currentAnswer');
          prefs.setStringList('schwierig', schwer);
          print('schwer: $schwer');
        }
      });
    }

    answerController.clear();

    Future.delayed(const Duration(milliseconds: 400), _getNextVocab);
  }

  @override
  void dispose() {
    countdownTimer.cancel();
    isTimerRunning = false;
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "$correctAnswers ${'right_answers'.tr()}",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: Text(
                      "${'time'.tr()}: ${remainingTime}s",
                      style: TextStyle(fontSize: 16),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.ac_unit, color: Colors.blue),
            SizedBox(width: 4),
            Text('x$freezes'),
          ],
        ),
        centerTitle: true,
        foregroundColor: Colors.white,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(4.0),
          child: LinearProgressIndicator(
            value: (correctAnswers + wrongVocabList.length) / totalQuestions,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(Colors.greenAccent),
          ),
        ),
      ),
      body: Stack(
        children: [
          if (isFrozen)
            AnimatedOpacity(
              opacity: hazeOpacity,
              duration: const Duration(milliseconds: 100),
              child: Container(
                color: Colors.blueGrey.withOpacity(0.4),
              ),
            ),
          SafeArea(
            child: SingleChildScrollView(
              reverse: true,
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 30),
                  if (currentVocab.isNotEmpty)
                    Text(
                      widget.askForTranslation
                          ? '${'how_do_you_say'.tr()} $currentVocab?'
                          : '${'how_do_you_say'.tr()} $currentVocab?',
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                  const SizedBox(height: 40),
                  TextField(
                    autocorrect: false,
                    enableSuggestions: false,
                    controller: answerController,
                    style: const TextStyle(fontSize: 18, color: Colors.black),
                    decoration: InputDecoration(
                      hintText: 'type_vocab'.tr(),
                      hintStyle: const TextStyle(color: Colors.grey),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 15, horizontal: 20),
                      filled: true,
                      fillColor: Colors.grey[200],
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _checkAnswer,
                      child: Text('check'.tr(), style: TextStyle(fontSize: 18)),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.blueAccent,
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 36),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 5,
                      ),
                    ),
                  ),
                  SizedBox(height: 30),
                  
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              onTap: freeze,
              child: Container(
                height: 60,
                decoration: BoxDecoration(
                  color: widget.isDarkMode == false
                      ? const Color.fromARGB(255, 0, 157, 255)
                      : Colors.grey[800]?.withOpacity(0.5),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lightbulb, color: Colors.yellow, size: 28),
                    SizedBox(width: 10),
                    Text(
                      'freeze'.tr(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (showShieldIcon)
            Center(
              child: AnimatedOpacity(
                opacity: showShieldIcon ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: Icon(
                  Icons.shield,
                  color: Colors.grey.withOpacity(0.8),
                  size: 250,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
