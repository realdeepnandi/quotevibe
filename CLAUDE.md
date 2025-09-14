# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Development Commands

**Build and Run:**
```bash
flutter pub get          # Install dependencies
flutter run              # Run the app in debug mode
flutter run --release    # Run in release mode
```

**Build for Production:**
```bash
flutter build apk --release    # Build Android APK
flutter build ios --release    # Build iOS app
```

**Development Tools:**
```bash
flutter doctor            # Check Flutter installation and dependencies
flutter clean             # Clean build artifacts
flutter pub deps          # Show dependency tree
flutter analyze           # Static analysis
```

## Architecture Overview

This is a Flutter mobile application built with a clean, modular architecture:

### Core Structure
- **lib/core/**: Core utilities and services
  - `app_export.dart`: Central export file for common imports (connectivity, routes, widgets, theme)
- **lib/presentation/**: UI screens organized by feature
  - Currently contains splash screen with animated components
- **lib/routes/**: Application routing configuration
  - `AppRoutes` class manages all app navigation
- **lib/theme/**: Comprehensive theming system
  - Implements "Contemporary Minimalist Sophistication" design
  - Full light/dark theme support with Google Fonts (Inter)
- **lib/widgets/**: Reusable UI components
  - Custom image, icon, and error widgets

### Key Dependencies
- **sizer**: Responsive design system (critical - do not remove)
- **google_fonts**: Typography using Inter font family
- **flutter_svg**: SVG icon support
- **shared_preferences**: Local data storage
- **connectivity_plus**: Network connectivity detection

### Critical Configuration
The app has several critical configurations that must not be modified:

1. **Portrait-only orientation** (main.dart:32)
2. **Text scaling disabled** (main.dart:48-55) - prevents system font scaling
3. **Custom error handling** (main.dart:14-28) - shows custom error widget
4. **Material Design dependency** (pubspec.yaml:34) - required for icons

### Theme System
- Uses comprehensive color scheme with light/dark variants
- All colors follow "Adaptive Neutral Elegance" design system
- Typography exclusively uses Google Fonts Inter
- Consistent 8dp spacing and 12px border radius throughout

### Asset Management
- Only use existing asset directories: `assets/` and `assets/images/`
- Do not create new asset directories (no assets/svg/, assets/icons/, etc.)
- No local fonts - Google Fonts only

### Responsive Design
Uses Sizer package for responsive layouts:
```dart
Container(
  width: 50.w,    // 50% of screen width
  height: 20.h,   // 20% of screen height
)
```

## Code Conventions
- Import organization: Use `lib/core/app_export.dart` for common imports
- Theming: Access theme via `Theme.of(context)`
- Navigation: Add routes to `AppRoutes.routes` map
- Widgets: Create reusable components in `lib/widgets/`