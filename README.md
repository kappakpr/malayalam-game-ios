# MalGamesApp

A native iOS SwiftUI vocabulary matching game for learning short Malayalam words using English prompts and visual emoji clues.

## Overview

`MalGamesApp` presents an English prompt and emoji clue and asks the player to match the corresponding Malayalam word tile. This version uses a hardcoded, self-contained vocabulary list (`MalayalamWord.shortWords`) so rounds start immediately without external file dependencies or fallback branches.

## Project Structure

- `MyApp.swift` — App entry point launching the root SwiftUI scene.
- `ContentView.swift` — Root `NavigationStack` passing `MalayalamWord.shortWords` into `MatchGameView`.
- `MatchGameView.swift` — Core iOS SwiftUI matching game loop, prompt card, and answer tile selection.
- `MalayalamWord.swift` — Core data model (`Identifiable`, `Hashable`, `Codable`) holding `id`, `english`, `malayalam`, `emote`, `transliteration`, `category`, `audioFileName`, character breakdown (`characters`), and `shortWords`.
- `VocabularyLoader.swift` — Optional helper utilities for retrieving default words or parsing CSV vocabulary rows when needed.

## Requirements

- macOS with Xcode installed
- iOS Simulator (tested on iPhone 17 / iOS simulator target)

## Running the App

1. Open `MalGamesApp.xcodeproj` (or workspace) in Xcode.
2. Select an iOS Simulator destination (such as **iPhone 17**).
3. Press `Command + B` to build and `Command + R` to run.

## Current Scope & Notes

- **Vocabulary source:** Managed directly in `MalayalamWord.shortWords` as the single main word list.
- **Audio:** Deferred while keeping the core matching game loop focused and stable.
