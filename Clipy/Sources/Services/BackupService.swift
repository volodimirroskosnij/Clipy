//
//  BackupService.swift
//  Clipy
//
//  Copyright © 2015-2026 Clipy Project.
//

import Dependencies
import Foundation
import Magnet
import Sharing

enum BackupSnippetRestoreMode: Equatable {
    case replaceAll
    case mergeAppend
}

enum ClipyBackupError: LocalizedError {
    case unsupportedSchemaVersion(Int)

    var errorDescription: String? {
        switch self {
        case .unsupportedSchemaVersion(let version):
            String(localized: .unsupportedBackupSchemaVersion(version))
        }
    }
}

struct ClipyBackup: Codable, Equatable {
    static let currentSchemaVersion = 1

    let schemaVersion: Int
    let exportedAt: Date
    let appVersion: String
    let settings: BackupSettings
    let snippets: [BackupSnippetFolder]
}

struct BackupSettings: Codable, Equatable {
    let isLaunchAtLogin: Bool
    let pastesAutomatically: Bool
    let alwaysPasteAsPlainText: Bool
    let trimsWhitespaceOnPaste: Bool
    let stripsTrackingParametersFromURLs: Bool
    let maximumHistoryCount: Int
    let reordersClipsAfterPasting: Bool
    let clearsHistoryOnQuit: Bool
    let clearsHistoryPeriodically: Bool
    let historyClearInterval: HistoryClearInterval
    let statusItemDisplayMode: Int
    let inlineMenuItemLimit: Int
    let folderMenuItemLimit: Int
    let maximumMenuItemTitleLength: Int
    let allowsDuplicateHistory: Bool
    let overwritesDuplicateHistory: Bool
    let showsSearchBar: Bool
    let marksMenuItemsWithNumbers: Bool
    let startsMenuItemTitlesAtZero: Bool
    let addsNumericKeyEquivalents: Bool
    let showsSnippetsAboveHistory: Bool
    let highlightsFirstItemOnPopUp: Bool
    let showsClearHistoryMenuItem: Bool
    let showsClearHistoryAlert: Bool
    let showsToolTipsOnMenuItems: Bool
    let maximumToolTipLength: Int
    let showsImagesInMenu: Bool
    let thumbnailWidth: Int
    let thumbnailHeight: Int
    let showsColorPreviewInMenu: Bool
    let parsesColorCodesWithoutHash: Bool
    let parsesCSSNamedColors: Bool
    let pasteboardTypeSettings: PasteboardTypeSettings
    let ignoresConcealedPasteboardTypes: Bool
    let ignoresUniversalClipboard: Bool
    let excludedApplications: [ApplicationInformation]
    let mainKeyCombo: KeyCombo?
    let historyKeyCombo: KeyCombo?
    let snippetKeyCombo: KeyCombo?
    let editSnippetsKeyCombo: KeyCombo?
    let clearHistoryKeyCombo: KeyCombo?
    let settingsKeyCombo: KeyCombo
    let folderKeyCombos: [String: KeyCombo]
    let pastesPlainTextWithModifier: Bool
    let plainTextPasteModifier: Int
    let deletesHistoryWithModifier: Bool
    let historyDeletionModifier: Int
    let pastesAndDeletesHistoryWithModifier: Bool
    let pasteAndDeleteHistoryModifier: Int
    let pinsHistoryWithModifier: Bool
    let historyPinModifier: Int
    let observesScreenshots: Bool
}

struct BackupSnippetFolder: Codable, Equatable {
    let id: UUID
    let title: String
    let index: Int
    let isEnabled: Bool
    let snippets: [BackupSnippet]
}

struct BackupSnippet: Codable, Equatable {
    let id: UUID
    let title: String
    let content: String
    let index: Int
    let isEnabled: Bool
}

final class BackupService {
    @Dependency(\.snippetRepository)
    private var snippetRepository
    @Dependency(\.hotKeyService)
    private var hotKeyService

    func makeBackup(now: Date = .now) -> ClipyBackup {
        let settings = currentSettings()
        let snippets = snippetRepository.fetchFolderDetails().map { detail in
            BackupSnippetFolder(
                id: detail.folder.id.rawValue,
                title: detail.folder.title,
                index: detail.folder.index,
                isEnabled: detail.folder.isEnabled,
                snippets: detail.snippets.map { snippet in
                    BackupSnippet(
                        id: snippet.id.rawValue,
                        title: snippet.title,
                        content: snippet.content,
                        index: snippet.index,
                        isEnabled: snippet.isEnabled
                    )
                }
            )
        }
        return ClipyBackup(
            schemaVersion: ClipyBackup.currentSchemaVersion,
            exportedAt: now,
            appVersion: Bundle.main.appVersion ?? "1.4.1",
            settings: settings,
            snippets: snippets
        )
    }

    func exportBackupData(now: Date = .now) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(makeBackup(now: now))
    }

    func decodeBackup(from data: Data) throws -> ClipyBackup {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let backup = try decoder.decode(ClipyBackup.self, from: data)
        guard backup.schemaVersion == ClipyBackup.currentSchemaVersion else {
            throw ClipyBackupError.unsupportedSchemaVersion(backup.schemaVersion)
        }
        return backup
    }

    @MainActor
    func restoreBackup(from data: Data, snippetMode: BackupSnippetRestoreMode) throws {
        let backup = try decodeBackup(from: data)
        applySettings(backup.settings)

        let folderDetails = backup.snippets.enumerated().map { folderOffset, folder in
            let folderID = SnippetFolder.ID(rawValue: folder.id)
            return SnippetFolderDetail(
                folder: SnippetFolder(
                    id: folderID,
                    title: folder.title,
                    index: folderOffset,
                    isEnabled: folder.isEnabled
                ),
                snippets: folder.snippets.enumerated().map { snippetOffset, snippet in
                    Snippet(
                        id: Snippet.ID(rawValue: snippet.id),
                        folderID: folderID,
                        title: snippet.title,
                        content: snippet.content,
                        index: snippetOffset,
                        isEnabled: snippet.isEnabled
                    )
                }
            )
        }
        _ = snippetRepository.restoreFolders(
            folderDetails,
            replaceExisting: snippetMode == .replaceAll
        )
        hotKeyService.setupDefaultHotKeys()
    }
}

private extension BackupService {
    // swiftlint:disable:next function_body_length
    func currentSettings() -> BackupSettings {
        @Shared(.isLaunchAtLogin) var isLaunchAtLogin
        @Shared(.pastesAutomatically) var pastesAutomatically
        @Shared(.alwaysPasteAsPlainText) var alwaysPasteAsPlainText
        @Shared(.trimsWhitespaceOnPaste) var trimsWhitespaceOnPaste
        @Shared(.stripsTrackingParametersFromURLs) var stripsTrackingParametersFromURLs
        @Shared(.maximumHistoryCount) var maximumHistoryCount
        @Shared(.reordersClipsAfterPasting) var reordersClipsAfterPasting
        @Shared(.clearsHistoryOnQuit) var clearsHistoryOnQuit
        @Shared(.clearsHistoryPeriodically) var clearsHistoryPeriodically
        @Shared(.historyClearInterval) var historyClearInterval
        @Shared(.statusItemDisplayMode) var statusItemDisplayMode
        @Shared(.inlineMenuItemLimit) var inlineMenuItemLimit
        @Shared(.folderMenuItemLimit) var folderMenuItemLimit
        @Shared(.maximumMenuItemTitleLength) var maximumMenuItemTitleLength
        @Shared(.allowsDuplicateHistory) var allowsDuplicateHistory
        @Shared(.overwritesDuplicateHistory) var overwritesDuplicateHistory
        @Shared(.showsSearchBar) var showsSearchBar
        @Shared(.marksMenuItemsWithNumbers) var marksMenuItemsWithNumbers
        @Shared(.startsMenuItemTitlesAtZero) var startsMenuItemTitlesAtZero
        @Shared(.addsNumericKeyEquivalents) var addsNumericKeyEquivalents
        @Shared(.showsSnippetsAboveHistory) var showsSnippetsAboveHistory
        @Shared(.highlightsFirstItemOnPopUp) var highlightsFirstItemOnPopUp
        @Shared(.showsClearHistoryMenuItem) var showsClearHistoryMenuItem
        @Shared(.showsClearHistoryAlert) var showsClearHistoryAlert
        @Shared(.showsToolTipsOnMenuItems) var showsToolTipsOnMenuItems
        @Shared(.maximumToolTipLength) var maximumToolTipLength
        @Shared(.showsImagesInMenu) var showsImagesInMenu
        @Shared(.thumbnailWidth) var thumbnailWidth
        @Shared(.thumbnailHeight) var thumbnailHeight
        @Shared(.showsColorPreviewInMenu) var showsColorPreviewInMenu
        @Shared(.parsesColorCodesWithoutHash) var parsesColorCodesWithoutHash
        @Shared(.parsesCSSNamedColors) var parsesCSSNamedColors
        @Shared(.pasteboardTypeSettings) var pasteboardTypeSettings
        @Shared(.ignoresConcealedPasteboardTypes) var ignoresConcealedPasteboardTypes
        @Shared(.ignoresUniversalClipboard) var ignoresUniversalClipboard
        @Shared(.excludedApplications) var excludedApplications
        @Shared(.mainKeyCombo) var mainKeyCombo
        @Shared(.historyKeyCombo) var historyKeyCombo
        @Shared(.snippetKeyCombo) var snippetKeyCombo
        @Shared(.editSnippetsKeyCombo) var editSnippetsKeyCombo
        @Shared(.clearHistoryKeyCombo) var clearHistoryKeyCombo
        @Shared(.settingsKeyCombo) var settingsKeyCombo
        @Shared(.folderKeyCombos) var folderKeyCombos
        @Shared(.pastesPlainTextWithModifier) var pastesPlainTextWithModifier
        @Shared(.plainTextPasteModifier) var plainTextPasteModifier
        @Shared(.deletesHistoryWithModifier) var deletesHistoryWithModifier
        @Shared(.historyDeletionModifier) var historyDeletionModifier
        @Shared(.pastesAndDeletesHistoryWithModifier) var pastesAndDeletesHistoryWithModifier
        @Shared(.pasteAndDeleteHistoryModifier) var pasteAndDeleteHistoryModifier
        @Shared(.pinsHistoryWithModifier) var pinsHistoryWithModifier
        @Shared(.historyPinModifier) var historyPinModifier
        @Shared(.observesScreenshots) var observesScreenshots

        return BackupSettings(
            isLaunchAtLogin: isLaunchAtLogin,
            pastesAutomatically: pastesAutomatically,
            alwaysPasteAsPlainText: alwaysPasteAsPlainText,
            trimsWhitespaceOnPaste: trimsWhitespaceOnPaste,
            stripsTrackingParametersFromURLs: stripsTrackingParametersFromURLs,
            maximumHistoryCount: maximumHistoryCount,
            reordersClipsAfterPasting: reordersClipsAfterPasting,
            clearsHistoryOnQuit: clearsHistoryOnQuit,
            clearsHistoryPeriodically: clearsHistoryPeriodically,
            historyClearInterval: historyClearInterval,
            statusItemDisplayMode: statusItemDisplayMode,
            inlineMenuItemLimit: inlineMenuItemLimit,
            folderMenuItemLimit: folderMenuItemLimit,
            maximumMenuItemTitleLength: maximumMenuItemTitleLength,
            allowsDuplicateHistory: allowsDuplicateHistory,
            overwritesDuplicateHistory: overwritesDuplicateHistory,
            showsSearchBar: showsSearchBar,
            marksMenuItemsWithNumbers: marksMenuItemsWithNumbers,
            startsMenuItemTitlesAtZero: startsMenuItemTitlesAtZero,
            addsNumericKeyEquivalents: addsNumericKeyEquivalents,
            showsSnippetsAboveHistory: showsSnippetsAboveHistory,
            highlightsFirstItemOnPopUp: highlightsFirstItemOnPopUp,
            showsClearHistoryMenuItem: showsClearHistoryMenuItem,
            showsClearHistoryAlert: showsClearHistoryAlert,
            showsToolTipsOnMenuItems: showsToolTipsOnMenuItems,
            maximumToolTipLength: maximumToolTipLength,
            showsImagesInMenu: showsImagesInMenu,
            thumbnailWidth: thumbnailWidth,
            thumbnailHeight: thumbnailHeight,
            showsColorPreviewInMenu: showsColorPreviewInMenu,
            parsesColorCodesWithoutHash: parsesColorCodesWithoutHash,
            parsesCSSNamedColors: parsesCSSNamedColors,
            pasteboardTypeSettings: pasteboardTypeSettings,
            ignoresConcealedPasteboardTypes: ignoresConcealedPasteboardTypes,
            ignoresUniversalClipboard: ignoresUniversalClipboard,
            excludedApplications: excludedApplications,
            mainKeyCombo: mainKeyCombo,
            historyKeyCombo: historyKeyCombo,
            snippetKeyCombo: snippetKeyCombo,
            editSnippetsKeyCombo: editSnippetsKeyCombo,
            clearHistoryKeyCombo: clearHistoryKeyCombo,
            settingsKeyCombo: settingsKeyCombo,
            folderKeyCombos: folderKeyCombos,
            pastesPlainTextWithModifier: pastesPlainTextWithModifier,
            plainTextPasteModifier: plainTextPasteModifier,
            deletesHistoryWithModifier: deletesHistoryWithModifier,
            historyDeletionModifier: historyDeletionModifier,
            pastesAndDeletesHistoryWithModifier: pastesAndDeletesHistoryWithModifier,
            pasteAndDeleteHistoryModifier: pasteAndDeleteHistoryModifier,
            pinsHistoryWithModifier: pinsHistoryWithModifier,
            historyPinModifier: historyPinModifier,
            observesScreenshots: observesScreenshots
        )
    }

    func applySettings(_ settings: BackupSettings) {
        update(.isLaunchAtLogin, settings.isLaunchAtLogin)
        update(.pastesAutomatically, settings.pastesAutomatically)
        update(.alwaysPasteAsPlainText, settings.alwaysPasteAsPlainText)
        update(.trimsWhitespaceOnPaste, settings.trimsWhitespaceOnPaste)
        update(.stripsTrackingParametersFromURLs, settings.stripsTrackingParametersFromURLs)
        update(.maximumHistoryCount, settings.maximumHistoryCount)
        update(.reordersClipsAfterPasting, settings.reordersClipsAfterPasting)
        update(.clearsHistoryOnQuit, settings.clearsHistoryOnQuit)
        update(.clearsHistoryPeriodically, settings.clearsHistoryPeriodically)
        update(.historyClearInterval, settings.historyClearInterval)
        update(.statusItemDisplayMode, settings.statusItemDisplayMode)
        update(.inlineMenuItemLimit, settings.inlineMenuItemLimit)
        update(.folderMenuItemLimit, settings.folderMenuItemLimit)
        update(.maximumMenuItemTitleLength, settings.maximumMenuItemTitleLength)
        update(.allowsDuplicateHistory, settings.allowsDuplicateHistory)
        update(.overwritesDuplicateHistory, settings.overwritesDuplicateHistory)
        update(.showsSearchBar, settings.showsSearchBar)
        update(.marksMenuItemsWithNumbers, settings.marksMenuItemsWithNumbers)
        update(.startsMenuItemTitlesAtZero, settings.startsMenuItemTitlesAtZero)
        update(.addsNumericKeyEquivalents, settings.addsNumericKeyEquivalents)
        update(.showsSnippetsAboveHistory, settings.showsSnippetsAboveHistory)
        update(.highlightsFirstItemOnPopUp, settings.highlightsFirstItemOnPopUp)
        update(.showsClearHistoryMenuItem, settings.showsClearHistoryMenuItem)
        update(.showsClearHistoryAlert, settings.showsClearHistoryAlert)
        update(.showsToolTipsOnMenuItems, settings.showsToolTipsOnMenuItems)
        update(.maximumToolTipLength, settings.maximumToolTipLength)
        update(.showsImagesInMenu, settings.showsImagesInMenu)
        update(.thumbnailWidth, settings.thumbnailWidth)
        update(.thumbnailHeight, settings.thumbnailHeight)
        update(.showsColorPreviewInMenu, settings.showsColorPreviewInMenu)
        update(.parsesColorCodesWithoutHash, settings.parsesColorCodesWithoutHash)
        update(.parsesCSSNamedColors, settings.parsesCSSNamedColors)
        update(.pasteboardTypeSettings, settings.pasteboardTypeSettings)
        update(.ignoresConcealedPasteboardTypes, settings.ignoresConcealedPasteboardTypes)
        update(.ignoresUniversalClipboard, settings.ignoresUniversalClipboard)
        update(.excludedApplications, settings.excludedApplications)
        update(.mainKeyCombo, settings.mainKeyCombo)
        update(.historyKeyCombo, settings.historyKeyCombo)
        update(.snippetKeyCombo, settings.snippetKeyCombo)
        update(.editSnippetsKeyCombo, settings.editSnippetsKeyCombo)
        update(.clearHistoryKeyCombo, settings.clearHistoryKeyCombo)
        update(.settingsKeyCombo, settings.settingsKeyCombo)
        update(.folderKeyCombos, settings.folderKeyCombos)
        update(.pastesPlainTextWithModifier, settings.pastesPlainTextWithModifier)
        update(.plainTextPasteModifier, settings.plainTextPasteModifier)
        update(.deletesHistoryWithModifier, settings.deletesHistoryWithModifier)
        update(.historyDeletionModifier, settings.historyDeletionModifier)
        update(.pastesAndDeletesHistoryWithModifier, settings.pastesAndDeletesHistoryWithModifier)
        update(.pasteAndDeleteHistoryModifier, settings.pasteAndDeleteHistoryModifier)
        update(.pinsHistoryWithModifier, settings.pinsHistoryWithModifier)
        update(.historyPinModifier, settings.historyPinModifier)
        update(.observesScreenshots, settings.observesScreenshots)
    }

    func update<Value: Sendable>(_ key: AppStorageKey<Value>.Default, _ value: Value) {
        @Shared(key) var sharedValue
        $sharedValue.withLock { $0 = value }
    }
}

extension DependencyValues {
    var backupService: BackupService {
        get { self[BackupServiceKey.self] }
        set { self[BackupServiceKey.self] = newValue }
    }

    private enum BackupServiceKey: DependencyKey {
        static let liveValue = BackupService()
    }
}
