import 'dart:math';
import 'package:flutter/material.dart';
import 'package:vokabeltrainer/reward.dart';

class Boosterspage extends StatefulWidget {
  final bool is_reward_booster_on;
  final int combo;
  final int Trainingsart;
  final bool xp;
  final String setName;
  final bool gems;
  final bool step;
  final bool streak;
  final bool chest;
  final int rounds;
  final bool plusStreak;
  final bool word_hint;

  const Boosterspage({
    super.key,
    required this.is_reward_booster_on,
    required this.combo,
    required this.Trainingsart,
    required this.xp,
    required this.setName,
    required this.gems,
    required this.step,
    required this.streak,
    required this.chest,
    required this.rounds,
    required this.plusStreak,
    required this.word_hint,
  });

  @override
  State<Boosterspage> createState() => _BoosterspageState();
}

class _BoosterspageState extends State<Boosterspage> {
  @override
  Widget build(BuildContext context) {
    final comboMultiplier = pow(widget.combo, 1.1).toStringAsFixed(0);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Boosters Page Title
              Text(
                "Boosters",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 32),

              // Boosters List
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.is_reward_booster_on) ...[
                        Row(
                          children: const [
                            Icon(Icons.flash_on, color: Colors.orange),
                            SizedBox(width: 10),
                            Text(
                              'Reward Booster',
                              style: TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Belohnungen x2',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (widget.combo >= 1) ...[
                        Row(
                          children: const [
                            Icon(Icons.local_fire_department,
                                color: Colors.red),
                            SizedBox(width: 10),
                            Text(
                              'Combo!',
                              style: TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Belohnungen x$comboMultiplier',
                          style: const TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(
                  height: 32), // Add space between button and previous section

              // Continue to Reward Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Reward(
                          combo: widget.combo,
                          is_reward_booster_on: widget.is_reward_booster_on,
                          Trainingsart: widget.Trainingsart,
                          xp: widget.xp,
                          setName: widget.setName,
                          gems: widget.gems,
                          step: widget.step,
                          streak: widget.streak,
                          chest: widget.chest,
                          rounds: widget.rounds,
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
                  },
                  icon: const Icon(Icons.arrow_forward, color: Colors.white),
                  label: const Text('Continue to Reward'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.blueAccent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
