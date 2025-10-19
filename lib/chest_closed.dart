import 'package:flutter/material.dart';

class chest_closed extends StatelessWidget {
  const chest_closed({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      height: 100,
      child: CustomPaint(
        painter: _TreasureChestPainter(),
      ),
    );
  }
}

class _TreasureChestPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Farben
    final gold = Colors.amber[600]!;
    final darkGold = Colors.amber[800]!;
    final brown = Colors.brown[700]!;
    final darkBrown = Colors.brown[900]!;

    // Truhenkörper (Unterteil)
    paint.color = gold;
    final bodyRect = Rect.fromLTWH(10, 40, 80, 40);
    canvas.drawRRect(
        RRect.fromRectAndRadius(bodyRect, Radius.circular(10)), paint);

    // Seitenteile (goldene Verstärkungen)
    paint.color = darkGold;
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(10, 40, 10, 40), Radius.circular(5)), paint);
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(80, 40, 10, 40), Radius.circular(5)), paint);

    // Deckel
    paint.color = darkBrown;
    final lidRect = Rect.fromLTWH(5, 15, 90, 30);
    canvas.drawRRect(
        RRect.fromRectAndRadius(lidRect, Radius.circular(15)), paint);

    // Dunkle Holzleisten (Deckel)
    paint.color = brown;
    canvas.drawRect(Rect.fromLTWH(15, 22, 70, 6), paint);
    canvas.drawRect(Rect.fromLTWH(15, 32, 70, 6), paint);

    // Schloss
    paint.color = Colors.orange[800]!;
    final lockRect = Rect.fromLTWH(42, 38, 16, 20);
    canvas.drawRRect(
        RRect.fromRectAndRadius(lockRect, Radius.circular(5)), paint);
    
    // Schlossloch
    paint.color = Colors.black;
    canvas.drawCircle(Offset(50, 45), 3, paint);
    canvas.drawRect(Rect.fromLTWH(48, 48, 4, 5), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
