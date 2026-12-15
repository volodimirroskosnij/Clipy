//
//  PasteboardHistoryRepositoryPinningTests.swift
//  ClipyTests
//
//  Copyright © 2015-2026 Clipy Project.
//

import AppKit
import Dependencies
import DependenciesTestSupport
import Sharing
import Testing
@testable import Clipy

@MainActor
@Suite(
    .dependencies {
        try $0.bootstrapDatabase()
    }
)
struct PasteboardHistoryRepositoryPinningTests {
    let repository = PasteboardHistoryRepository()

    @Test
    func pinnedHistoriesSortFirstAndSurviveClearAndTrim() throws {
        let pinnedContent = try #require(makeTextContent("Pinned note"))
        let regularOld = try #require(makeTextContent("Old note"))
        let regularNew = try #require(makeTextContent("New note"))
        let pinnedID = PasteboardHistory.ID(rawValue: pinnedContent.hash)
        let oldID = PasteboardHistory.ID(rawValue: regularOld.hash)
        let newID = PasteboardHistory.ID(rawValue: regularNew.hash)

        repository.save(id: pinnedID, content: pinnedContent, updateAt: 1)
        repository.save(id: oldID, content: regularOld, updateAt: 2)
        repository.save(id: newID, content: regularNew, updateAt: 3)

        repository.togglePinned(id: pinnedID)
        #expect(repository.fetchPinnedCount() == 1)

        let details = repository.fetchHistoryDetails(
            sortsByCreatedAt: false,
            includesThumbnailAsset: false,
            limit: 10
        )
        #expect(details.map(\.history.id) == [pinnedID, newID, oldID])

        let searchResults = repository.searchHistoryDetails(
            query: "note",
            sortsByCreatedAt: false,
            includesThumbnailAsset: false,
            limit: 10
        )
        #expect(searchResults.map(\.history.id) == [pinnedID, newID, oldID])

        repository.deleteOverflowingHistories(sortsByCreatedAt: false, maxHistorySize: 1)
        let trimmedIDs = repository
            .fetchHistoryDetails(sortsByCreatedAt: false, includesThumbnailAsset: false, limit: 10)
            .map(\.history.id)
        #expect(trimmedIDs == [pinnedID, newID])

        repository.deleteAll()
        let remainingIDs = repository
            .fetchHistoryDetails(sortsByCreatedAt: false, includesThumbnailAsset: false, limit: 10)
            .map(\.history.id)
        #expect(remainingIDs == [pinnedID])

        repository.unpinAll()
        #expect(repository.fetchPinnedCount() == 0)
        repository.deleteAll()
        let empty = repository.fetchHistoryDetails(
            sortsByCreatedAt: false,
            includesThumbnailAsset: false,
            limit: 10
        )
        #expect(empty.isEmpty)
    }

    @Test
    func recentHistoryExcludesPinPriorityAndTransformLatestUsesRecentText() throws {
        let testPasteboard = NSPasteboard.withUniqueName()
        defer { testPasteboard.releaseGlobally() }

        let pinnedContent = try #require(makeTextContent("Pinned old"))
        let newerContent = try #require(makeTextContent("Latest note"))
        let pinnedID = PasteboardHistory.ID(rawValue: pinnedContent.hash)
        let newerID = PasteboardHistory.ID(rawValue: newerContent.hash)

        repository.save(id: pinnedID, content: pinnedContent, updateAt: 10)
        repository.save(id: newerID, content: newerContent, updateAt: 20)
        repository.togglePinned(id: pinnedID)

        let recentIDs = repository.fetchRecentHistoryDetails(limit: 10).map(\.history.id)
        #expect(recentIDs == [newerID, pinnedID])

        testPasteboard.clearContents()
        testPasteboard.setData(Data([0x49, 0x49, 0x2A, 0x00]), forType: .tiff)

        @Shared(.pastesAutomatically) var pastesAutomatically
        let originalPastesAutomatically = pastesAutomatically
        $pastesAutomatically.withLock { $0 = false }
        defer { $pastesAutomatically.withLock { $0 = originalPastesAutomatically } }

        withDependencies {
            $0.pasteboard = testPasteboard
            $0.pasteboardHistoryRepository = repository
        } operation: {
            let service = PasteService()
            service.transformAndPasteLatest(.uppercase)
        }

        #expect(testPasteboard.string(forType: .string) == "LATEST NOTE")
        #expect(testPasteboard.data(forType: .tiff) == nil)
    }

    private func makeTextContent(_ string: String) -> PasteboardContent? {
        guard let data = string.data(using: .utf8) else { return nil }
        return PasteboardContent(assets: [PasteboardContent.Asset(type: .string, data: data)])
    }
}
