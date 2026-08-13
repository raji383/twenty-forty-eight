import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/game_bloc.dart';
import '../bloc/game_state.dart';
import '../bloc/game_event.dart';
import '../widgets/tile_widget.dart';
import '../widgets/score_board.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  @override
  void initState() {
    super.initState();
    context.read<GameBloc>().add(StartGame());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<GameBloc, GameState>(
        builder: (context, state) {
          return GestureDetector(
            onVerticalDragEnd: (details) {
              if (details.primaryVelocity == null) return;

              if (details.primaryVelocity! < 0) {
                context.read<GameBloc>().add(SwipeUp());
              } else {
                context.read<GameBloc>().add(SwipeDown());
              }
            },
            onHorizontalDragEnd: (details) {
              if (details.primaryVelocity == null) return;

              if (details.primaryVelocity! < 0) {
                context.read<GameBloc>().add(SwipeLeft());
              } else {
                context.read<GameBloc>().add(SwipeRight());
              }
            },

            child: Column(
              children: [
                SizedBox(height: 20),
                // SCORE SECTION (once only)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: ScoreBoard(score: state.score, best: state.bestScore),
                ),

                // GRID SECTION
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: List.generate(4, (row) {
                            return Expanded(
                              child: Row(
                                children: List.generate(4, (col) {
                                  return Expanded(
                                    child: TileWidget(
                                      value: state.board[row][col],
                                    ),
                                  );
                                }),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
