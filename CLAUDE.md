# NativeLearn - Agent Instructions

## Overview

macOS menu bar AI tutor app that teaches users how to become AI-native. Lives entirely in the macOS status bar (no dock icon, no main window). Uses push-to-talk (ctrl+option) to capture voice input, transcribes it via AssemblyAI streaming, detects which AI tool the user is in, and sends the transcript + screenshot + tool context to Claude. Claude responds with teaching-focused guidance spoken aloud via ElevenLabs TTS. A green cursor overlay can fly to and point at UI elements on screen.

All API keys live on a Cloudflare Worker proxy — nothing sensitive ships in the app.

## Architecture

- **App Type**: Menu bar-only (`LSUIElement=true`), no dock icon or main window
- **Framework**: SwiftUI (macOS native) with AppKit bridging for menu bar panel and cursor overlay
- **Pattern**: MVVM with `@StateObject` / `@Published` state management
- **AI Chat**: Claude via Cloudflare Worker proxy with SSE streaming, augmented with AI tool detection and learner profile context
- **Speech-to-Text**: AssemblyAI real-time streaming via websocket, with OpenAI and Apple Speech as fallbacks
- **Text-to-Speech**: ElevenLabs via Cloudflare Worker proxy
- **Screen Capture**: ScreenCaptureKit (macOS 14.2+), multi-monitor support
- **Voice Input**: Push-to-talk via `AVAudioEngine` + pluggable transcription-provider layer
- **Element Pointing**: Claude embeds `[POINT:x,y:label:screenN]` tags in responses
- **AI Tool Detection**: Detects active application to tailor teaching context
- **Learning Progress**: Tracks tools explored and concepts learned across sessions
- **Concurrency**: `@MainActor` isolation, async/await throughout
- **Design**: Emerald green accent palette on dark surfaces

### API Proxy (Cloudflare Worker)

| Route | Upstream | Purpose |
|-------|----------|---------|
| `POST /chat` | `api.anthropic.com/v1/messages` | Claude vision + streaming chat |
| `POST /tts` | `api.elevenlabs.io/v1/text-to-speech/{voiceId}` | ElevenLabs TTS audio |
| `POST /transcribe-token` | `streaming.assemblyai.com/v3/token` | Short-lived AssemblyAI websocket token |

Worker secrets: `ANTHROPIC_API_KEY`, `ASSEMBLYAI_API_KEY`, `ELEVENLABS_API_KEY`
Worker vars: `ELEVENLABS_VOICE_ID`

## Key Files

| File | Purpose |
|------|---------|
| `NativeLearnApp.swift` | Menu bar app entry point |
| `CompanionManager.swift` | Central state machine, AI pipeline, system prompts |
| `AIToolDetector.swift` | Detects which AI tool the user is currently in |
| `LearningProgressTracker.swift` | Tracks learning journey across sessions |
| `CompanionPanelView.swift` | Menu bar dropdown panel UI |
| `OverlayWindow.swift` | Full-screen transparent overlay with green cursor |
| `MenuBarPanelManager.swift` | NSStatusItem + custom NSPanel lifecycle |
| `ClaudeAPI.swift` | Claude streaming client with SSE |
| `ElevenLabsTTSClient.swift` | Text-to-speech playback |
| `DesignSystem.swift` | Emerald green design system tokens |
| `NativeLearnAnalytics.swift` | Analytics (console logging) |
| `worker/src/index.ts` | Cloudflare Worker proxy |

## Build & Run

```bash
open NativeLearn.xcodeproj
# Select the NativeLearn scheme, set signing team, Cmd+R
```

**Do NOT run `xcodebuild` from the terminal** — it invalidates TCC permissions.

## Code Style

- Optimize for clarity over concision
- Use longer variable/method names when it improves clarity
- SwiftUI for all UI unless AppKit-only features are needed
- All UI state updates on `@MainActor`
- async/await for all async operations
- Comments explain "why" not "what"
