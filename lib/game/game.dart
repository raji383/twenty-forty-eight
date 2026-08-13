import 'package:flutter/material.dart';
import 'package:twenty_forty_eight/widgets/home.dart';

class Game extends StatefulWidget {
  const new({super.key});

  @override
  State<Game> createState() => _GameState();
}

class _GameState extends State<Game> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '2048',
      debugShowCheckedModeBanner: false,
      home: Home(),
    );
  }
}