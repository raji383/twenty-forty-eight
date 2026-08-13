import 'package:flutter/material.dart';

class Tile {
  final int x;
  final int y;
  int val;

  late Animation<double> animationX;
  late Animation<double> animationY;
  late Animation<int> animationValue;
  late Animation<double> scale;

  Tile(this.x, this.y, this.val) {
    resetAnimations();
  }
  void resetAnimations() {
    animationX = AlwaysStoppedAnimation(this.x.toDouble());
    animationY = AlwaysStoppedAnimation(this.y.toDouble());
    animationValue = AlwaysStoppedAnimation(this.val);
    scale = AlwaysStoppedAnimation(1.0);
  }
}
