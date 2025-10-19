import 'dart:math';
import 'package:flutter/material.dart';

class chest_open extends StatelessWidget {
  const chest_open({super.key});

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
  // Funktion für den Blitz-Pfad (muss vor Verwendung definiert sein)
  Path createLightningPath(double x, double y, double scale, double rotationDegrees) {
    final path = Path();
    path.moveTo(x, y);
    path.lineTo(x + 6 * scale, y);
    path.lineTo(x + 1 * scale, y + 8 * scale);
    path.lineTo(x + 7 * scale, y + 8 * scale);
    path.lineTo(x - 2 * scale, y + 22 * scale);
    path.lineTo(x + 3 * scale, y + 10 * scale);
    path.lineTo(x - 3 * scale, y + 10 * scale);
    path.close();

    // 🔄 Drehung (um Mittelpunkt des Pfades)
    final radians = rotationDegrees * pi / 180;

    // Mittelpunkt berechnen
    final centerX = x;
    final centerY = y + 11 * scale;

    final matrix = Matrix4.identity()
      ..translate(centerX, centerY)
      ..rotateZ(radians)
      ..translate(-centerX, -centerY);

    return path.transform(matrix.storage);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Farben für die Truhe
    final gold = Colors.amber[600]!;
    final darkGold = Colors.amber[800]!;
    final brown = Colors.brown[700]!;
    final darkBrown = Colors.brown[900]!;
    final glassColor = Colors.yellow[300]!;
    final socketColor = Colors.grey[600]!;
    final filamentColor = Colors.yellow[700]!;

    paint.color = Colors.orange[800]!;
    final lockRect = Rect.fromLTWH(42, 17, 16, 20);
    canvas.drawRRect(
        RRect.fromRectAndRadius(lockRect, Radius.circular(5)), paint);
    // Deckel
    paint.color = darkBrown;
    final lidRect = Rect.fromLTWH(3, 25, 90, 20);
    canvas.drawRRect(
        RRect.fromRectAndRadius(lidRect, Radius.circular(15)), paint);

    paint.color = brown;
    canvas.drawRect(Rect.fromLTWH(15, 32, 70, 6), paint);

    void drawLightbulb(Canvas canvas, double x, double y, double radius, Color glassColor, Color socketColor, Color filamentColor) {
  final paint = Paint()..style = PaintingStyle.fill;

  // Glühbirne - Glas
  paint.color = glassColor;
  canvas.drawCircle(Offset(x, y), radius, paint);

  // Glühbirne - Sockel (Metall) - größer und auffälliger
  paint.color = socketColor;
  final socketRect = Rect.fromLTWH(x - radius / 2, y + radius, radius, radius / 2); // größerer Sockel
  canvas.drawRRect(RRect.fromRectAndRadius(socketRect, Radius.circular(8)), paint);

  // Glühbirne - Glühfaden - dickere Linie und hellere Farbe
  paint.color = filamentColor;
  paint.strokeWidth = 3;  // Dickere Linie für den Glühfaden
  final path = Path();
  path.moveTo(x, y); // Start in der Mitte der Glühbirne
  path.lineTo(x, y + radius + 10); // Linie nach unten
  canvas.drawPath(path, paint);
}



    // Blitzfunktion mit Outline und Füllung
    void drawLightningWithOutline(Canvas canvas, double x, double y, double scale, double rotationDegrees) {
      final lightningPath = createLightningPath(x, y, scale, rotationDegrees);

      final outlinePaint = Paint()
        ..color = Colors.orange[800]!  // Dunkelgelber Outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      final fillPaint = Paint()
        ..color = Colors.yellow[800]!  // Gelbe Füllung
        ..style = PaintingStyle.fill;

      canvas.drawPath(lightningPath, outlinePaint);
      canvas.drawPath(lightningPath, fillPaint);
    }

    // Gems
    final Paint borderPaint = Paint()
      ..color = Colors.blue[700]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    final Paint fillPaint = Paint()
      ..color = Colors.blueAccent
      ..style = PaintingStyle.fill;

    // Funktion zum Erzeugen eines Hexagon-Pfads
    Path createHexagonPath(double centerX, double centerY, double radius) {
      final Path path = Path();
      for (int i = 0; i < 6; i++) {
        final angle = (60.0 * i - 30) * pi / 180.0;
        final x = centerX + radius * cos(angle);
        final y = centerY + radius * sin(angle);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      return path;
    }

    // Gems zeichnen

    final hexagonPath7 = createHexagonPath(76.0, 38.0, 8.0);
    canvas.drawPath(hexagonPath7, borderPaint);
    canvas.drawPath(hexagonPath7, fillPaint);

    final hexagonPath4 = createHexagonPath(42.0, 35.0, 8.0);
    canvas.drawPath(hexagonPath4, borderPaint);
    canvas.drawPath(hexagonPath4, fillPaint);

    final hexagonPath1 = createHexagonPath(35.0, 40.0, 8.0);
    canvas.drawPath(hexagonPath1, borderPaint);
    canvas.drawPath(hexagonPath1, fillPaint);

    final hexagonPath2 = createHexagonPath(25.0, 45.0, 8.0);
    canvas.drawPath(hexagonPath2, borderPaint);
    canvas.drawPath(hexagonPath2, fillPaint);

    final hexagonPath6 = createHexagonPath(60.0, 40.0, 8.0);
    canvas.drawPath(hexagonPath6, borderPaint);
    canvas.drawPath(hexagonPath6, fillPaint);

    drawLightbulb(canvas, 77.0, 35.9, 6.3, const Color.fromARGB(255, 255, 213, 0), socketColor, filamentColor);

    // Blitz zeichnen
    drawLightningWithOutline(canvas, 55.0, 25.0, 1.0, -30); // Blitz 1

    final hexagonPath3 = createHexagonPath(50.0, 45.0, 8.0);
    canvas.drawPath(hexagonPath3, borderPaint);
    canvas.drawPath(hexagonPath3, fillPaint);

    final hexagonPath5 = createHexagonPath(65.0, 45.0, 8.0);
    canvas.drawPath(hexagonPath5, borderPaint);
    canvas.drawPath(hexagonPath5, fillPaint);

    drawLightningWithOutline(canvas, 37.0, 33.0, 0.8, 0);

    // Truhenkörper (Unterteil)
    paint.color = gold;
    final bodyRect = Rect.fromLTWH(10, 45, 80, 35);
    canvas.drawRRect(
        RRect.fromRectAndRadius(bodyRect, Radius.circular(10)), paint);

    // Seitenteile (goldene Verstärkungen)
    paint.color = darkGold;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(10, 40, 10, 40), Radius.circular(5)),
        paint);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(80, 40, 10, 40), Radius.circular(5)),
        paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
