import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: VibrationTest(),
    );
  }
}

class VibrationTest extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Vibration Test")),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            if (await Vibration.hasVibrator() ?? false) {
              Vibration.vibrate();
            } else {
              print("Keine Vibration möglich.");
            }
          },
          child: Text("Vibrieren lassen"),
        ),
      ),
    );
  }
}
