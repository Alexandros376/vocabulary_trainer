import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vokabeltrainer/resultScreen.dart';
import 'package:vibration/vibration.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_langdetect/flutter_langdetect.dart' as langdetect;

class Writetraining extends StatefulWidget {
  final List<String> vocabList;
  final bool askForTranslation;
  final String setName;

  final bool isDarkMode;
  final bool is_reward_booster_on;
  final bool is_super_combo_on;
  final bool is_shield_on;
  // final int rounds;

  const Writetraining({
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
  State<Writetraining> createState() => _WritetrainingState();
}

class _WritetrainingState extends State<Writetraining>
    with TickerProviderStateMixin {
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
  int Trainingsart = 1;
  int? totalHints;
  int combo = 0;
  bool showShieldIcon = false;
  late AnimationController _shieldController;
  late Animation<Offset> _shieldOffsetAnimation;
  bool? a;
  List<String> schwer = [];

  final FlutterTts flutterTts = FlutterTts();

  Future<void> speak(String text) async {
    List<dynamic> languages = await flutterTts.getLanguages;
    print("Verfügbare Sprachen: $languages");
    String language = langdetect.detect(text);
    String region = "US";
    print("language: $language");

    switch (language) {
      case "uk":
        language = "ru";
        region = "RU";
      case "ru":
        language = "ru";
        region = "RU";
      case "bg":
        language = "ru";
        region = "RU";
      case "el":
        language = "el";
        region = "GR";
      case "de":
        language = "de";
        region = "DE";
      case "fra":
        language = "fr";
        region = "FR";
      case "ita":
        language = "it";
        region = "IT";
      case "hin":
        language = "hin";
        region = "IN";
      case "es":
        language = "spa";
        region = "default";
      case "pol":
        language = "pol";
        region = "default";
      case "vie":
        language = "vie";
        region = "default";
      case "eng":
        language = "eng";
        region = "US";
      case "tha":
        language = "tha";
        region = "default";
      default:
        language = "default";
        region = "default";
    }
    print("language: $language");

    await flutterTts
        .setLanguage("$language-$region"); // Sprache z. B. "de-DE", "en-US"
    await flutterTts.setPitch(1.0); // Tonhöhe (0.5–2.0)
    await flutterTts.setSpeechRate(0.5); // Sprechgeschwindigkeit (0.0–1.0)
    await flutterTts.speak(text); // Startet Sprachausgabe
  }

  @override
  void initState() {
    super.initState();
    if (widget.is_shield_on) {
      a = false;
    }
    _shieldController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _shieldOffsetAnimation = Tween<Offset>(
      begin: Offset(0.0, -1.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _shieldController,
      curve: Curves.easeOut,
    ));
    _shuffleVocabList();
    getPrefs();
  }

  Future<void> showShield() async {
    setState(() {
      showShieldIcon = true;
    });
    _shieldController.forward(); // Slide in

    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      _shieldController.reverse(); // Slide out
      setState(() {
        showShieldIcon = false;
      });
    }
  }

  Future<void> _shuffleVocabList() async {
    shuffledVocabList = List.from(widget.vocabList);
    shuffledVocabList.shuffle(Random());
    correctAnswers = 0;
    totalQuestions = shuffledVocabList.length;
    _getNextVocab();
  }

  Future<void> getPrefs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int hints = await prefs.getInt('wordHint') ?? 0;
    setState(() {
      totalHints = hints;
    });
  }

  void _getNextVocab() {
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

  void _showResult() async {
    _updateStats();
    double percentage =
        (totalQuestions > 0) ? (correctAnswers / totalQuestions) * 100 : 0.0;

    // Wenn 100% erreicht wurden, erhöhe die Stufe
    if (percentage == 100) {
      increaseSetLevel(widget.setName);
    }

    // Navigiere zum ResultScreen
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => ResultScreen(
          combo: combo,
          is_super_combo_on: widget.is_super_combo_on,
          is_reward_booster_on: widget.is_reward_booster_on,
          setName: widget.setName,
          correctAnswers: correctAnswers,
          totalQuestions: totalQuestions,
          Trainingsart: Trainingsart,
          rounds: rounds + 1,
          percentage: percentage,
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
          plusStreak: true,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0); // Ausgangspunkt rechts
          const end = Offset.zero; // Zielpunkt (kein Versatz)
          const curve = Curves.easeInOut;

          var tween =
              Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);

          return SlideTransition(position: offsetAnimation, child: child);
        },
      ),
    );
  }

  Future<void> increaseSetLevel(String setName) async {
    setName = await widget.setName;
    Map<String, int> loadedLevels = {};
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int currentLevel = prefs.getInt('set_level_$setName') ?? 0;
    loadedLevels[setName] = currentLevel;
    int newLevel = currentLevel + 1;

    await prefs.setInt('set_level_$setName', newLevel);
    int dieStufe = await prefs.getInt('set_level_$setName') ?? 0;
    print("DEBUG: Stufe von '$setName' auf $dieStufe erhöht");

    setState(() {
      var setLevel; // temporäre Lösung
      setLevel[setName] = newLevel;
    });
    setState(() {});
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
    } else {
      DateTime lastDate = DateFormat('yyyy-MM-dd').parse(lastStudyDate);
      DateTime currentDate = DateTime.now();
      int difference = currentDate.difference(lastDate).inDays;

      if (difference == 1 && currentTimestamp - lastTimestamp >= 12 * 3600) {
        // Wenn genau 1 Tag vergangen ist UND mindestens 12 Stunden vergangen sind → Streak +1
        int streak = (prefs.getInt('streak') ?? 0) + 1;
        prefs.setInt('streak', streak);
      } else if (difference > 1) {
        // Wenn mehr als 1 Tag vergangen ist, Streak auf 0 zurücksetzen
        prefs.setInt('streak', 0);
      }
    }

    // Speichere das heutige Datum und den aktuellen Zeitstempel
    prefs.setString('lastStudyDate', today);
    prefs.setInt('lastStudyTimestamp', currentTimestamp);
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

    if (isCorrect) {
      final prefs = await SharedPreferences.getInstance();
      int totalLearned = prefs.getInt('totalLearned') ?? 0;
      await prefs.setInt('totalLearned', totalLearned + 1);

      setState(() {
        feedback = 'correct'.tr();
        correctAnswers++;
        if (widget.is_super_combo_on) combo++;
      });
    } else {
      if (widget.is_shield_on == false || a == true) {
        if (await Vibration.hasVibrator() ?? false) {
          Vibration.vibrate();
        } else {
          print("Kein Vibrationsmotor vorhanden");
        }

        setState(() {
          feedback = 'wrong_try_again'.tr();
          wrongVocabList.add('$currentVocab - $currentAnswer');
          combo = 0;
        });
      } else {
        final prefs = await SharedPreferences.getInstance();
        int totalLearned = prefs.getInt('totalLearned') ?? 0;
        await prefs.setInt('totalLearned', totalLearned + 1);

        setState(() {
          feedback = 'correct'.tr();
          correctAnswers++;
          if (widget.is_super_combo_on) combo++;
          a = true;
        });
      }

      if (!schwer.contains('$currentVocab - $currentAnswer')) {
        schwer.add('$currentVocab - $currentAnswer');
        prefs.setStringList('schwierig', schwer);
        print('schwer: $schwer');
      }
    }

    answerController.clear();

    if (shuffledVocabList.isEmpty) {
      Future.delayed(const Duration(seconds: 1), _showResult);

    } else {
      await Future.delayed(const Duration(milliseconds: 300), () {
        setState(() {
          _currentPage++;
        });
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      });
      feedback = "";
      await Future.delayed(const Duration(milliseconds: 400), _getNextVocab);
    }
    
  }

  Future<void> showHint(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int totalHints = prefs.getInt('wordHint') ?? 0;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: totalHints >= 1 ? Text('hint1'.tr()) : Text("sorry".tr()),
          content: totalHints >= 1
              ? Text("${'first_letter'.tr()}${currentAnswer[0]}")
              : Text("you_have_no_hint".tr()),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Fenster schließen
                // wenn man lösung bekommen hat, dann 1 hint weniger inventar
                // wenn man bei writetraining oder so ist, dann Anfangsbuchstaben automatisch aufschreiben
              },
              child: Text("ok".tr()),
            ),
          ],
        );
      },
    );
    setState(() {
      totalHints >= 1 ? prefs.setInt('wordHint', totalHints - 1) : null;
      totalHints >= 1 ? answerController.text = currentAnswer[0] : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Spacer(),
            Text(
              "${correctAnswers + wrongVocabList.length} ${'of'.tr()} $totalQuestions",
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            Spacer(),
            Icon(Icons.lightbulb, color: Colors.yellow, size: 28),
            Text(
              " x${totalHints ?? 0}",
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: true,
        foregroundColor: Colors.white,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(4.0), // Höhe der Progress-Bar
          child: LinearProgressIndicator(
            value: (correctAnswers + wrongVocabList.length) /
                totalQuestions, // Fortschritt berechnen
            backgroundColor: Colors.grey[300], // Hintergrundfarbe
            valueColor: AlwaysStoppedAnimation<Color>(
                Colors.greenAccent), // Fortschrittsfarbe
          ),
        ),
      ),
      body: Stack(
        children: [
            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.99,
                  colors: feedback == 'wrong_try_again'.tr() ? [
                    Colors.red.withOpacity(0.0),
                    Colors.red.withOpacity(0.55),
                    Colors.red
                        .withOpacity(1.0),
                  ] : feedback == 'correct'.tr() ? [
                    Colors.green.withOpacity(0.0),
                    Colors.green.withOpacity(0.55),
                    Colors.green
                        .withOpacity(1.0),
                  ] : [],
                  stops: [
                    0.5,
                    0.85,
                    1.0
                  ], // je näher 1.0, desto weiter außen der Effekt
                ),
              ),
              width: double.infinity,
              height: double.infinity,
            ),

          Padding(
            padding: const EdgeInsets.all(24.0),
            child: PageView.builder(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalQuestions,
              itemBuilder: (context, index) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (currentVocab.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            widget.askForTranslation
                                ? '${'how_do_you_say'.tr()}:\n"$currentVocab"?'
                                : '${'how_do_you_say'.tr()}:\n"$currentVocab"?',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      const SizedBox(height: 32),
                      TextField(
                        autocorrect: false,
                        enableSuggestions: false,
                        controller: answerController,
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.black, // Textfarbe
                        ),
                        decoration: InputDecoration(
                          hintText: 'type_answer'.tr(),
                          hintStyle: const TextStyle(color: Colors.grey),
                          filled: true,
                          fillColor: Colors
                              .white, // Hintergrund (weiß, damit Text sichtbar ist)
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.blue, // Standard-Border-Farbe
                              width: 2,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.blue, // Wenn nicht fokussiert
                              width: 2,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.blue, // Wenn fokussiert
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: Flex(
                          direction: Axis.horizontal, // Zeilenanordnung
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _checkAnswer,
                                child: Text(
                                  'check'.tr(),
                                  style: TextStyle(fontSize: 18),
                                ),
                                style: ElevatedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  backgroundColor: Colors.blueAccent,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 16, horizontal: 24),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  elevation: 4,
                                ),
                              ),
                            ),
                            SizedBox(
                                width:
                                    12), // Abstand zwischen Button und Lautsprecher
                            ElevatedButton(
                              onPressed: () {
                                speak(currentVocab);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueAccent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.all(
                                    14), // sorgt für quadratische Form
                                elevation: 4,
                              ),
                              child: Icon(Icons.volume_up,
                                  size: 28, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 30)
                    ],
                  ),
                );
              },
            ),
          ),

          // HINT-BUTTON fix unten
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: GestureDetector(
              onTap: () => showHint(context),
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  color: widget.isDarkMode == false
                      ? const Color.fromARGB(255, 0, 157, 255)
                      : Colors.grey[850],
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      offset: const Offset(0, -1),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lightbulb, color: Colors.yellow, size: 26),
                    SizedBox(width: 8),
                    Text(
                      'hint'.tr(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (showShieldIcon)
            Positioned(
              top: 80,
              right: 20,
              child: SlideTransition(
                position: _shieldOffsetAnimation,
                child: FadeTransition(
                  opacity: _shieldController,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.blueAccent,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 6,
                          offset: Offset(2, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.shield, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          "${'shield'.tr()} ${'activated_small'.tr()}",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
