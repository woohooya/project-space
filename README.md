# Canopy — Flexible Cross-Platform Project Management

**Canopy** is a modern, calm, and deeply customizable Flutter project management application built to run across **Android, iOS, Windows, macOS, Linux, and Web**.

## Design & Philosophy

- **Sophisticated Dark + Dark Green Default**: Opens in an **Obsidian Forest** dark theme with refined dark-green accents (`#2D7A56`) and crisp accessible contrast.
- **Full Color & Surface Customization**: Switch between curated accent presets or craft any custom color with the built-in HSL + Hex Color Mixer, and choose between *Obsidian Forest*, *Midnight Slate*, *Warm Charcoal*, or *Soft Linen (Light)*.
- **Approachable & Uncluttered**: Defaults to **Airy** spacing with progressive disclosure — toggle *Balanced* or *Compact* density and choose exactly which metadata fields appear on task cards.
- **Flexible Workflows per Project**: Start from *Kanban Flow*, *Agile Sprint*, *Simple & Calm*, or *Milestone Launch*, and freely rename, add, reorder, or remove stages, configure **WIP limits**, and enable/disable modules (*Timeline*, *Milestones*, *Risks & Decisions*, *Effort Estimates*) per project.
- **Multi-Project Clarity**:
  - **Portfolio Dashboard**: High-level health (*On Track*, *At Risk*, *Blocked*), progress bars, overdue alerts, pinned projects, and archiving.
  - **My Focus**: Cross-project view grouping *Overdue*, *Due Today*, *High Priority*, and *Up Next* tasks with quick project filters.
  - **Project Workspaces**: Switch seamlessly between **Board (Drag & Drop Kanban)**, **Grouped List**, **Timeline**, **Goals & Milestones**, and **Risks & Key Decisions**.
- **Local Persistence & Data Ownership**: Automatically saves locally across all platforms via `shared_preferences`, with one-click **JSON Export / Import** backups.

## Running on Any Platform

```bash
flutter pub get

# Web
flutter run -d chrome

# Linux / macOS / Windows
flutter run -d linux
flutter run -d macos
flutter run -d windows

# Android / iOS
flutter run -d android
flutter run -d ios
```

## Verification

```bash
flutter analyze
flutter test
```
