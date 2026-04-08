# NativeLearn Source — Agent Instructions

This directory contains the Swift source for the NativeLearn macOS app.

## Key Patterns

- All files use `@MainActor` for state management
- The design system is in `DesignSystem.swift` — use `DS.Colors`, `DS.CornerRadius`, etc.
- The AI tool detection in `AIToolDetector.swift` enriches prompts with tool-specific context
- The learning tracker in `LearningProgressTracker.swift` persists to UserDefaults
- Notification name for panel dismissal: `.nativeLearnDismissPanel`
- The green cursor overlay uses `DS.Colors.overlayCursorGreen`

## Do NOT

- Rename files without updating the Xcode project references
- Run `xcodebuild` from the terminal (invalidates TCC permissions)
- Remove the emerald green design tokens (they're the brand identity)
