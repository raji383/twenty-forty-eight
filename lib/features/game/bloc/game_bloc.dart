import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/game_service.dart';

import 'game_event.dart';
import 'game_state.dart';

class GameBloc extends Bloc<GameEvent, GameState> {
  GameBloc() : super(GameState.initial()) {
    on<StartGame>(_onStartGame);
    on<RestartGame>(_onRestartGame);
    on<SwipeLeft>(_onSwipeLeft);
    on<SwipeRight>(_onSwipeRight);
    on<SwipeUp>(_onSwipeUp);
    on<SwipeDown>(_onSwipeDown);
  }

  void _onStartGame(StartGame event, Emitter<GameState> emit) {
    emit(
      state.copyWith(
        board: GameService.createInitialBoard(),
        score: 0,
        gameOver: false,
      ),
    );
  }

  void _onRestartGame(RestartGame event, Emitter<GameState> emit) {
    emit(
      state.copyWith(
        board: GameService.createInitialBoard(),
        score: 0,
        gameOver: false,
      ),
    );
  }

  void _onSwipeLeft(SwipeLeft event, Emitter<GameState> emit) {
    final result = _moveLeft(state.board);

    _applyMove(result.board, result.gainedScore, emit);
  }

  void _onSwipeRight(SwipeRight event, Emitter<GameState> emit) {
    final reversed = _reverse(state.board);
    final result = _moveLeft(reversed);
    final restored = _reverse(result.board);

    _applyMove(restored, result.gainedScore, emit);
  }

  void _onSwipeUp(SwipeUp event, Emitter<GameState> emit) {
    final rotated = _rotateLeft(state.board);
    final result = _moveLeft(rotated);
    final restored = _rotateRight(result.board);

    _applyMove(restored, result.gainedScore, emit);
  }

  void _onSwipeDown(SwipeDown event, Emitter<GameState> emit) {
    final rotated = _rotateRight(state.board);
    final result = _moveLeft(rotated);
    final restored = _rotateLeft(result.board);

    _applyMove(restored, result.gainedScore, emit);
  }

  void _applyMove(
    List<List<int>> newBoard,
    int gainedScore,
    Emitter<GameState> emit,
  ) {
    if (_boardsEqual(state.board, newBoard)) return;

    final boardWithTile = GameService.cloneBoard(newBoard);
    GameService.addRandomTile(boardWithTile);

    final newScore = state.score + gainedScore;
    final newBest = newScore > state.bestScore ? newScore : state.bestScore;

    emit(
      state.copyWith(board: boardWithTile, score: newScore, bestScore: newBest),
    );
  }

  bool _boardsEqual(List<List<int>> a, List<List<int>> b) {
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        if (a[i][j] != b[i][j]) return false;
      }
    }
    return true;
  }

  ({List<List<int>> board, int gainedScore}) _moveLeft(List<List<int>> board) {
    List<List<int>> newBoard = [];
    int gainedScore = 0;

    for (var row in board) {
      List<int> filtered = row.where((e) => e != 0).toList();
      List<int> merged = [];

      int i = 0;
      while (i < filtered.length) {
        if (i + 1 < filtered.length && filtered[i] == filtered[i + 1]) {
          final value = filtered[i] * 2;
          merged.add(value);
          gainedScore += value;
          i += 2;
        } else {
          merged.add(filtered[i]);
          i++;
        }
      }

      while (merged.length < 4) {
        merged.add(0);
      }

      newBoard.add(merged);
    }

    return (board: newBoard, gainedScore: gainedScore);
  }

  void _addRandomTileAfterMove(Emitter<GameState> emit) {
    final newBoard = GameService.cloneBoard(state.board);

    GameService.addRandomTile(newBoard);

    emit(state.copyWith(board: newBoard));
  }

  List<List<int>> _reverse(List<List<int>> board) {
    return board.map((row) => row.reversed.toList()).toList();
  }

  List<List<int>> _rotateRight(List<List<int>> board) {
    List<List<int>> rotated = List.generate(4, (_) => List.filled(4, 0));

    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        rotated[j][3 - i] = board[i][j];
      }
    }

    return rotated;
  }

  List<List<int>> _rotateLeft(List<List<int>> board) {
    List<List<int>> rotated = List.generate(4, (_) => List.filled(4, 0));

    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        rotated[3 - j][i] = board[i][j];
      }
    }

    return rotated;
  }
}
