import 'package:flutter/material.dart';

class AirmateMascot extends StatefulWidget {
  final double size;
  const AirmateMascot({super.key, this.size = 120});

  @override
  State<AirmateMascot> createState() => _AirmateMascotState();
}

class _AirmateMascotState extends State<AirmateMascot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _hoverAnimation;
  late Animation<double> _shadowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2), // Langsames, ruhiges Schweben
      vsync: this,
    )..repeat(reverse: true);

    // Der Roboter bewegt sich hoch und runter
    _hoverAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    // Der Schatten wird kleiner, wenn der Roboter hoch fliegt
    _shadowAnimation = Tween<double>(begin: 1.0, end: 0.8).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size * 1.2, // Platz für Bewegung
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              // 1. DER SCHATTEN (Sorgt für den 3D-Effekt am Boden)
              Positioned(
                bottom: 5,
                child: Transform.scale(
                  scale: _shadowAnimation.value,
                  child: Container(
                    width: widget.size * 0.6,
                    height: 15,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.2), // Halbtransparenter Schatten
                      borderRadius: BorderRadius.all(Radius.circular(widget.size)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 10,
                          spreadRadius: 2,
                        )
                      ],
                    ),
                  ),
                ),
              ),

              // 2. DER ROBOTER (Schwebt über dem Schatten)
              Positioned(
                top: 0,
                child: Transform.translate(
                  offset: Offset(0, -_hoverAnimation.value + 10), // Schwebe-Bewegung
                  child: Image.asset(
                    'assets/images/airmate-mascot.png',
                    width: widget.size,
                    height: widget.size,
                    fit: BoxFit.contain,
                    // Optional: Schlagschatten direkt hinter dem Bild für mehr Tiefe
                    // (Funktioniert am besten mit transparentem PNG)
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}