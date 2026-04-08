//
//  NativeLearnAnalytics.swift
//  NativeLearn
//
//  Lightweight analytics stub. Logs events to console for development.
//  Replace with a real analytics provider (PostHog, Mixpanel, etc.)
//  when ready for production.
//

import Foundation

enum NativeLearnAnalytics {

    static func trackAppOpened() {
        log("app_opened")
    }

    static func trackOnboardingStarted() {
        log("onboarding_started")
    }

    static func trackOnboardingReplayed() {
        log("onboarding_replayed")
    }

    static func trackOnboardingDemoTriggered() {
        log("onboarding_demo_triggered")
    }

    static func trackOnboardingVideoCompleted() {
        log("onboarding_video_completed")
    }

    static func trackPushToTalkStarted() {
        log("push_to_talk_started")
    }

    static func trackPushToTalkReleased() {
        log("push_to_talk_released")
    }

    static func trackUserMessageSent(transcript: String) {
        log("user_message_sent", properties: ["transcript_length": transcript.count])
    }

    static func trackAIResponseReceived(response: String) {
        log("ai_response_received", properties: ["response_length": response.count])
    }

    static func trackElementPointed(elementLabel: String?) {
        log("element_pointed", properties: ["label": elementLabel ?? "unknown"])
    }

    static func trackPermissionGranted(permission: String) {
        log("permission_granted", properties: ["permission": permission])
    }

    static func trackAllPermissionsGranted() {
        log("all_permissions_granted")
    }

    static func trackTTSError(error: String) {
        log("tts_error", properties: ["error": error])
    }

    static func trackResponseError(error: String) {
        log("response_error", properties: ["error": error])
    }

    private static func log(_ event: String, properties: [String: Any] = [:]) {
        if properties.isEmpty {
            print("📊 [\(event)]")
        } else {
            print("📊 [\(event)] \(properties)")
        }
    }
}
