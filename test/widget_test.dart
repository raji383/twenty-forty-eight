import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:twenty_forty_eight/models/tile.dart';
import 'package:twenty_forty_eight/widgets/game_board.dart';
import 'package:twenty_forty_eight/widgets/home.dart';

int sumOf(List<List<Tile>> grid) =>
    grid.expand((row) => row).fold(0, (sum, tile) => sum + tile.val);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('starts with a 4x4 board of 3-4 tiles valued 2 or 4',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Home()));
    await tester.pump();

    final board = tester.widget<GameBoard>(find.byType(GameBoard));
    final filled = board.grid.expand((row) => row).where((t) => t.val != 0);

    expect(board.grid.length, 4);
    for (final row in board.grid) {
      expect(row.length, 4);
    }
    expect(filled.length, inInclusiveRange(3, 4));
    for (final tile in filled) {
      expect([2, 4], contains(tile.val));
    }

    expect(find.text('2').evaluate().isNotEmpty ||
            find.text('4').evaluate().isNotEmpty,
        isTrue);
  });

  testWidgets('swiping updates the board without crashing', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Home()));
    await tester.pump();

    final board = tester.widget<GameBoard>(find.byType(GameBoard));
    final before = sumOf(board.grid);

    await tester.fling(find.byType(GameBoard), const Offset(-100, 0), 1000);
    await tester.pumpAndSettle();

    final after = sumOf(board.grid);
    expect(after, greaterThanOrEqualTo(before));
    expect(board.grid.length, 4);
    expect(board.grid.every((row) => row.length == 4), isTrue);
  });

  testWidgets('restart resets the score and keeps a valid board',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Home()));
    await tester.pump();

    await tester.tap(find.text('Restart'));
    await tester.pump();

    expect(find.textContaining('Score: 0'), findsWidgets);

    final board = tester.widget<GameBoard>(find.byType(GameBoard));
    final filled = board.grid.expand((row) => row).where((t) => t.val != 0);
    expect(filled.length, inInclusiveRange(3, 4));
    for (final tile in filled) {
      expect([2, 4], contains(tile.val));
    }
  });
}
