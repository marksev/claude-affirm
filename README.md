# I AM Affirmations

A modern Flutter affirmations app with TikTok-style vertical swipe navigation.

## Features

- 10 affirmation categories with 17 affirmations each
- TikTok-style full-screen vertical swipe
- Animated gradient backgrounds
- Save favorites with persistent storage
- Dark mode support
- Haptic feedback
- Glassmorphism card design

## Setup

```bash
flutter pub get
flutter run
```

## Project Structure

```
lib/
├── main.dart
├── data/
│   └── affirmations_data.dart
├── models/
│   ├── category_model.dart
│   └── favorites_service.dart
├── screens/
│   ├── home_screen.dart
│   ├── affirmation_screen.dart
│   └── favorites_screen.dart
└── widgets/
    ├── animated_background.dart
    └── category_card.dart
```

## Dependencies

- `google_fonts`: Beautiful typography
- `shared_preferences`: Local favorites storage
- `flutter_animate`: Smooth animations
