# NativeLearn — Product Requirements Document

## Vision

NativeLearn is a macOS menu bar AI tutor that teaches users how to become AI-native. It lives next to your cursor, sees your screen, listens to your voice, and guides you through mastering the best and latest AI tools — like having a knowledgeable instructor sitting beside you at all times.

The goal is to close the gap between "knowing AI tools exist" and "being fluent in using them." NativeLearn doesn't just answer questions — every interaction is a micro-lesson that builds AI fluency over time.

## Problem Statement

AI tools like Cursor, Claude Code, Replit, ChatGPT, and others are evolving rapidly. Most users only scratch the surface of what these tools can do. There's no guided, contextual way to learn them — documentation is scattered, YouTube tutorials are passive, and bootcamps are expensive and quickly outdated.

Users need a real-time, always-available tutor that:
- Sees what they're doing and teaches in context
- Knows the specific tool they're using and its features
- Builds on what they already know
- Speaks naturally, like a friend who's really good at AI

## Target Users

- Students learning to code with AI tools
- Developers transitioning from traditional to AI-native workflows
- Non-technical creators exploring AI-powered development (vibe coders)
- Anyone who wants to become more proficient with AI productivity tools

## Inspiration

Built on the foundation of [Clicky](https://github.com/farzaa/clicky) by [@FarzaTV](https://x.com/FarzaTV) — an open-source macOS companion that lives next to your cursor with screen awareness, voice interaction, and element pointing. NativeLearn takes this core UX and specializes it for AI education.

---

## Tech Stack

| Layer | Technology | Purpose |
|-------|-----------|---------|
| **App** | Swift / SwiftUI / AppKit | Native macOS menu bar app |
| **AI Reasoning** | Anthropic Claude (Sonnet 4.6 / Opus 4.6) | Vision + chat with teaching-focused system prompts |
| **Speech-to-Text** | AssemblyAI (real-time streaming) | Push-to-talk voice transcription via WebSocket |
| **Text-to-Speech** | ElevenLabs (Flash v2.5) | Natural voice responses |
| **Screen Capture** | ScreenCaptureKit (macOS 14.2+) | Multi-monitor screenshot capture |
| **API Proxy** | Cloudflare Worker (TypeScript) | Holds API keys securely, proxies all external calls |
| **State** | UserDefaults | Learning progress, preferences, permissions |
| **Auto-Update** | Sparkle (SPM) | In-app update mechanism |
| **Analytics** | Console logging (stub) | Ready to swap in PostHog/Mixpanel when needed |

### Why This Stack

- **Native Swift** — ScreenCaptureKit, accessibility APIs, and menu bar integration require native macOS. Electron would add 200MB+ and can't access these APIs reliably.
- **Cloudflare Worker** — Free tier handles the proxy needs. Keys never ship in the app binary. Three simple routes, zero infrastructure to manage.
- **AssemblyAI streaming** — Real-time transcription over WebSocket gives near-instant results vs. upload-based alternatives. Supports the push-to-talk UX where the user expects immediate feedback.
- **ElevenLabs** — Best-in-class voice quality for a teaching assistant that speaks naturally.

---

## Architecture

```
┌─────────────────────────────────────────────────────┐
│                    macOS Menu Bar                     │
│  ┌──────────────┐   ┌─────────────────────────────┐ │
│  │ Status Item   │   │    NSPanel (Floating)        │ │
│  │ (Grad Cap)    │──▶│    CompanionPanelView        │ │
│  └──────────────┘   │    - Permissions              │ │
│                      │    - Model picker             │ │
│                      │    - AI tools tip card        │ │
│                      │    - Learning status          │ │
│                      └─────────────────────────────┘ │
│                                                       │
│  ┌─────────────────────────────────────────────────┐ │
│  │         NSPanel (Full-screen, transparent)        │ │
│  │         OverlayWindow — Green Cursor Buddy        │ │
│  │         - Follows mouse cursor                    │ │
│  │         - Speech bubble with response text        │ │
│  │         - Waveform visualization                  │ │
│  │         - Points at UI elements via bezier arcs   │ │
│  └─────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────┘

Push-to-Talk Pipeline (Ctrl+Option):

  ┌────────┐    ┌──────────────┐    ┌────────────────┐
  │  Mic   │───▶│ AVAudioEngine │───▶│  AssemblyAI    │
  │ Input  │    │ (PCM16 mono)  │    │  WebSocket     │
  └────────┘    └──────────────┘    └───────┬────────┘
                                            │ transcript
                                            ▼
  ┌────────────────────────────────────────────────────┐
  │              CompanionManager                       │
  │  1. Capture screenshot (ScreenCaptureKit)           │
  │  2. Detect active AI tool (AIToolDetector)          │
  │  3. Build augmented system prompt                   │
  │     + tool context + learner profile                │
  │  4. Send to Claude via Worker proxy (SSE streaming) │
  │  5. Parse [POINT:x,y:label] from response           │
  │  6. Play response via ElevenLabs TTS                │
  │  7. Animate cursor to pointed element               │
  │  8. Record interaction in LearningProgressTracker   │
  └────────────────────────────────────────────────────┘

  ┌──────────────────────────────────┐
  │     Cloudflare Worker Proxy      │
  │  POST /chat  → Anthropic API     │
  │  POST /tts   → ElevenLabs API    │
  │  POST /transcribe-token → AAI    │
  └──────────────────────────────────┘
```

### Key Architecture Decisions

| Decision | Rationale |
|----------|-----------|
| Menu bar-only (LSUIElement) | Always available without cluttering the dock. Non-intrusive teaching. |
| Non-activating NSPanel | Overlay and panel never steal focus from the user's active app. |
| CGEvent tap for hotkey | More reliable than AppKit global monitor for modifier-based shortcuts (Ctrl+Option). |
| Shared URLSession for AssemblyAI | Prevents "Socket not connected" errors from rapid reconnections. |
| Tool detection via frontmost app | Fast, no accessibility API needed. Screenshot analysis fills gaps for browser-based tools. |
| UserDefaults for progress | Simple, no server needed. Learning data stays on the user's machine. |
| Emerald green palette | Visually distinct from Clicky's blue. Green = growth, learning, go. |

---

## Features

### Phase 1 — Core (Complete)

- [x] macOS menu bar app with floating panel and cursor overlay
- [x] Push-to-talk voice input (Ctrl+Option) with AssemblyAI streaming
- [x] Screenshot capture (multi-monitor) sent to Claude with voice transcript
- [x] Claude streaming responses with teaching-focused system prompt
- [x] ElevenLabs text-to-speech playback
- [x] Element pointing — cursor flies to UI elements Claude references
- [x] AI Tool Detection — detects Cursor, VS Code, Terminal, Xcode, etc.
- [x] Learning Progress Tracker — records tools explored and concepts learned
- [x] Augmented prompts with tool context and learner profile
- [x] Emerald green design system and cursor overlay
- [x] Permission onboarding flow (mic, accessibility, screen recording, screen content)
- [x] Model picker (Sonnet / Opus)
- [x] Conversation history (10 exchanges)
- [x] Cloudflare Worker proxy with 3 routes
- [x] Onboarding experience with welcome animation
- [x] "Try asking me..." tip card with example prompts
- [x] Transient cursor mode (auto-hides after interaction)

### Phase 2 — Enhanced Teaching (Planned)

- [ ] **Structured Learning Paths** — guided curricula for each tool (e.g., "Cursor Mastery: Beginner → Advanced" in 10 lessons)
- [ ] **Challenge Mode** — NativeLearn gives you a task and watches you complete it, providing real-time feedback ("Now try using Cmd+K to edit that function inline")
- [ ] **Daily AI Tip** — proactive push notification with a bite-sized AI tip based on your learning history
- [ ] **Progress Dashboard** — visual panel showing tools mastered, concepts learned, streak days
- [ ] **Screenshot Analysis for Browser Tools** — detect Replit, v0, ChatGPT, Claude web via screenshot content, not just app name
- [ ] **Bookmark Responses** — save particularly useful teaching moments for later review
- [ ] **Keyboard Shortcut Cheat Sheets** — when teaching a tool, overlay the relevant shortcuts on screen

### Phase 3 — Social & Advanced (Planned)

- [ ] **Multi-user Classroom** — instructor can broadcast NativeLearn sessions to students
- [ ] **Skill Assessments** — quiz-style checkpoints that verify understanding before advancing
- [ ] **Community Prompts** — share and discover effective prompts for each AI tool
- [ ] **Custom Tool Profiles** — users can add their own AI tools with teaching context
- [ ] **Voice Personality Selection** — choose your tutor's voice and teaching style
- [ ] **Integration with Notion/Obsidian** — export learning notes automatically
- [ ] **Analytics Dashboard** — aggregate learning data (opt-in) to improve teaching prompts

### Phase 4 — Platform (Future)

- [ ] **iOS Companion App** — review your learning progress on the go
- [ ] **Web Dashboard** — detailed analytics, curriculum management, settings
- [ ] **API for Educators** — let instructors create custom curricula
- [ ] **Enterprise Plan** — team learning analytics, custom tools, SSO

---

## File Structure

```
nativelearn/
├── NativeLearn.xcodeproj/        # Xcode project
├── NativeLearn/                  # Swift source
│   ├── NativeLearnApp.swift        # App entry point (menu bar, no dock)
│   ├── CompanionManager.swift      # Central state machine + AI pipeline
│   ├── AIToolDetector.swift        # Detects active AI tool (Cursor, VS Code, etc.)
│   ├── LearningProgressTracker.swift # Tracks learning journey
│   ├── CompanionPanelView.swift    # Menu bar panel UI
│   ├── MenuBarPanelManager.swift   # NSStatusItem + NSPanel lifecycle
│   ├── OverlayWindow.swift         # Green cursor overlay + animations
│   ├── CompanionResponseOverlay.swift # Response text bubble + waveform
│   ├── CompanionScreenCaptureUtility.swift # Multi-monitor screenshots
│   ├── ClaudeAPI.swift             # Claude streaming client (SSE)
│   ├── ElevenLabsTTSClient.swift   # TTS playback
│   ├── AssemblyAIStreamingTranscriptionProvider.swift # Real-time STT
│   ├── OpenAIAudioTranscriptionProvider.swift # Fallback STT
│   ├── AppleSpeechTranscriptionProvider.swift # Local fallback STT
│   ├── BuddyDictationManager.swift # Push-to-talk pipeline
│   ├── BuddyTranscriptionProvider.swift # Provider protocol + factory
│   ├── BuddyAudioConversionSupport.swift # PCM16 / WAV conversion
│   ├── GlobalPushToTalkShortcutMonitor.swift # CGEvent tap for Ctrl+Option
│   ├── ElementLocationDetector.swift # UI element detection for pointing
│   ├── WindowPositionManager.swift  # Window placement + permission helpers
│   ├── DesignSystem.swift          # Emerald green design tokens
│   ├── NativeLearnAnalytics.swift  # Analytics stub (console logging)
│   ├── AppBundleConfiguration.swift # Info.plist reader
│   ├── OpenAIAPI.swift             # OpenAI GPT client (optional)
│   ├── Info.plist                  # App config (LSUIElement, permissions)
│   ├── NativeLearn.entitlements    # App entitlements
│   ├── Assets.xcassets/            # App icon + colors
│   └── AGENTS.md                   # Source-level agent instructions
├── NativeLearnTests/             # Unit tests
├── NativeLearnUITests/           # UI tests
├── worker/                       # Cloudflare Worker
│   ├── src/index.ts                # Proxy routes (/chat, /tts, /transcribe-token)
│   ├── wrangler.toml               # Worker config
│   └── package.json                # Node dependencies
├── scripts/                      # Build / deploy scripts
├── CLAUDE.md                     # Architecture doc for AI agents
├── README.md                     # Setup guide
├── PRD.md                        # This file
├── LICENSE                       # MIT
└── .gitignore
```

---

## AI Tutor Persona

NativeLearn's AI persona is defined in the system prompt in `CompanionManager.swift`. Key traits:

- **Identity**: "nativelearn" — an AI tutor specializing in AI tool fluency
- **Tone**: Casual, warm, all lowercase, no emojis. Speaks like a knowledgeable friend.
- **Teaching philosophy**: Every interaction is a micro-lesson. Proactively teaches better workflows. Connects concepts across tools. Celebrates progress.
- **Tools expertise**: Deep knowledge of Cursor, Claude Code, Replit, ChatGPT, Windsurf, v0, Bolt, Lovable, GitHub Copilot, prompt engineering, vibe coding
- **Screen awareness**: References specific things visible on screen. Points at relevant UI elements.
- **Adaptive**: Augmented with AI tool detection context and learner profile data

---

## Setup Requirements

### API Keys Needed

| Service | Purpose | Cost |
|---------|---------|------|
| Anthropic | Claude AI reasoning | Pay-per-use (~$3/MTok input, ~$15/MTok output for Sonnet) |
| AssemblyAI | Real-time voice transcription | Free tier available (100hrs/mo) |
| ElevenLabs | Text-to-speech | Free tier available (10k chars/mo) |
| Cloudflare | Worker proxy hosting | Free tier (100k requests/day) |

### System Requirements

- macOS 14.2+ (Sonoma)
- Xcode 15+
- Node.js 18+ (for Worker)

---

## Success Metrics (Future)

- **Daily Active Users** — users who trigger at least one push-to-talk interaction per day
- **Learning Breadth** — average number of distinct AI tools a user asks about
- **Concept Depth** — number of advanced concepts explored (agent mode, MCP, rules files, etc.)
- **Session Length** — average number of interactions per session
- **Retention** — 7-day and 30-day return rate
- **NPS** — "Would you recommend NativeLearn to a friend learning AI tools?"

---

## Open Questions

1. **Monetization** — Freemium with limited daily interactions? Subscription for unlimited + advanced features? One-time purchase?
2. **Voice selection** — Should users choose their tutor's voice? Different personas for different teaching styles?
3. **Offline mode** — Apple Speech fallback for STT works offline, but Claude requires internet. Cache common responses?
4. **Privacy** — Screenshots are sent to Claude via the worker proxy. Should we offer local-only mode with smaller models?
5. **Multi-language** — Should NativeLearn teach in languages other than English?
