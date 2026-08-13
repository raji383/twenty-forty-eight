import 'package:flutter/material.dart';
import 'package:twenty_forty_eight/game/game.dart';

void main(){
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const Game();
  }
}