import 'package:flutter/material.dart';

class GemsFlyingAnimation extends StatefulWidget {
  @override
  _GemsFlyingAnimationState createState() => _GemsFlyingAnimationState();
}

class _GemsFlyingAnimationState extends State<GemsFlyingAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _gemAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    );

    _gemAnimation = Tween<Offset>(
      begin: Offset(0, 1), // Startposition
      end: Offset(0, -1), // Zielposition
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                _controller.reset();
                _controller.forward();
              },
              child: Text("Gems abholen!"),
            ),
          ),
          SlideTransition(
            position: _gemAnimation,
            child: Center(
              child: Icon(
                Icons.star, // Hier kann ein Bild der Gems sein.
                size: 50,
                color: Colors.yellow,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
