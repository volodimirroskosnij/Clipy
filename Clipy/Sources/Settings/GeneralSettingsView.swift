import AppKit
import Dependencies
import Settings
import Sharing
import SwiftUI
import UniformTypeIdentifiers

struct GeneralSettingsView: View {
    @Dependency(\.backupService)
    private var backupService

    @Shared(.isLaunchAtLogin)
    private var isLaunchAtLogin
    @Shared(.pastesAutomatically)
    private var pastesAutomatically
    @Shared(.alwaysPasteAsPlainText)
    private var alwaysPasteAsPlainText
    @Shared(.trimsWhitespaceOnPaste)
    private var trimsWhitespaceOnPaste
    @Shared(.stripsTrackingParametersFromURLs)
    private var stripsTrackingParametersFromURLs
    @Shared(.maximumHistoryCount)
    private var maximumHistoryCount
    @Shared(.reordersClipsAfterPasting)
    private var reordersClipsAfterPasting
    @Shared(.clearsHistoryOnQuit)
    private var clearsHistoryOnQuit
    @Shared(.clearsHistoryPeriodically)
    private var clearsHistoryPeriodically
    @Shared(.historyClearInterval)
    private var historyClearInterval
    @Shared(.statusItemDisplayMode)
    private var statusItemDisplayMode
    @State
    private var isAccessibilityEnabled = Accessibility.isAccessibilityEnabled(isPrompt: false)

    var body: some View {
        SettingsGrid {
            SettingsSection(title: .Settings.behavior, bottomDivider: true) {
                Toggle(
                    .Settings.launchOnLogin,
                    isOn: Binding($isLaunchAtLogin)
                )
                Toggle(
                    .Settings.pasteAutomaticallyAfterSelection,
                    isOn: Binding($pastesAutomatically)
                )
                if pastesAutomatically && !isAccessibilityEnabled {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(.Settings.accessibilityPermissionRequiredDescription)
                            .settingDescription()
                        Button {
                            if !Accessibility.openAccessibilitySettingWindow() {
                                Accessibility.isAccessibilityEnabled(isPrompt: true)
                            }
                        } label: {
                            Text(.Settings.openAccessibilitySettings)
                        }
                        .controlSize(.small)
                    }
                    .padding(.leading, 20)
                }
                Toggle(
                    .Settings.alwaysPasteAsPlainText,
                    isOn: Binding($alwaysPasteAsPlainText)
                )
                Toggle(
                    .Settings.trimWhitespaceOnPlainTextPaste,
                    isOn: Binding($trimsWhitespaceOnPaste)
                )
                Toggle(
                    .Settings.stripURLTrackingParametersOnPaste,
                    isOn: Binding($stripsTrackingParametersFromURLs)
                )
            }

            SettingsSection(title: .Settings.historyLimit) {
                SettingsNumberField(
                    value: Binding($maximumHistoryCount),
                    in: 1...1000
                )
            }

            SettingsSection(title: .Settings.sortHistoryBy, bottomDivider: true) {
                Picker(
                    .Settings.sortHistoryBy,
                    selection: Binding($reordersClipsAfterPasting)
                ) {
                    Text(.Settings.dateCreated)
                        .tag(false)
                    Text(.Settings.lastUsed)
                        .tag(true)
                }
                .labelsHidden()
                .fixedSize(horizontal: true, vertical: false)
            }

            SettingsSection(title: .Settings.automaticHistoryDeletion, bottomDivider: true) {
                Toggle(
                    .Settings.clearHistoryWhenClipyQuits,
                    isOn: Binding($clearsHistoryOnQuit)
                )
                Toggle(
                    .Settings.clearHistoryPeriodically,
                    isOn: Binding($clearsHistoryPeriodically)
                )
                Picker(
                    .Settings.clearHistoryPeriodically,
                    selection: Binding($historyClearInterval)
                ) {
                    ForEach(HistoryClearInterval.allCases, id: \.self) { interval in
                        Text(interval.title).tag(interval)
                    }
                }
                .labelsHidden()
                .fixedSize(horizontal: true, vertical: false)
                .padding(.leading, 20)
                .disabled(!clearsHistoryPeriodically)
                Text(.Settings.historyClearIntervalDescription)
                    .settingDescription()
            }

            SettingsSection(title: .Settings.menuBarIcon, bottomDivider: true) {
                Picker(
                    .Settings.menuBarIcon,
                    selection: Binding($statusItemDisplayMode)
                ) {
                    Image(.statusbarMenuBlack)
                        .accessibilityLabel(Text(.Settings.standard))
                        .tag(1)
                    Image(.statusbarMenuWhite)
                        .accessibilityLabel(Text(.Settings.reversed))
                        .tag(2)
                    Text(.Settings.hidden)
                        .tag(0)
                }
                .labelsHidden()
                .fixedSize(horizontal: true, vertical: false)
            }

            SettingsSection(title: .Settings.backup) {
                HStack(spacing: 10) {
                    Button {
                        exportBackup()
                    } label: {
                        Text(.Settings.exportBackup)
                    }
                    Button {
                        importBackup()
                    } label: {
                        Text(.Settings.importBackup)
                    }
                }
                Text(.Settings.backupDescription)
                    .settingDescription()
            }
        }
        .onAppear {
            refreshAccessibilityStatus()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            refreshAccessibilityStatus()
        }
        .onChange(of: pastesAutomatically) { _, _ in
            refreshAccessibilityStatus()
        }
    }

    @MainActor
    private func refreshAccessibilityStatus() {
        isAccessibilityEnabled = Accessibility.isAccessibilityEnabled(isPrompt: false)
    }

    @MainActor
    private func exportBackup() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true
        panel.nameFieldStringValue = defaultBackupFileName()
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let data = try backupService.exportBackupData()
            try data.write(to: url, options: .atomic)
        } catch {
            NSApp.presentError(error)
        }
    }

    @MainActor
    private func importBackup() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        guard panel.runModal() == .OK, let url = panel.url else { return }

        do {
            let data = try Data(contentsOf: url)
            _ = try backupService.decodeBackup(from: data)

            let modeAlert = NSAlert()
            modeAlert.messageText = String(localized: .Settings.importBackupQuestion)
            modeAlert.informativeText = String(localized: .Settings.importBackupQuestionDescription)
            modeAlert.addButton(withTitle: String(localized: .Settings.replaceSnippets))
            modeAlert.addButton(withTitle: String(localized: .Settings.mergeSnippets))
            modeAlert.addButton(withTitle: String(localized: .cancel))

            let response = modeAlert.runModal()
            let snippetMode: BackupSnippetRestoreMode
            switch response {
            case .alertFirstButtonReturn:
                snippetMode = .replaceAll
            case .alertSecondButtonReturn:
                snippetMode = .mergeAppend
            default:
                return
            }

            try backupService.restoreBackup(from: data, snippetMode: snippetMode)

            let successAlert = NSAlert()
            successAlert.messageText = String(localized: .Settings.backupRestored)
            successAlert.informativeText = String(localized: .Settings.backupRestoredDescription)
            successAlert.runModal()
        } catch {
            NSApp.presentError(error)
        }
    }

    private func defaultBackupFileName() -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        let dateString = formatter.string(from: .now)
        return "Clipy-Backup-\(dateString).json"
    }
}
