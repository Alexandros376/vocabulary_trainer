import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vokabeltrainer/resultScreen.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_langdetect/flutter_langdetect.dart' as langdetect;

class FlashcardTraining extends StatefulWidget {
  final List<String> vocabList;
  final bool askForTranslation;
  final String setName;

  final bool isDarkMode;
  final bool is_reward_booster_on;
  final bool is_super_combo_on;
  final bool is_shield_on;

  const FlashcardTraining({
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
  State<FlashcardTraining> createState() => _FlashcardTrainingState();
}

class _FlashcardTrainingState extends State<FlashcardTraining>
    with TickerProviderStateMixin {
  List<String> schwer = [];
  List<String> shuffledVocabList = [];
  String currentVocab = '';
  String currentAnswer = '';
  bool showAnswer = false;
  int correctAnswers = 0;
  int totalQuestions = 0;
  List<String> wrongVocabList = [];
  late AnimationController _controller;
  late Animation<double> _flipAnimation;
  late Offset _offset = Offset.zero;
  late AnimationController _dragController;
  bool? plusStreak = false;
  int rounds = 0;
  int Trainingsart = 2;
  int combo = 0;
  bool showShieldIcon = false;
  late AnimationController _shieldController;
  late Animation<Offset> _shieldOffsetAnimation;
  bool? a;
  final FlutterTts flutterTts = FlutterTts();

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
    _dragController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..addListener(() {
        setState(() {});
      });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _flipAnimation = Tween<double>(begin: 0, end: pi).animate(_controller);

    _shuffleVocabList();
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

  @override
  void dispose() {
    _controller.dispose();
    _dragController.dispose();
    super.dispose();
  }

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

  void _shuffleVocabList() {
    shuffledVocabList = List.from(widget.vocabList)..shuffle(Random());
    correctAnswers = 0;
    totalQuestions = shuffledVocabList.length;
    _getNextVocab();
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

      setState(() {
        showAnswer = false;
        _controller.reset();
      });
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
      rounds = rounds + 1;
      print("rounds: $rounds");
    }

    // Navigiere zum ResultScreen mit Swipe-Effekt
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => ResultScreen(
          is_super_combo_on: widget.is_super_combo_on,
          combo: combo,
          is_reward_booster_on: widget.is_reward_booster_on,
          plusStreak: plusStreak ?? false,
          correctAnswers: correctAnswers,
          totalQuestions: totalQuestions,
          setName: widget.setName,
          Trainingsart: Trainingsart,
          rounds: rounds,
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

  Future<int> _getSetLevel(String setName) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('set_level_$setName') ?? 0;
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
        setState(() {
          plusStreak = true;
        });
      } else if (difference > 1) {
        // Wenn mehr als 1 Tag vergangen ist, Streak auf 0 zurücksetzen
        prefs.setInt('streak', 0);
      }
    }

    // Speichere das heutige Datum und den aktuellen Zeitstempel
    prefs.setString('lastStudyDate', today);
    prefs.setInt('lastStudyTimestamp', currentTimestamp);
  }

  Future<void> _onSwipe(bool correct) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int totalLearned = prefs.getInt('totalLearned') ?? 0;
    schwer = prefs.getStringList('schwierig') ?? [];

    // setState(() async {
      if (correct) {
        setState(() {
          correctAnswers++;
        });
        print("korrekt: $correctAnswers");
        widget.is_super_combo_on ? combo++ : null;
        prefs.setInt('totalLearned', totalLearned + 1);
      } else {
        if (widget.is_shield_on == false || a == true) {
          wrongVocabList.add('$currentVocab - $currentAnswer');
          combo = 0;
        } else {
          setState(() {
            correctAnswers++;
          });
          
          widget.is_super_combo_on ? combo++ : null;
          prefs.setInt('totalLearned', totalLearned + 1);
          showShield();
          a = true;
        }
        // print("korrekt: $correctAnswers");

        if (!schwer.contains('$currentVocab - $currentAnswer')) {
          schwer.add('$currentVocab - $currentAnswer');
          prefs.setStringList('schwierig', schwer);
          print('schwer: $schwer');
        }
      }
      _getNextVocab();
    // });
    // print("korrekt: $correctAnswers");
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
    totalHints >= 1 ? prefs.setInt('wordHint', totalHints - 1) : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "${correctAnswers + wrongVocabList.length} ${'of'.tr()} ${totalQuestions}",
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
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
          Positioned(
            top: 10,
            left: -5,
            child: Container(
              width: 70,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  shuffledVocabList.length == 0
                      ? '${'wrong'.tr().toUpperCase()}'
                      : '${wrongVocabList.length}', // Wenn die Liste nicht leer ist, zeige die Anzahl der Elemente an
                  // Wenn die Liste leer ist, zeige 'Falsch' an
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                  ),
                ),
              ),
            ),
          ),

          // 🟢 Rechts oben: "Richtig"
          Positioned(
            top: 10,
            right: -5,
            child: Container(
              width: 70,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                  child: shuffledVocabList.length == 0
                      ? Text(
                          'correct'.tr().toUpperCase(),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 17,
                          ),
                        )
                      : Text(
                          '$correctAnswers',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 17,
                          ),
                        )),
            ),
          ),
          // 🔥 Links: Fade-in (Rot)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: (_offset.dx < 0 ? _offset.dx.abs() : 0)
                  .clamp(0.0, 150.0)
                  .toDouble(),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.red
                        .withOpacity((_offset.dx.abs() / 200).clamp(0.0, 0.6)),
                    Colors.red.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),
          // ✅ Rechts: Fade-in (Grün)
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: (_offset.dx > 0 ? _offset.dx.abs() : 0)
                  .clamp(0.0, 150.0)
                  .toDouble(),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                  colors: [
                    Colors.green
                        .withOpacity((_offset.dx.abs() / 200).clamp(0.0, 0.6)),
                    Colors.green.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),
          // 🃏 Flashcard-Logik
          Center(
            child: GestureDetector(
              onTap: () {
                if (!_controller.isAnimating) {
                  if (showAnswer) {
                    _controller.reverse();
                  } else {
                    _controller.forward();
                  }
                  setState(() {
                    showAnswer = !showAnswer;
                  });
                }
              },
              onHorizontalDragUpdate: (details) {
                setState(() {
                  _offset += Offset(details.primaryDelta!, 0);
                });
              },
              onHorizontalDragEnd: (details) {
                if (_offset.dx.abs() > 100) {
                  bool correct = _offset.dx > 0;
                  _dragController.forward().then((_) {
                    _onSwipe(correct);
                    _offset = Offset.zero;
                    _dragController.reset();
                  });
                } else {
                  _dragController.reverse().then((_) {
                    _offset = Offset.zero;
                  });
                }
              },
              child: AnimatedBuilder(
                animation: _flipAnimation,
                builder: (context, child) {
                  final isFlipped = _flipAnimation.value >= pi / 2;
                  return Transform.translate(
                    offset: _offset,
                    child: Transform.rotate(
                      angle: _offset.dx / 500,
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY(_flipAnimation.value),
                        child: Container(
                          width: 300,
                          height: 200,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(color: Colors.black26, blurRadius: 10),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Stack(
                              children: [
                                // Lautsprecher-Button oben links
                                Positioned(
                                  top: 8,
                                  right: isFlipped ? 8 : null,
                                  left: isFlipped ? null : 8,
                                  child: ElevatedButton(
                                      onPressed: () {
                                        isFlipped
                                            ? speak(currentAnswer)
                                            : speak(currentVocab);
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        padding: const EdgeInsets.all(10),
                                        elevation: 0,
                                      ),
                                      child: Transform(
                                        alignment: Alignment.center,
                                        transform: Matrix4.rotationY(isFlipped ? 3.1416 : 0), // 180° in Radiant
                                        child: Icon(Icons.volume_up,
                                            size: 30, color: Colors.black),
                                      )),
                                ),
                                // Text (Vorder- oder Rückseite)
                                Align(
                                  alignment: Alignment.center,
                                  child: Transform(
                                    alignment: Alignment.center,
                                    transform:
                                        Matrix4.rotationY(isFlipped ? pi : 0),
                                    child: Text(
                                      isFlipped ? currentAnswer : currentVocab,
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              onTap: () {
                showHint(context);
              },
              child: SizedBox(
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.08,
                child: Container(
                  decoration: BoxDecoration(
                    color: widget.isDarkMode == false
                        ? const Color.fromARGB(255, 0, 157, 255)
                        : Colors.grey[800]?.withOpacity(0.5),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8, right: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lightbulb, color: Colors.yellow, size: 28),
                        Text(
                          'hint'.tr(),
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
                          "${'shield'.tr()} ${'activated_small'.tr()}!",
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
