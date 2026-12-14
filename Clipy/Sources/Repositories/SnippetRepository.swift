// 
//  SnippetRepository.swift
//
//  Clipy
//  HP: https://clipy-app.com
// 
//  Created by Shunsuke Furubayashi on 2026/05/23.
// 
//  Copyright © 2015-2026 Clipy Project.
//

import Combine
import Dependencies
import Foundation
import SQLiteData

protocol SnippetRepositoryProtocol {
    func observeFolderDetails() -> AnyPublisher<[SnippetFolderDetail], Never>
    func fetchFolderDetails() -> [SnippetFolderDetail]
    func fetchFolderDetail(id: SnippetFolder.ID) -> SnippetFolderDetail?

    func searchSnippets(query: String, folderID: SnippetFolder.ID?, limit: Int) -> [SnippetSearchResult]

    func insertFolder() -> SnippetFolder?
    func insertFolders(_ folders: [(title: String, snippets: [(title: String, content: String)])]) -> [SnippetFolderDetail]?
    func restoreFolders(_ folders: [SnippetFolderDetail], replaceExisting: Bool) -> [SnippetFolderDetail]?
    func updateFolderTitle(_ id: SnippetFolder.ID, title: String)
    func updateFolderIsEnabled(_ id: SnippetFolder.ID, isEnabled: Bool)
    func updateFolderIndexes(_ folderIDs: [SnippetFolder.ID])
    func deleteFolder(_ id: SnippetFolder.ID)

    func fetchSnippet(id: Snippet.ID) -> Snippet?
    func insertSnippet(to id: SnippetFolder.ID) -> Snippet?
    func updateSnippetTitle(_ id: Snippet.ID, title: String)
    func updateSnippetContent(_ id: Snippet.ID, content: String)
    func updateSnippetIsEnabled(_ id: Snippet.ID, isEnabled: Bool)
    func updateSnippetIndexes(_ snippetIDs: [Snippet.ID])
    func moveSnippet(_ id: Snippet.ID, to folderID: SnippetFolder.ID, snippetIDs: [Snippet.ID])
    func deleteSnippet(_ id: Snippet.ID)
}

final class SnippetRepository: SnippetRepositoryProtocol {
    @Dependency(\.defaultDatabase)
    private var database

    @FetchAll(SnippetFolder.all.order(by: \.index))
    private var folders
    @FetchAll(Snippet.all.order(by: \.index))
    private var snippets

    func observeFolderDetails() -> AnyPublisher<[SnippetFolderDetail], Never> {
        Publishers.CombineLatest(_folders.publisher, _snippets.publisher)
            .map { Self.folderDetails(folders: $0, snippets: $1) }
            .eraseToAnyPublisher()
    }

    func fetchFolderDetails() -> [SnippetFolderDetail] {
        withErrorReporting {
            try database.read { database in
                let folders = try SnippetFolder.all.order(by: \.index)
                    .fetchAll(database)
                let snippets = try Snippet.all.order(by: \.index)
                    .fetchAll(database)
                return Self.folderDetails(folders: folders, snippets: snippets)
            }
        } ?? []
    }

    func fetchFolderDetail(id: SnippetFolder.ID) -> SnippetFolderDetail? {
        withErrorReporting {
            try database.read { database in
                guard let folder = try SnippetFolder.find(id).fetchOne(database) else {
                    return nil
                }
                let snippets = try Snippet.where { $0.folderID.eq(id) }.order(by: \.index).fetchAll(database)
                return SnippetFolderDetail(folder: folder, snippets: snippets)
            }
        }
    }

    func searchSnippets(query: String, folderID: SnippetFolder.ID?, limit: Int) -> [SnippetSearchResult] {
        let terms = SQLiteDataDatabase.normalizeSearchText(query).split(whereSeparator: \.isWhitespace).map(String.init)
        guard !terms.isEmpty, !query.utf8.contains(0) else {
            return []
        }

        return withErrorReporting {
            try database.read { database in
                let matches = terms.map { term in
                    let searchIDs = SnippetSearch.where { columns in
                        if term.unicodeScalars.count >= 3 {
                            let phrase = "\"\(term.replacingOccurrences(of: "\"", with: "\"\""))\""
                            columns.match(phrase)
                        } else {
                            columns.title.instr(term) > 0 || columns.content.instr(term) > 0
                        }
                    }
                    .select(\.id)
                    let folderIDs = SnippetFolderSearch.where { columns in
                        if term.unicodeScalars.count >= 3 {
                            let phrase = "\"\(term.replacingOccurrences(of: "\"", with: "\"\""))\""
                            columns.match(phrase)
                        } else {
                            columns.title.instr(term) > 0
                        }
                    }
                    .select(\.id)
                    return (searchIDs: searchIDs, folderIDs: folderIDs)
                }
                let directMatches = matches.reduce(Snippet.none) { snippets, match in
                    snippets.or(Snippet.where { $0.id.in(match.searchIDs) })
                }
                .select(\.id)

                var snippets = Snippet
                    .where(\.isEnabled)
                    .where { columns in
                        for match in matches {
                            columns.id.in(match.searchIDs) || columns.folderID.in(match.folderIDs)
                        }
                    }
                if let folderID {
                    snippets = snippets
                        .where { $0.folderID.eq(folderID) }
                }

                return try snippets
                    .join(SnippetFolder.where(\.isEnabled)) { $0.folderID.eq($1.id) }
                    .order { ($0.id.in(directMatches).desc(), $1.index, $0.index) }
                    .limit(limit)
                    .select { SnippetSearchResult.Columns(folderTitle: $1.title, snippet: $0) }
                    .fetchAll(database)
            }
        } ?? []
    }

    func insertFolder() -> SnippetFolder? {
        withErrorReporting {
            return try database.write { database in
                let lastIndex = try SnippetFolder.order { $0.index.desc() }
                    .select { $0.index }
                    .fetchOne(database) ?? -1
                let folder = SnippetFolder.Draft(
                    title: "untitled folder",
                    index: lastIndex + 1,
                    isEnabled: true
                )
                return try SnippetFolder.insert { folder }.returning(\.self).fetchOne(database)
            }
        }
    }

    func insertFolders(_ folders: [(title: String, snippets: [(title: String, content: String)])]) -> [SnippetFolderDetail]? {
        withErrorReporting {
            try database.write { database in
                let lastIndex = try SnippetFolder.order { $0.index.desc() }
                    .select { $0.index }
                    .fetchOne(database) ?? -1
                var details = [SnippetFolderDetail]()
                try folders.enumerated().forEach { index, folders in
                    let folder = SnippetFolder.Draft(
                        title: folders.title,
                        index: lastIndex + index + 1,
                        isEnabled: true
                    )
                    guard let insertedFolder = try SnippetFolder.insert(values: { folder }).returning(\.self).fetchOne(database) else {
                        return
                    }
                    let snippets = folders.snippets.enumerated().map { snippetIndex, snippet in
                        Snippet.Draft(
                            folderID: insertedFolder.id,
                            title: snippet.title,
                            content: snippet.content,
                            index: snippetIndex,
                            isEnabled: true
                        )
                    }
                    let insertedSnippets = try Snippet.insert { snippets }.returning(\.self).fetchAll(database)
                    details.append(SnippetFolderDetail(folder: insertedFolder, snippets: insertedSnippets))
                }
                return details
            }
        }
    }

    func restoreFolders(_ folders: [SnippetFolderDetail], replaceExisting: Bool) -> [SnippetFolderDetail]? {
        withErrorReporting {
            try database.write { database in
                if replaceExisting {
                    try SnippetFolder.delete().execute(database)
                }
                let startingIndex: Int
                if replaceExisting {
                    startingIndex = 0
                } else {
                    let lastIndex = try SnippetFolder.order { $0.index.desc() }
                        .select(\.index)
                        .fetchOne(database) ?? -1
                    startingIndex = lastIndex + 1
                }

                var restoredDetails = [SnippetFolderDetail]()
                for (folderOffset, detail) in folders.enumerated() {
                    let existingFolder = try SnippetFolder.find(detail.folder.id).fetchOne(database)
                    let folderID = existingFolder == nil || replaceExisting ? detail.folder.id : SnippetFolder.ID(rawValue: UUID())
                    let folder = SnippetFolder(
                        id: folderID,
                        title: detail.folder.title,
                        index: replaceExisting ? folderOffset : startingIndex + folderOffset,
                        isEnabled: detail.folder.isEnabled
                    )
                    try SnippetFolder.upsert { folder }.execute(database)

                    let snippets = detail.snippets.enumerated().map { snippetOffset, snippet in
                        let existingSnippet = try? Snippet.find(snippet.id).fetchOne(database)
                        let snippetID = existingSnippet == nil || replaceExisting ? snippet.id : Snippet.ID(rawValue: UUID())
                        return Snippet(
                            id: snippetID,
                            folderID: folderID,
                            title: snippet.title,
                            content: snippet.content,
                            index: snippetOffset,
                            isEnabled: snippet.isEnabled
                        )
                    }
                    try Snippet.upsert { snippets }.execute(database)
                    restoredDetails.append(SnippetFolderDetail(folder: folder, snippets: snippets))
                }
                return restoredDetails
            }
        }
    }

    func updateFolderTitle(_ id: SnippetFolder.ID, title: String) {
        withErrorReporting {
            try database.write { database in
                try SnippetFolder.where { $0.id.eq(id) }
                    .update { $0.title = title }
                    .execute(database)
            }
        }
    }

    func updateFolderIsEnabled(_ id: SnippetFolder.ID, isEnabled: Bool) {
        withErrorReporting {
            try database.write { database in
                try SnippetFolder.where { $0.id.eq(id) }
                    .update { $0.isEnabled = isEnabled }
                    .execute(database)
            }
        }
    }

    func updateFolderIndexes(_ folderIDs: [SnippetFolder.ID]) {
        withErrorReporting {
            try database.write { database in
                try folderIDs.enumerated().forEach { index, folderID in
                    try SnippetFolder.where { $0.id.eq(folderID) }
                        .update { $0.index = index }
                        .execute(database)
                }
            }
        }
    }

    func deleteFolder(_ id: SnippetFolder.ID) {
        withErrorReporting {
            try database.write { database in
                try SnippetFolder.delete().where { $0.id.eq(id) }.execute(database)
            }
        }
    }

    func fetchSnippet(id: Snippet.ID) -> Snippet? {
        withErrorReporting {
            try database.read { database in
                try Snippet.find(id).fetchOne(database)
            }
        }
    }

    func insertSnippet(to id: SnippetFolder.ID) -> Snippet? {
        withErrorReporting {
            return try database.write { database in
                let lastIndex = try Snippet.where { $0.folderID.eq(id) }
                    .order { $0.index.desc() }
                    .select { $0.index }
                    .fetchOne(database) ?? -1
                let snippet = Snippet.Draft(
                    folderID: id,
                    title: "untitled snippet",
                    content: "",
                    index: lastIndex + 1,
                    isEnabled: true
                )
                // On macOS 13, fetchOne caused snippet insertion to fail with "Transaction was aborted".
                // Use fetchAll to consume the RETURNING result completely before committing.
                return try Snippet.insert { snippet }.returning(\.self).fetchAll(database).first
            }
        }
    }

    func updateSnippetTitle(_ id: Snippet.ID, title: String) {
        withErrorReporting {
            try database.write { database in
                try Snippet.where { $0.id.eq(id) }
                    .update { $0.title = title }
                    .execute(database)
            }
        }
    }

    func updateSnippetContent(_ id: Snippet.ID, content: String) {
        withErrorReporting {
            try database.write { database in
                try Snippet.where { $0.id.eq(id) }
                    .update { $0.content = content }
                    .execute(database)
            }
        }
    }

    func updateSnippetIsEnabled(_ id: Snippet.ID, isEnabled: Bool) {
        withErrorReporting {
            try database.write { database in
                try Snippet.where { $0.id.eq(id) }
                    .update { $0.isEnabled = isEnabled }
                    .execute(database)
            }
        }
    }

    func updateSnippetIndexes(_ snippetIDs: [Snippet.ID]) {
        withErrorReporting {
            try database.write { database in
                try snippetIDs.enumerated().forEach { index, snippetID in
                    try Snippet.where { $0.id.eq(snippetID) }
                        .update { $0.index = index }
                        .execute(database)
                }
            }
        }
    }

    func moveSnippet(_ id: Snippet.ID, to folderID: SnippetFolder.ID, snippetIDs: [Snippet.ID]) {
        withErrorReporting {
            try database.write { database in
                try Snippet.where { $0.id.eq(id) }
                    .update { $0.folderID = folderID }
                    .execute(database)
                try snippetIDs.enumerated().forEach { index, snippetID in
                    try Snippet.where { $0.id.eq(snippetID) }
                        .update { $0.index = index }
                        .execute(database)
                }
            }
        }
    }

    func deleteSnippet(_ id: Snippet.ID) {
        withErrorReporting {
            try database.write { database in
                try Snippet.delete().where { $0.id.eq(id) }.execute(database)
            }
        }
    }
}

private extension SnippetRepository {
    static func folderDetails(folders: [SnippetFolder], snippets: [Snippet]) -> [SnippetFolderDetail] {
        let snippetsByFolderID = Dictionary(grouping: snippets, by: \.folderID)
        return folders.map { folder in
            SnippetFolderDetail(
                folder: folder,
                snippets: snippetsByFolderID[folder.id] ?? []
            )
        }
    }
}

extension DependencyValues {
    var snippetRepository: SnippetRepositoryProtocol {
        get { self[SnippetRepositoryKey.self] }
        set { self[SnippetRepositoryKey.self] = newValue }
    }

    private enum SnippetRepositoryKey: DependencyKey {
        static let liveValue: any SnippetRepositoryProtocol = SnippetRepository()
    }
}
