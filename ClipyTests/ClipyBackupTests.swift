//
//  ClipyBackupTests.swift
//  ClipyTests
//
//  Copyright © 2015-2026 Clipy Project.
//

import Dependencies
import DependenciesTestSupport
import Foundation
import Magnet
import Sharing
import Testing
@testable import Clipy

@MainActor
@Suite(
    .serialized,
    .dependencies {
        try $0.bootstrapDatabase()
    }
)
struct ClipyBackupTests {
    @Dependency(\.snippetRepository)
    private var snippetRepository

    @Test
    func exportAndRestoreRoundTripPreservesSettingsAndSnippets() throws {
        @Shared(.maximumHistoryCount) var maximumHistoryCount
        @Shared(.alwaysPasteAsPlainText) var alwaysPasteAsPlainText
        @Shared(.stripsTrackingParametersFromURLs) var stripsTrackingParametersFromURLs

        $maximumHistoryCount.withLock { $0 = 75 }
        $alwaysPasteAsPlainText.withLock { $0 = true }
        $stripsTrackingParametersFromURLs.withLock { $0 = true }

        let inserted = try #require(
            snippetRepository.insertFolders([
                (title: "Work", snippets: [(title: "Greeting", content: "Hello team")])
            ])
        )
        let originalFolderID = try #require(inserted.first?.folder.id)

        let backupService = BackupService()
        let data = try backupService.exportBackupData(now: Date(timeIntervalSince1970: 1_700_000_000))

        $maximumHistoryCount.withLock { $0 = 10 }
        $alwaysPasteAsPlainText.withLock { $0 = false }
        $stripsTrackingParametersFromURLs.withLock { $0 = false }
        snippetRepository.deleteFolder(originalFolderID)
        #expect(snippetRepository.fetchFolderDetails().isEmpty)

        try backupService.restoreBackup(from: data, snippetMode: .replaceAll)

        #expect(maximumHistoryCount == 75)
        #expect(alwaysPasteAsPlainText == true)
        #expect(stripsTrackingParametersFromURLs == true)

        let restoredFolders = snippetRepository.fetchFolderDetails()
        #expect(restoredFolders.count == 1)
        #expect(restoredFolders.first?.folder.id == originalFolderID)
        #expect(restoredFolders.first?.folder.title == "Work")
        #expect(restoredFolders.first?.snippets.first?.title == "Greeting")
        #expect(restoredFolders.first?.snippets.first?.content == "Hello team")
    }

    @Test
    func mergeAppendPreservesExistingSnippets() throws {
        _ = try #require(
            snippetRepository.insertFolders([
                (title: "Imported", snippets: [(title: "One", content: "1")])
            ])
        )
        let backupService = BackupService()
        let data = try backupService.exportBackupData()

        let existing = try #require(
            snippetRepository.insertFolders([
                (title: "Local", snippets: [(title: "Two", content: "2")])
            ])
        )
        #expect(existing.count == 1)

        try backupService.restoreBackup(from: data, snippetMode: .mergeAppend)

        let titles = snippetRepository.fetchFolderDetails().map(\.folder.title)
        #expect(titles.contains("Imported"))
        #expect(titles.contains("Local"))
    }

    @Test
    func decodeRejectsUnsupportedSchemaVersion() throws {
        let backupService = BackupService()
        let validData = try backupService.exportBackupData()
        var jsonObject = try #require(
            try JSONSerialization.jsonObject(with: validData) as? [String: Any]
        )
        jsonObject["schemaVersion"] = 999
        let invalidData = try JSONSerialization.data(withJSONObject: jsonObject)

        #expect(throws: ClipyBackupError.self) {
            try backupService.decodeBackup(from: invalidData)
        }
    }
}
