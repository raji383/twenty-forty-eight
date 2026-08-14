import 'dart:math';

import 'package:flutter/material.dart';
import 'package:twenty_forty_eight/models/colors.dart';
import 'package:twenty_forty_eight/models/tile.dart';
import 'package:flutter/services.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with SingleTickerProviderStateMixin {
  late AnimationController controller;
  int score = 0;
  int bestScor = 0;
  bool gameOver = false;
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
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void addRandomTile() {
    final random = Random();
    final emptyTiles = flattenedGrid.where((tile) => tile.val == 0).toList();
    if (emptyTiles.isEmpty) return;

    final tile = emptyTiles[random.nextInt(emptyTiles.length)];

    tile.val = random.nextBool() ? 2 : 4;
  }

  @override
  void initState() {
    super.initState();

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
          flattenedGrid.forEach((el) => el.resetAnimations());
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

    flattenedGrid.forEach((el) => el.resetAnimations());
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

  @override
  Widget build(BuildContext context) {
    double gridsize = MediaQuery.of(context).size.width - 16.0 * 2;
    double TileSize = (gridsize - 4.0 * 2) / 4;
    List<Widget> stackItems = [];
    stackItems.addAll(
      flattenedGrid.map(
        (e) => Positioned(
          left: e.x * TileSize,
          top: e.y * TileSize,
          width: TileSize,
          height: TileSize,
          child: Center(
            child: Container(
              width: TileSize - 4.0 * 2,
              height: TileSize - 4.0 * 2,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.0),
                color: lightBrown,
              ),
            ),
          ),
        ),
      ),
    );

    stackItems.addAll(
      [flattenedGrid, toAdd]
          .expand((e) => e)
          .map(
            (e) => AnimatedBuilder(
              animation: controller,
              builder: (context, child) => e.animationValue.value == 0
                  ? SizedBox()
                  : Positioned(
                      left: e.animationX.value * TileSize,
                      top: e.animationY.value * TileSize,
                      width: TileSize,
                      height: TileSize,
                      child: Center(
                        child: Container(
                          width: (TileSize - 4.0 * 2) * e.scale.value,
                          height: (TileSize - 4.0 * 2) * e.scale.value,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.0),
                            color: numTileColor[e.animationValue.value],
                          ),
                          child: Center(
                            child: Text(
                              "${e.animationValue.value}",
                              style: TextStyle(
                                color: e.animationValue.value <= 4
                                    ? greyText
                                    : Colors.white,
                                fontSize: 35,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
    );
    return Scaffold(
      backgroundColor: tan,
      appBar: AppBar(
        title: Text("Score: $score    Best: $bestScor"),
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
      body: Center(
        child: Container(
          width: gridsize,
          height: gridsize,
          padding: EdgeInsets.all(4.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.0),
            color: darkBrown,
          ),
          child: Focus(
            autofocus: true,
            onKeyEvent: (node, event) {
              if (event is KeyDownEvent) {
                if (event.logicalKey == LogicalKeyboardKey.arrowUp &&
                    canswapUp()) {
                  doSwipe(swipeUp);
                } else if (event.logicalKey == LogicalKeyboardKey.arrowDown &&
                    canswapDown()) {
                  doSwipe(swipeDown);
                } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft &&
                    canswapLeft()) {
                  doSwipe(swipeLeft);
                } else if (event.logicalKey == LogicalKeyboardKey.arrowRight &&
                    canswapRight()) {
                  doSwipe(swipeRigt);
                }
              }

              return KeyEventResult.handled;
            },

            child: GestureDetector(
              onVerticalDragEnd: (details) {
                if (details.velocity.pixelsPerSecond.dy < -250 && canswapUp()) {
                  //up
                  doSwipe(swipeUp);
                } else if (details.velocity.pixelsPerSecond.dy > 250 &&
                    canswapDown()) {
                  //down
                  doSwipe(swipeDown);
                }
              },
              onHorizontalDragEnd: (details) {
                if (details.velocity.pixelsPerSecond.dx < -1000 &&
                    canswapLeft()) {
                  //left
                  doSwipe(swipeLeft);
                } else if (details.velocity.pixelsPerSecond.dx > 1000 &&
                    canswapRight()) {
                  //rigt
                  doSwipe(swipeRigt);
                }
              },
              child: Stack(children: stackItems),
            ),
          ),
        ),
      ),
    );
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

  void doSwipe(void Function() swipefn) {
    if (isAnimating || gameOver) return;

    setState(() {
      swipefn();
      addNewTile();
      controller.forward(from: 0);
    });
  }

  void swipeLeft() => grid.forEach(merge);
  void swipeRigt() => grid.map((e) => e.reversed.toList()).forEach(merge);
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

  void updateBestScore() {
    if (score > bestScor) {
      bestScor = score;
    }
  }

  bool canMove() {
    return canswapLeft() || canswapRight() || canswapUp() || canswapDown();
  }

  void restartGame() {
    setState(() {
      for (final tile in flattenedGrid) {
        tile.val = 0;
      }

      toAdd.clear();

      score = 0;
      gameOver = false;

      final random = Random();
      final numberOfTiles = 3 + random.nextInt(2);

      for (int i = 0; i < numberOfTiles; i++) {
        addRandomTile();
      }

      flattenedGrid.forEach((tile) => tile.resetAnimations());
    });
  }
}
