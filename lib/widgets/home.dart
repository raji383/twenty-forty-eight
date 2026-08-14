import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:twenty_forty_eight/models/colors.dart';
import 'package:twenty_forty_eight/widgets/gameover.dart';
import 'package:twenty_forty_eight/widgets/gamewon.dart';
import 'package:twenty_forty_eight/models/tile.dart';
import 'package:twenty_forty_eight/widgets/game_board.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with SingleTickerProviderStateMixin {
  static const String _bestScoreKey = 'best_score';

  late AnimationController controller;
  int score = 0;
  int bestScore = 0;
  bool gameOver = false;
  bool hasWon = false;
  bool won = false;
  bool isAnimating = false;
  List<List<Tile>> grid = List.generate(
    4,
    (y) => List.generate(4, (x) => Tile(x, y, 0)),
  );
  List<Tile> toAdd = [];
  Iterable<Tile> get flattenedGrid => grid.expand((e) => e);
  Iterable<List<Tile>> get col =>
      List.generate(4, (x) => List.generate(4, (y) => grid[y][x]));

  @override
  void initState() {
    super.initState();

    _loadBestScore();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          for (final el in toAdd) {
            grid[el.y][el.x].val = el.val;
          }
          toAdd.clear();
          for (var el in flattenedGrid) {
            el.resetAnimations();
          }
          isAnimating = false;
          if (!canMove()) {
            gameOver = true;
            updateBestScore();
          }
        });
      }
    });
    final random = Random();
    final numberOfTiles = 3 + random.nextInt(2);
    for (int i = 0; i < numberOfTiles; i++) {
      addRandomTile();
    }

    for (var el in flattenedGrid) {
      el.resetAnimations();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: tan,
      appBar: AppBar(
        title: Text("Score: $score    Best: $bestScore"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ElevatedButton(
              onPressed: restartGame,
              child: const Text("Restart"),
            ),
          ),
        ],
      ),
      body: GameBoard(
        grid: grid,
        toAdd: toAdd,
        controller: controller,
        overlay: gameOver
            ? GameOver(
                score: score,
                bestScore: bestScore,
                onRestart: restartGame,
              )
            : won
                ? GameWon(
                    score: score,
                    bestScore: bestScore,
                    onContinue: () => setState(() => won = false),
                    onRestart: restartGame,
                  )
                : null,
        canSwipe: (direction) => switch (direction) {
          SwipeDirection.up => canswapUp(),
          SwipeDirection.down => canswapDown(),
          SwipeDirection.left => canswapLeft(),
          SwipeDirection.right => canswapRight(),
        },
        onSwipe: (direction) => switch (direction) {
          SwipeDirection.up => doSwipe(swipeUp),
          SwipeDirection.down => doSwipe(swipeDown),
          SwipeDirection.left => doSwipe(swipeLeft),
          SwipeDirection.right => doSwipe(swipeRight),
        },
      ),
    );
  }

  void addRandomTile() {
    final random = Random();
    final emptyTiles = flattenedGrid.where((tile) => tile.val == 0).toList();
    if (emptyTiles.isEmpty) return;

    final tile = emptyTiles[random.nextInt(emptyTiles.length)];

    tile.val = random.nextBool() ? 2 : 4;
  }

  void addNewTile() {
    final empty = flattenedGrid.where((e) => e.val == 0).toList();
    if (empty.isEmpty) return;
    final random = Random();
    empty.shuffle();
    final tile = empty.first;
    final value = random.nextBool() ? 2 : 4;
    toAdd.add(Tile(tile.x, tile.y, value)..appear(controller));
  }

  void doSwipe(void Function() swipefn) {
    if (isAnimating || gameOver) return;

    setState(() {
      swipefn();
      addNewTile();
      controller.forward(from: 0);
    });
  }

  void swipeLeft() => grid.forEach(merge);
  void swipeRight() => grid.map((e) => e.reversed.toList()).forEach(merge);
  void swipeUp() => col.forEach(merge);
  void swipeDown() => col.map((e) => e.reversed.toList()).forEach(merge);

  void merge(List<Tile> tiles) {
    for (int i = 0; i < tiles.length; i++) {
      final toCkeck = tiles.skip(i).where((t) => t.val != 0);

      if (toCkeck.isEmpty) {
        break;
      }

      final t = toCkeck.first;

      Tile? second;

      for (final tile in toCkeck.skip(1)) {
        second = tile;
        break;
      }

      if (tiles[i] != t || second != null) {
        int result = t.val;
        t.moveTo(controller, tiles[i].x, tiles[i].y);

        if (second != null && second.val == t.val) {
          result += second.val;
          score += result;
          updateBestScore();
          if (!hasWon && result >= 2048) {
            hasWon = true;
            won = true;
          }
          second.moveTo(controller, tiles[i].x, tiles[i].y);
          second.bounce(controller);
          second.changeNumber(controller, result);
          second.val = 0;
          t.changeNumber(controller, 0);
        }

        t.val = 0;
        tiles[i].val = result;
      }
    }

    if (!canMove()) {
      gameOver = true;
    }
  }

  bool canswap(List<Tile> tiles) {
    for (int i = 0; i < tiles.length; i++) {
      if (tiles[i].val == 0) {
        if (tiles.skip(i + 1).any((el) => el.val != 0)) {
          return true;
        }
      } else {
        final nextTiles = tiles.skip(i + 1).where((e) => e.val != 0);
        if (nextTiles.isNotEmpty) {
          final next = nextTiles.first;

          if (next.val == tiles[i].val) {
            return true;
          }
        }
      }
    }
    return false;
  }

  bool canswapLeft() => grid.any(canswap);
  bool canswapRight() => grid.map((e) => e.reversed.toList()).any(canswap);
  bool canswapUp() => col.any(canswap);
  bool canswapDown() => col.map((e) => e.reversed.toList()).any(canswap);

  bool canMove() {
    return canswapLeft() || canswapRight() || canswapUp() || canswapDown();
  }

  void updateBestScore() {
    if (score > bestScore) {
      bestScore = score;
      _saveBestScore(bestScore);
    }
  }

  Future<void> _loadBestScore() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getInt(_bestScoreKey);
    if (!mounted || saved == null) return;
    setState(() {
      bestScore = saved;
    });
  }

  Future<void> _saveBestScore(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_bestScoreKey, value);
  }

  void restartGame() {
    setState(() {
      for (final tile in flattenedGrid) {
        tile.val = 0;
      }

      toAdd.clear();

      score = 0;
      gameOver = false;
      hasWon = false;
      won = false;

      final random = Random();
      final numberOfTiles = 3 + random.nextInt(2);

      for (int i = 0; i < numberOfTiles; i++) {
        addRandomTile();
      }

      for (var tile in flattenedGrid) {
        tile.resetAnimations();
      }
    });
  }
}