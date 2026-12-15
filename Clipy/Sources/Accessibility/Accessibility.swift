//
//  Accessibility.swift
//
//  Clipy
//  HP: https://clipy-app.com
//
//  Created by Shunsuke Furubayashi on 2026/06/25.
//
//  Copyright © 2015-2026 Clipy Project.
//

import Cocoa
import CoreGraphics
import Foundation

enum Accessibility {
    @MainActor
    private static var suppressesAuthenticationAlertForSession = false

    // Accessibility permission is required for simulating paste (Cmd+V) via CGEvent from macOS 10.14 Mojave.
    @discardableResult
    static func isAccessibilityEnabled(isPrompt: Bool) -> Bool {
        let checkOptionPromptKey = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        let opts = [checkOptionPromptKey: false] as CFDictionary
        // Use silent preflight checks only; probing AXUIElement attributes while untrusted
        // triggers macOS universalaccessAuthWarn even when isPrompt is false.
        if AXIsProcessTrustedWithOptions(opts) || CGPreflightPostEventAccess() {
            return true
        }
        if isPrompt {
            let promptOpts = [checkOptionPromptKey: true] as CFDictionary
            return AXIsProcessTrustedWithOptions(promptOpts)
        }
        return false
    }

    @MainActor
    static func resetAuthenticationAlertSuppression() {
        suppressesAuthenticationAlertForSession = false
    }

    @MainActor
    static func showAccessibilityAuthenticationAlert() {
        guard !isAccessibilityEnabled(isPrompt: false) else {
            suppressesAuthenticationAlertForSession = false
            return
        }
        guard !suppressesAuthenticationAlertForSession else { return }

        let alert = NSAlert()
        alert.messageText = String(localized: .pleaseAllowAccessibility)
        alert.informativeText = String(localized: .allowClipyInSystemSettingsPrivacySecurityAccessibility)
        alert.addButton(withTitle: String(localized: .openSystemSettings))
        alert.addButton(withTitle: String(localized: .cancel))
        alert.showsSuppressionButton = true
        alert.suppressionButton?.title = String(localized: .dontAskAgainThisSession)
        NSApp.activate(ignoringOtherApps: true)

        let response = alert.runModal()
        if alert.suppressionButton?.state == .on {
            suppressesAuthenticationAlertForSession = true
        }
        if response == NSApplication.ModalResponse.alertFirstButtonReturn {
            guard !openAccessibilitySettingWindow() else { return }
            isAccessibilityEnabled(isPrompt: true)
        }
    }

    @MainActor
    @discardableResult
    static func openAccessibilitySettingWindow() -> Bool {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") else { return false }
        return NSWorkspace.shared.open(url)
    }
}
