import 'dart:math';

class GameService {
  static List<List<int>> createInitialBoard() {
    final board = List.generate(4, (_) => List.generate(4, (_) => 0));

    final random = Random();

    final tilesCount = random.nextBool() ? 3 : 4;

    for (int i = 0; i < tilesCount; i++) {
      _addRandomTile(board);
    }

    return board;
  }

  static void _addRandomTile(List<List<int>> board) {
    final random = Random();

    final emptyCells = <(int, int)>[];

    for (int row = 0; row < 4; row++) {
      for (int col = 0; col < 4; col++) {
        if (board[row][col] == 0) {
          emptyCells.add((row, col));
        }
      }
    }

    if (emptyCells.isEmpty) return;

    final cell = emptyCells[random.nextInt(emptyCells.length)];

    board[cell.$1][cell.$2] = random.nextDouble() < 0.9 ? 2 : 4;
  }

  static List<List<int>> cloneBoard(List<List<int>> board) {
    return board.map((row) => List<int>.from(row)).toList();
  }

  static void addRandomTile(List<List<int>> board) {
    final random = Random();

    final empty = <(int, int)>[];

    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        if (board[i][j] == 0) {
          empty.add((i, j));
        }
      }
    }

    if (empty.isEmpty) return;

    final cell = empty[random.nextInt(empty.length)];

    board[cell.$1][cell.$2] = random.nextDouble() < 0.9 ? 2 : 4;
  }
}
