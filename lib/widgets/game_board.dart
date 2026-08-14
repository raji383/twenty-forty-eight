import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:twenty_forty_eight/models/colors.dart';
import 'package:twenty_forty_eight/models/tile.dart';

enum SwipeDirection { up, down, left, right }

const double _swipeThreshold = 250;

class GameBoard extends StatelessWidget {
  final List<List<Tile>> grid;
  final List<Tile> toAdd;
  final AnimationController controller;
  final Widget? overlay;
  final bool Function(SwipeDirection direction) canSwipe;
  final void Function(SwipeDirection direction) onSwipe;

  const GameBoard({
    super.key,
    required this.grid,
    required this.toAdd,
    required this.controller,
    required this.overlay,
    required this.canSwipe,
    required this.onSwipe,
  });

  Iterable<Tile> get _tiles => grid.expand((row) => row);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double gridSize = max(
          0.0,
          constraints.biggest.shortestSide - 16.0 * 2,
        );
        final double tileSize = (gridSize - 4.0 * 2) / 4;

        return Center(
          child: Container(
            width: gridSize,
            height: gridSize,
            padding: const EdgeInsets.all(4.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.0),
              color: darkBrown,
            ),
            child: Focus(
              autofocus: true,
              onKeyEvent: (node, event) {
                if (event is KeyDownEvent) {
                  final direction = _directionFor(event.logicalKey);
                  if (direction != null && canSwipe(direction)) {
                    onSwipe(direction);
                  }
                }
                return KeyEventResult.handled;
              },
              child: GestureDetector(
                onVerticalDragEnd: (details) {
                  if (details.velocity.pixelsPerSecond.dy < -_swipeThreshold &&
                      canSwipe(SwipeDirection.up)) {
                    onSwipe(SwipeDirection.up);
                  } else if (details.velocity.pixelsPerSecond.dy >
                          _swipeThreshold &&
                      canSwipe(SwipeDirection.down)) {
                    onSwipe(SwipeDirection.down);
                  }
                },
                onHorizontalDragEnd: (details) {
                  if (details.velocity.pixelsPerSecond.dx < -_swipeThreshold &&
                      canSwipe(SwipeDirection.left)) {
                    onSwipe(SwipeDirection.left);
                  } else if (details.velocity.pixelsPerSecond.dx >
                          _swipeThreshold &&
                      canSwipe(SwipeDirection.right)) {
                    onSwipe(SwipeDirection.right);
                  }
                },
                child: Stack(
                  children: [
                    ..._buildBackgroundSlots(tileSize),
                    ..._buildTiles(tileSize),
                    ?overlay,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  SwipeDirection? _directionFor(LogicalKeyboardKey key) {
    return switch (key) {
      LogicalKeyboardKey.arrowUp => SwipeDirection.up,
      LogicalKeyboardKey.arrowDown => SwipeDirection.down,
      LogicalKeyboardKey.arrowLeft => SwipeDirection.left,
      LogicalKeyboardKey.arrowRight => SwipeDirection.right,
      _ => null,
    };
  }

  List<Widget> _buildBackgroundSlots(double tileSize) {
    return _tiles
        .map(
          (tile) => Positioned(
            left: tile.x * tileSize,
            top: tile.y * tileSize,
            width: tileSize,
            height: tileSize,
            child: Center(
              child: Container(
                width: tileSize - 4.0 * 2,
                height: tileSize - 4.0 * 2,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0),
                  color: lightBrown,
                ),
              ),
            ),
          ),
        )
        .toList();
  }

  List<Widget> _buildTiles(double tileSize) {
    return [_tiles, toAdd]
        .expand((tiles) => tiles)
        .map(
          (tile) => AnimatedBuilder(
            animation: controller,
            builder: (context, child) =>
                _AnimatedTile(tile: tile, tileSize: tileSize),
          ),
        )
        .toList();
  }
}

class _AnimatedTile extends StatelessWidget {
  final Tile tile;
  final double tileSize;

  const _AnimatedTile({required this.tile, required this.tileSize});

  @override
  Widget build(BuildContext context) {
    if (tile.animationValue.value == 0) {
      return const SizedBox();
    }
    return Positioned(
      left: tile.animationX.value * tileSize,
      top: tile.animationY.value * tileSize,
      width: tileSize,
      height: tileSize,
      child: Center(
        child: Container(
          width: (tileSize - 4.0 * 2) * tile.scale.value,
          height: (tileSize - 4.0 * 2) * tile.scale.value,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.0),
            color: numTileColor[tile.animationValue.value],
          ),
          child: Center(
            child: Text(
              "${tile.animationValue.value}",
              style: TextStyle(
                color: tile.animationValue.value <= 4 ? greyText : Colors.white,
                fontSize: 35,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}