//
//  SQLiteDataMigratorTests+V8.swift
//  ClipyTests
//
//  Copyright © 2015-2026 Clipy Project.
//

import SQLiteData
import Testing
@testable import Clipy

extension SQLiteDataMigratorTests {
    @Test
    func migrationV8() throws {
        let database = try DatabaseQueue(configuration: SQLiteDataDatabase.configuration)
        var migrator = DatabaseMigrator()
        migrator.registerMigration()
        try migrator.migrate(database)

        try expectV5TableNames(database)
        try expectV5Triggers(database)
        try expectV5Tables(database)
        try expectV8Indexes(database)
        try expectV8Tables(database)
    }

    func expectV8Indexes(_ database: DatabaseQueue) throws {
        try database.read { database in
            let indexNames = try indexes(database)
            #expect(
                indexNames == [
                    "index_pasteboardHistories_on_contentHash",
                    "index_pasteboardHistories_on_createdAt",
                    "index_pasteboardHistories_on_isPinned",
                    "index_pasteboardHistories_on_updateAt",
                    "index_pasteboardHistoryAssets_on_pasteboardHistoryID_index",
                    "index_snippetFolders_on_index",
                    "index_snippets_on_folderID",
                    "index_snippets_on_folderID_index",
                    "index_snippets_on_index"
                ]
            )
        }
    }

    func expectV8Tables(_ database: DatabaseQueue) throws {
        try database.read { database in
            let columnNames = try columnNames(of: "pasteboardHistories", database: database)
            #expect(
                columnNames == [
                    "contentHash",
                    "createdAt",
                    "id",
                    "isPinned",
                    "ocrText",
                    "pasteboardTypes",
                    "title",
                    "updateAt"
                ]
            )
        }
        try expectV4TablesExceptPasteboardHistories(database)
    }
}
