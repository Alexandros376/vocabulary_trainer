import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vokabeltrainer/boostersPage.dart';
import 'package:vokabeltrainer/reward.dart';

class ResultScreen extends StatefulWidget {
  final int correctAnswers;
  final int totalQuestions;
  final double percentage;
  final VoidCallback onRetry;
  final VoidCallback? onRepeatErrors;
  int rounds;
  final bool plusStreak;
  final String setName;
  final int Trainingsart;
  final bool is_reward_booster_on;
  final int combo;
  final bool is_super_combo_on;

  ResultScreen({
    super.key,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.percentage,
    required this.onRetry,
    this.onRepeatErrors,
    required this.rounds,
    required this.plusStreak,
    required this.setName,
    required this.Trainingsart,
    required this.is_reward_booster_on,
    required this.combo,
    required this.is_super_combo_on,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool xp = true;
  bool gems = true;
  bool step = true;
  bool streak = true;
  bool chest = true;
  late bool plusStreak;
  late int Trainingsart;

  late int rounds;

  @override
  void initState() {
    super.initState();
    rounds = widget.rounds;
    plusStreak = widget.plusStreak;
    print("boosteron? ${widget.is_reward_booster_on}");
  }

  @override
  Widget build(BuildContext context) {
    rounds = rounds ?? 1;
    return Scaffold(
      appBar: AppBar(
          foregroundColor: Colors.white,
          title: Text("result".tr(),
              style: TextStyle(fontWeight: FontWeight.bold)),
          automaticallyImplyLeading: false),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Card(
              // color: Colors.black87, // Dunkler Hintergrund für bessere Sichtbarkeit
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 5,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Text(
                      'result'.tr(),
                      style:
                          TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${widget.correctAnswers} ${'of'.tr()} ${widget.totalQuestions} ${'correct'.tr().toLowerCase()}!',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${widget.percentage.toStringAsFixed(2)}%',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: widget.percentage >= 50
                            ? Colors.greenAccent
                            : Colors.redAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 80),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context, widget.rounds);
                widget.onRetry();
              },
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                minimumSize: Size(MediaQuery.of(context).size.width * 0.56, 48),
                backgroundColor: Colors.blue,
              ),
              child: Text("again".tr(),
                  style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
            if (widget.onRepeatErrors != null && widget.Trainingsart != 3) ...[
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  widget.onRepeatErrors!();
                  SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  await prefs.setBool('firstTry', false);
                },
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                  minimumSize:
                      Size(MediaQuery.of(context).size.width * 0.56, 48),
                  backgroundColor: Colors.orange,
                ),
                child: Text("repeat_mistakes".tr(),
                    style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ],
            const SizedBox(height: 10),
            TextButton(
              onPressed: () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                if (widget.onRepeatErrors == 0) {}
                Navigator.pop(context);
                Navigator.pop(context);
                widget.Trainingsart != 69 ? Navigator.pop(context) : null;
                if (widget.percentage >= 100) {
                  if (widget.is_reward_booster_on == false &&
                      widget.is_super_combo_on == false) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Reward(
                          combo: widget.combo,
                          is_reward_booster_on: widget.is_reward_booster_on,
                          Trainingsart: widget.Trainingsart,
                          xp: xp,
                          setName: widget.setName,
                          gems: gems,
                          step: step,
                          streak: streak,
                          chest: chest,
                          rounds: rounds,
                          plusStreak: widget.plusStreak,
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
                  } else {
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (_, __, ___) => Boosterspage(
                          combo: widget.combo,
                          is_reward_booster_on: widget.is_reward_booster_on,
                          Trainingsart: widget.Trainingsart,
                          xp: xp,
                          setName: widget.setName,
                          gems: gems,
                          step: step,
                          streak: streak,
                          chest: chest,
                          rounds: rounds,
                          plusStreak: widget.plusStreak,
                          word_hint: false,
                        ),
                        transitionsBuilder:
                            (context, animation, secondaryAnimation, child) {
                          return ScaleTransition(
                            scale: Tween<double>(begin: 0.95, end: 1.0)
                                .chain(CurveTween(curve: Curves.easeOut))
                                .animate(animation),
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          );
                        },
                        transitionDuration: const Duration(milliseconds: 200),
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                minimumSize: Size(MediaQuery.of(context).size.width * 0.56, 48),
                backgroundColor: Colors.red,
              ),
              child: Text("end".tr(),
                  style: TextStyle(fontSize: 16, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
