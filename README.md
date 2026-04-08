# NativeLearn

An AI tutor that lives in your Mac's menu bar and teaches you how to become AI-native.

NativeLearn sees your screen, listens to your voice, and guides you through mastering AI tools like Cursor, Claude Code, Replit, ChatGPT, Windsurf, v0, and more. It's like having a knowledgeable friend sitting next to you while you learn.

Inspired by [Clicky](https://github.com/farzaa/clicky) by [@FarzaTV](https://x.com/FarzaTV).

## What Makes NativeLearn Different

- **AI Tool Awareness**: Automatically detects which AI tool you're using (Cursor, VS Code, Terminal, etc.) and tailors its teaching to that specific tool
- **Learning Progress**: Tracks which tools and concepts you've explored, building on what you already know
- **Curriculum-Focused Persona**: The AI tutor is specifically trained to teach AI fluency — prompt engineering, agent workflows, vibe coding, and tool-specific features
- **Green Accent**: Emerald green design language representing learning and growth

## Architecture

**Menu bar app** (no dock icon) with two `NSPanel` windows — one for the control panel dropdown, one for the full-screen transparent cursor overlay. Push-to-talk streams audio over a websocket to AssemblyAI, sends the transcript + screenshot to Claude with tool-aware context, and plays the response through ElevenLabs TTS. The cursor overlay can point at specific UI elements on screen. All APIs are proxied through a Cloudflare Worker.

### Tech Stack

- **Swift** (macOS native, SwiftUI + AppKit)
- **Claude** (Anthropic) — AI reasoning with teaching-focused system prompts
- **AssemblyAI** — real-time voice transcription via WebSocket
- **ElevenLabs** — text-to-speech responses
- **Cloudflare Worker** — API proxy (keys never ship in the app)
- **ScreenCaptureKit** — screen capture for visual context

## Prerequisites

- macOS 14.2+ (for ScreenCaptureKit)
- Xcode 15+
- Node.js 18+ (for the Cloudflare Worker)
- A Cloudflare account (free tier works)
- API keys for: Anthropic, AssemblyAI, ElevenLabs

## Setup

### 1. Set up the Cloudflare Worker

```bash
cd worker
npm install

# Add your API key secrets
npx wrangler secret put ANTHROPIC_API_KEY
npx wrangler secret put ASSEMBLYAI_API_KEY
npx wrangler secret put ELEVENLABS_API_KEY

# Set your ElevenLabs voice ID in wrangler.toml
# Then deploy:
npx wrangler deploy
```

Copy the worker URL (e.g., `https://nativelearn-proxy.your-subdomain.workers.dev`).

For local development:

```bash
cd worker
# Create worker/.dev.vars with your keys:
# ANTHROPIC_API_KEY=sk-ant-...
# ASSEMBLYAI_API_KEY=...
# ELEVENLABS_API_KEY=...
# ELEVENLABS_VOICE_ID=...
npx wrangler dev
```

### 2. Update the proxy URL in the app

Search for `your-worker-name.your-subdomain.workers.dev` in the Swift source and replace with your Worker URL:

```bash
grep -r "your-worker-name" NativeLearn/
```

You'll find it in `CompanionManager.swift`.

### 3. Open in Xcode and run

```bash
open NativeLearn.xcodeproj
```

1. Select the **NativeLearn** scheme
2. Set your signing team under Signing & Capabilities
3. Hit **Cmd + R** to build and run

The app will appear in your menu bar. Click the icon to open the panel, grant permissions, and start learning.

### Permissions Required

- **Microphone** — for push-to-talk voice capture
- **Accessibility** — for the global keyboard shortcut (Control + Option)
- **Screen Recording** — for taking screenshots when you use the hotkey
- **Screen Content** — for ScreenCaptureKit access

## Project Structure

```
NativeLearn/                    # Swift source
  NativeLearnApp.swift            # App entry point (menu bar)
  CompanionManager.swift          # Central state machine + AI pipeline
  AIToolDetector.swift            # Detects which AI tool is active
  LearningProgressTracker.swift   # Tracks learning journey
  CompanionPanelView.swift        # Menu bar panel UI
  OverlayWindow.swift             # Green cursor overlay
  ClaudeAPI.swift                 # Claude streaming client
  ElevenLabsTTSClient.swift       # Text-to-speech playback
  AssemblyAI*.swift               # Real-time transcription
  BuddyDictation*.swift           # Push-to-talk pipeline
  DesignSystem.swift              # Emerald green design tokens
  NativeLearnAnalytics.swift      # Analytics (console logging)
worker/                         # Cloudflare Worker proxy
  src/index.ts                    # Three routes: /chat, /tts, /transcribe-token
```

## Usage

1. **Hold Control + Option** to activate push-to-talk
2. **Ask about any AI tool** — "How do I use agent mode in Cursor?" / "What's the best way to prompt Claude Code?" / "Help me understand vibe coding"
3. **NativeLearn sees your screen** — it will reference what you're looking at and point at relevant UI elements
4. **It remembers context** — follow-up questions build on previous answers
5. **It detects your tools** — if you're in Cursor, it'll teach you Cursor-specific features

## License

MIT
