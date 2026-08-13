import 'package:flutter/material.dart';
import 'package:twenty_forty_eight/models/colors.dart';
import 'package:twenty_forty_eight/models/tile.dart';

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
  Iterable<Tile> get flattenedGrid => grid.expand((e) => e);
  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    grid[1][2].val = 4;
    grid[3][2].val = 16;

    flattenedGrid.forEach((el) => el.resetAnimations());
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
      flattenedGrid.map(
        (e) => AnimatedBuilder(
          animation: controller,
          builder: (context, child) => e.animationValue.value == 0
              ? SizedBox()
              : Positioned(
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
                        color: numTileColor[e.animationValue.value],
                      ),
                      child: Center(
                        child: Text(
                          "${e.animationValue.value}",
                          style: TextStyle(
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
      body: Center(
        child: Container(
          width: gridsize,
          height: gridsize,
          padding: EdgeInsets.all(4.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.0),
            color: darkBrown,
          ),
          child: Stack(children: stackItems),
        ),
      ),
    );
  }
}
