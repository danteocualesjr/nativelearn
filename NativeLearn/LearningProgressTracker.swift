//
//  LearningProgressTracker.swift
//  NativeLearn
//
//  Tracks which AI tools and concepts the user has asked about,
//  building a profile of their learning journey. This data is
//  persisted to UserDefaults and can be used to suggest next
//  topics or show progress in the panel UI.
//

import Foundation

@MainActor
final class LearningProgressTracker: ObservableObject {

    @Published private(set) var toolInteractionCounts: [String: Int] = [:]
    @Published private(set) var conceptsExplored: [String] = []
    @Published private(set) var totalInteractions: Int = 0

    private static let toolCountsKey = "nativelearn_tool_counts"
    private static let conceptsKey = "nativelearn_concepts"
    private static let totalInteractionsKey = "nativelearn_total_interactions"

    static let shared = LearningProgressTracker()

    private init() {
        loadFromDefaults()
    }

    func recordInteraction(transcript: String, response: String) {
        totalInteractions += 1

        let combinedText = (transcript + " " + response).lowercased()

        let toolKeywords: [(tool: String, keywords: [String])] = [
            ("Cursor", ["cursor", "agent mode", "composer", "cmd+k", "cursorrules", ".cursor"]),
            ("Claude Code", ["claude code", "claude cli", "slash command", "/memory", "claude.md"]),
            ("Replit", ["replit", "repl.it"]),
            ("ChatGPT", ["chatgpt", "gpt-4", "gpt-5", "openai chat"]),
            ("Claude", ["claude", "anthropic", "artifacts"]),
            ("Windsurf", ["windsurf", "codeium", "cascade"]),
            ("v0", ["v0", "vercel ai", "v zero"]),
            ("Bolt", ["bolt.new", "bolt new"]),
            ("Lovable", ["lovable"]),
            ("GitHub Copilot", ["copilot", "github copilot"]),
            ("Prompt Engineering", ["prompt", "prompting", "system prompt", "few-shot"]),
            ("Vibe Coding", ["vibe coding", "vibe code", "natural language coding"]),
        ]

        for (tool, keywords) in toolKeywords {
            if keywords.contains(where: { combinedText.contains($0) }) {
                toolInteractionCounts[tool, default: 0] += 1
            }
        }

        let conceptKeywords: [(concept: String, keywords: [String])] = [
            ("Agent Mode", ["agent mode"]),
            ("Tab Autocomplete", ["tab autocomplete", "tab completion", "ghost text"]),
            ("Prompt Engineering", ["prompt engineering", "how to prompt", "better prompts"]),
            ("Context Management", ["context window", "context length", "token limit"]),
            ("MCP Tools", ["mcp", "model context protocol"]),
            ("Rules Files", [".cursorrules", "rules for ai", "cursor rules", "claude.md", "agents.md"]),
            ("Multi-file Editing", ["multi-file", "multiple files", "across files"]),
            ("AI Workflows", ["ai workflow", "ai-native", "ai native"]),
            ("Code Review with AI", ["code review", "review code", "ai review"]),
            ("Debugging with AI", ["debug", "fix bug", "error"]),
        ]

        for (concept, keywords) in conceptKeywords {
            if keywords.contains(where: { combinedText.contains($0) }) {
                if !conceptsExplored.contains(concept) {
                    conceptsExplored.append(concept)
                }
            }
        }

        saveToDefaults()
    }

    var topTools: [(name: String, count: Int)] {
        toolInteractionCounts
            .sorted { $0.value > $1.value }
            .prefix(5)
            .map { (name: $0.key, count: $0.value) }
    }

    var progressSummary: String {
        if totalInteractions == 0 {
            return "Start learning by asking about any AI tool!"
        }
        let toolCount = toolInteractionCounts.count
        let conceptCount = conceptsExplored.count
        return "\(totalInteractions) questions asked, \(toolCount) tools explored, \(conceptCount) concepts learned"
    }

    func progressContextForPrompt() -> String {
        guard totalInteractions > 0 else { return "" }

        var context = "\n\nlearner profile: this user has had \(totalInteractions) interactions. "

        if !topTools.isEmpty {
            let toolNames = topTools.map { $0.name }.joined(separator: ", ")
            context += "they've been most interested in: \(toolNames). "
        }

        if !conceptsExplored.isEmpty {
            let recentConcepts = conceptsExplored.suffix(5).joined(separator: ", ")
            context += "concepts they've explored: \(recentConcepts). "
        }

        context += "build on what they already know and gradually introduce more advanced techniques."
        return context
    }

    private func loadFromDefaults() {
        toolInteractionCounts = UserDefaults.standard.dictionary(forKey: Self.toolCountsKey) as? [String: Int] ?? [:]
        conceptsExplored = UserDefaults.standard.stringArray(forKey: Self.conceptsKey) ?? []
        totalInteractions = UserDefaults.standard.integer(forKey: Self.totalInteractionsKey)
    }

    private func saveToDefaults() {
        UserDefaults.standard.set(toolInteractionCounts, forKey: Self.toolCountsKey)
        UserDefaults.standard.set(conceptsExplored, forKey: Self.conceptsKey)
        UserDefaults.standard.set(totalInteractions, forKey: Self.totalInteractionsKey)
    }
}
