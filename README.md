# Karte

A mobile app for keeping score in card games played with Italian (Trieste) cards.

## Games

### Briskula
- 1v1 or 2v2
- Award a point by tapping the winner's name
- First to 4 wins
- Tracks who dealt each round

### Treseta
- 2-5 players (individual or 2v2)
- Two modes: *high* (collect as many points as possible) and *low* (collect as few points as possible)
- Manual score entry with a sum check (must equal 11)
- "Accusation" (akuziranje) with automatic sign based on game mode
- "Kaput" - if a player collects all 11 points, they choose between "-11" for themselves or "+11" for all others
- Play to 31, 41, or 51 points

### Mexico
- 3 or 4 players
- "Bidding" phase (5, 6, 7, 8, 9, 10 or Mexico)
- Manual score entry with +/− toggle per player
- In 4-player mode one player deals and sits out, rotating each round
- Game lasts 4 cycles 

## Tech Stack

- Flutter/ Dart
- Runs on Android and iOS

## Getting Started
```bash
git clone https://github.com/Stipe122/Card-points-counter.git
cd Card-points-counter
flutter pub get
flutter run
```

## Build
```bash
# Android APK
flutter build apk --release
```
