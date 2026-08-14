# 🎮 2048 — Flutter

A Flutter implementation of the classic **2048 puzzle game**, developed as part of a game development exercise.

The goal is simple: **combine matching tiles until you reach 2048!**

> 🗓️ Project context: April 2014 — before the original 2048 game was officially released.

---

## 📱 About the Game

2048 is a sliding puzzle game played on a **4×4 grid**.

The player can move all tiles in four directions:

* ⬆️ Up
* ⬇️ Down
* ⬅️ Left
* ➡️ Right

When two tiles with the same value collide, they merge into a single tile with double the value.

For example:

```text
2 + 2 = 4
4 + 4 = 8
8 + 8 = 16
...
1024 + 1024 = 2048 🎉
```

The game ends when the board is full and there are no possible moves left.

---

## ✨ Features

### Core Gameplay

* [x] 4×4 game board
* [x] Random starting tiles
* [x] Tiles start with values of `2` or `4`
* [x] Swipe in all four directions
* [x] Tiles move as far as possible
* [x] Matching tiles merge automatically
* [x] Score increases when tiles merge
* [x] A new tile appears after every valid move
* [x] Game-over detection
* [x] Win detection — a "You Win!" overlay appears when a 2048 tile is created
* [x] Keep Playing option after winning
* [x] Restart functionality
* [x] Current score tracking
* [x] Best score tracking
* [x] Live score updates
* [x] Smooth tile animations
* [x] Responsive Flutter UI

---

## 🕹️ How to Play

1. Start the game with the initial tiles on the board.
2. Swipe **up, down, left, or right**.
3. Tiles move in the selected direction.
4. Two tiles with the same value merge when they collide.
5. Every successful move creates a new tile in an empty position.
6. Keep combining tiles and try to reach **2048**.
7. When you create a 2048 tile, a **"You Win!"** overlay appears — press **Keep Playing** to continue or **New Game** to restart.
8. If there are no legal moves remaining, the game is over.
9. Press **Restart** to start a new game.

---

## 🧮 Scoring

Whenever two tiles merge, the value of the resulting tile is added to the score.

Example:

```text
8 + 8 = 16

Score: +16
```

The application keeps track of:

* **Current Score** — score of the current game.
* **Best Score** — highest score achieved.

The best score is updated whenever the current score exceeds it.

---

## 🎨 User Interface

The interface includes:

* Game board
* Numbered tiles
* Current score
* Best score
* Restart button
* Game-over state
* "You Win!" overlay with **Keep Playing** / **New Game** options
* Tile animations

The tile colors can vary depending on their values to make the board easier to read.

---

## 🛠️ Technologies

* **Flutter**
* **Dart**
* Flutter animations
* Gesture detection
* Stateful game logic

---

## 📂 Project Structure

Project structure:

```text
lib/
├── main.dart
├── models/
│   ├── colors.dart
│   └── tile.dart
├── game/
│   └── game.dart
└── widgets/
    ├── home.dart
    ├── game_board.dart
    ├── gameover.dart
    └── gamewon.dart
```

---

## 🚀 Getting Started

### Prerequisites

Make sure you have installed:

* Flutter SDK
* Dart SDK
* Android Studio or VS Code
* An Android/iOS emulator or a physical device

### Installation

Clone the repository:

```bash
git clone https://learn.zone01oujda.ma/git/abenramd/twenty-forty-eight.git
```

Navigate to the project:

```bash
cd twenty-forty-eight
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

---

## 🧪 Testing

Run the Flutter tests with:

```bash
flutter test
```

The game logic should be tested for important cases such as:

* Moving tiles in each direction
* Merging identical tiles
* Preventing invalid merges
* Adding a new tile after a valid move
* Calculating the score
* Detecting game over
* Restarting the game

---

## 🎯 Game Rules

The board contains **16 cells** arranged in a 4×4 grid.

At the beginning of a game, **3–4 tiles** are randomly placed on the board.

Each new tile has a value of either:

```text
2
```

or

```text
4
```

A valid move must change the board. After every valid move, a new tile is randomly added to an empty cell.

You **win** when a tile with the value **2048** is created. A "You Win!" overlay is shown and you can either keep playing or start a new game.

The game is over when:

* The board is completely full, **and**
* No horizontally or vertically adjacent tiles have the same value.

---


## 📸 Screenshots

![Gameplay](screenshots/gameplay.png)

![Merge](screenshots/merge.png)

---

## 🧠 Development Notes

The game logic is separated from the UI as much as possible to keep the project maintainable and easy to test.

Important implementation considerations include:

* Treating a swipe as a single game move.
* Processing tiles in the correct order depending on the movement direction.
* Making sure a tile can merge only once during a move.
* Generating a new tile only after a valid move.
* Checking for available moves when the board is full.
* Keeping score updates synchronized with tile merges.
* Using animations to provide smooth visual feedback.

---

## 📄 License

This project was created for educational purposes.

Feel free to use the code as a reference for learning Flutter and game development.

## Authors

* @azraji
* @abenramd