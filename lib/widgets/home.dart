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

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        toAdd.forEach((el) {
          grid[el.y][el.x].val = el.val;
        });
        flattenedGrid.forEach((el) {
          el.resetAnimations();
        });
        toAdd.clear();
      }
    });
    grid[1][2].val = 2;
    grid[3][2].val = 16;
    grid[2][2].val = 4;
    grid[0][2].val = 2;

    flattenedGrid.forEach((el) => el.resetAnimations());
  }

  void addNewTile() {
    List<Tile> empty = flattenedGrid.where((e) => e.val == 0).toList();
    empty.shuffle();
    toAdd.add(Tile(empty.first.x, empty.first.y, 2)..appear(controller));
  }

  @override
  Widget build(BuildContext context) {
    double gridsize = MediaQuery.of(context).size.width - 16.0 * 2;
    double TileSize = (gridsize - 4.0 * 2) / 4;
    double scor=0;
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
      appBar: AppBar(title: Text("Scor: "),),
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
                if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
                  doSwipe(swipeUp);
                } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
                  doSwipe(swipeDown);
                } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                  doSwipe(swipeLeft);
                } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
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

  bool canswap(List<Tile> tile) {
    for (int i = 0; i < tile.length; i++) {
      if (tile[i].val == 0) {
        if (tile.skip(i + 1).any((el) => el.val != 0)) {
          return true;
        }
      } else {
        Tile nexNode = tile.skip(i + 1).firstWhere((e) => e.val != 0);
        if (nexNode.val == tile[i].val) {
          return true;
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
  }
}
