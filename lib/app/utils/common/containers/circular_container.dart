
import 'package:flutter/material.dart';

class CircularContainer extends StatelessWidget {
  final Widget child;
  final double height;
  final double width;
  final double opacity;
  final double borderOpacity;

  const CircularContainer({
    super.key,
    required this.child,
    this.height = 110,
    this.width = 110,
    this.opacity = .08,
    this.borderOpacity = .15,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(opacity),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withOpacity(borderOpacity),
        ),
      ),
      child: child,
    );
  }
}