//
//  AIToolDetector.swift
//  NativeLearn
//
//  Detects which AI tool the user is currently working in based on
//  the active application name and window title. This context is
//  appended to the system prompt so the AI tutor can tailor its
//  teaching to the specific tool on screen.
//

import AppKit
import Foundation

enum AITool: String, CaseIterable {
    
    case cursor = "Cursor"
    case vscode = "VS Code"
    case claudeCode = "Claude Code"
    case replit = "Replit"
    case chatGPT = "ChatGPT"
    case claude = "Claude"
    case windsurf = "Windsurf"
    case v0 = "v0"
    case bolt = "Bolt"
    case lovable = "Lovable"
    case githubCopilot = "GitHub Copilot"
    case xcode = "Xcode"
    case terminal = "Terminal"
    case unknown = "Unknown"

    var teachingContext: String {
        switch self {
        case .cursor:
            return "the user is in cursor (AI code editor). you can teach them about agent mode, composer, tab autocomplete, cmd+k, .cursorrules, @ mentions, and multi-file editing."
        case .vscode:
            return "the user is in vs code. they might have copilot installed — teach them about AI extensions, copilot chat, and inline suggestions. or suggest they try cursor for a more AI-native experience."
        case .claudeCode:
            return "the user is using claude code in the terminal. teach them about slash commands like /memory, context management, permission modes, and how to write effective CLAUDE.md files."
        case .replit:
            return "the user is in replit. teach them about the AI agent, deployments, replit auth, databases, and how to iterate quickly with AI-assisted development."
        case .chatGPT:
            return "the user is using chatgpt. teach them about prompt engineering, custom instructions, canvas mode, code interpreter, and when chatgpt is the right tool vs alternatives."
        case .claude:
            return "the user is using claude (web). teach them about artifacts, projects, prompt engineering, and how to get the best results from claude's reasoning capabilities."
        case .windsurf:
            return "the user is in windsurf (codeium's IDE). teach them about cascade, AI flows, write mode vs chat mode, and how it compares to cursor."
        case .v0:
            return "the user is using v0 by vercel. teach them about UI generation from prompts, iteration patterns, and how to export and use the generated code effectively."
        case .bolt:
            return "the user is using bolt.new. teach them about full-stack app generation, effective prompt patterns, and how to iterate on generated apps."
        case .lovable:
            return "the user is using lovable. teach them about building apps from descriptions and how to refine the output."
        case .githubCopilot:
            return "the user likely has github copilot active. teach them about inline suggestions, copilot chat, slash commands, and when to accept vs modify suggestions."
        case .xcode:
            return "the user is in xcode. teach them about xcode's built-in AI features and suggest complementary AI tools for swift development."
        case .terminal:
            return "the user is in the terminal. this could be claude code, or general terminal usage. look at what's on screen to determine if they're using an AI CLI tool."
        case .unknown:
            return ""
        }
    }
}

@MainActor
final class AIToolDetector {

    static func detectCurrentAITool() -> AITool {
        guard let frontmostApp = NSWorkspace.shared.frontmostApplication else {
            return .unknown
        }

        let appName = frontmostApp.localizedName ?? ""
        let bundleID = frontmostApp.bundleIdentifier ?? ""

        if appName.lowercased().contains("cursor") || bundleID.contains("cursor") {
            return .cursor
        }
        if appName.lowercased().contains("windsurf") || bundleID.contains("codeium") {
            return .windsurf
        }
        if appName == "Code" || bundleID.contains("com.microsoft.VSCode") {
            return .vscode
        }
        if appName.lowercased().contains("xcode") || bundleID.contains("com.apple.dt.Xcode") {
            return .xcode
        }
        if appName.lowercased().contains("terminal") || appName.lowercased().contains("iterm") || appName.lowercased().contains("warp") || appName.lowercased().contains("kitty") || appName.lowercased().contains("alacritty") {
            return .terminal
        }

        // Browser-based tools detected via app name check (actual URL detection
        // would require accessibility APIs — this is a reasonable heuristic)
        let browserBundleIDs = ["com.apple.Safari", "com.google.Chrome", "org.mozilla.firefox", "com.brave.Browser", "company.thebrowser.Browser"]
        if browserBundleIDs.contains(where: { bundleID.contains($0) }) {
            // Will be refined by screenshot analysis in the system prompt
            return .unknown
        }

        return .unknown
    }

    static func contextForCurrentTool() -> String {
        let tool = detectCurrentAITool()
        guard tool != .unknown else { return "" }
        return "\n\ncurrent tool context: \(tool.teachingContext)"
    }
}
