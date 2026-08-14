# TODO

## Status: Core 2048 gameplay is complete and verified

- [x] App runs without crashing (`flutter analyze` clean, `flutter test` passes)
- [x] 4x4 grid with 3-4 random tiles (values 2 or 4)
- [x] Swipe in all 4 directions (gesture + arrow keys), tiles move max distance
- [x] Same-value tiles merge to double value
- [x] Score updated on merge
- [x] New random tile appears after each move
- [x] Move/merge animations (slide, bounce, pop-in)
- [x] Game over detected when no legal moves + restart
- [x] Current + best score tracked, persisted, and displayed
- [x] Best score saved at game over

## Next steps

### High priority
- [x] Add win detection: show a "You Win!" overlay when a 2048 tile is created, with a "Keep Playing" option (classic 2048 behavior)
- [ ] Split the AppBar score text into separate styled "Score" and "Best" panels (classic 2048 look) instead of a single string
- [ ] Expand automated tests: unit tests for the merge/move logic in all 4 directions, game-over detection, and best-score persistence (current `test/widget_test.dart` only covers 3 smoke scenarios)

### Medium priority
- [ ] Persist the current in-progress game (grid + score) so it can be resumed after closing the app; currently only the best score survives a restart
- [ ] Add an Undo button (keeps the previous grid/score state before each move)
- [ ] Support WASD keys in addition to arrow keys for desktop/web play (`game_board.dart:_directionFor`)
- [ ] Add keyboard support for the Game Over / Restart flow (e.g. Enter to restart)
- [ ] Rename the unusual `const new({super.key})` constructors in `main.dart` and `game.dart` to proper names (`MyApp`, `Game`) for readability

### Low priority / polish
- [ ] Add app icon and branding (currently default Flutter launcher icons)
- [ ] Update README with screenshots, controls, and features
- [ ] Add sound effects / haptics on merge (optional)
- [ ] Add an animation for the score panel when the score increases
- [ ] Add a "target reached" counter / tile celebration animation on 2048

### Known minor issues (optional cleanup)
- [ ] `GameBoard` keyboard handler returns `KeyEventResult.handled` for every key; return `ignored` for non-arrow keys
- [ ] In `merge()` the game-over check runs inside the move loop; consider centralizing all game-over detection in one place
- [ ] `updateBestScore()` is called on every merge; it could be deferred to game-over only
