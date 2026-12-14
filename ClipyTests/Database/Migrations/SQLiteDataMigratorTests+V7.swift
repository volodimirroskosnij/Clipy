//
//  SQLiteDataMigratorTests+V7.swift
//  ClipyTests
//
//  Copyright © 2015-2026 Clipy Project.
//

import SQLiteData
import Testing
@testable import Clipy

extension SQLiteDataMigratorTests {
    @Test
    func migrationV7() throws {
        let database = try DatabaseQueue(configuration: SQLiteDataDatabase.configuration)
        var migrator = DatabaseMigrator()
        migrator.registerMigrationV1()
        migrator.registerMigrationV2()
        migrator.registerMigrationV3()
        migrator.registerMigrationV4()
        migrator.registerMigrationV5()
        migrator.registerMigrationV6()
        migrator.registerMigrationV7()
        try migrator.migrate(database)

        try expectV5TableNames(database)
        try expectV5Triggers(database)
        try expectV5Tables(database)
        try expectV6Indexes(database)
        try expectV7Tables(database)
    }

    func expectV7Tables(_ database: DatabaseQueue) throws {
        try database.read { database in
            let columnNames = try columnNames(of: "pasteboardHistories", database: database)
            #expect(
                columnNames == [
                    "contentHash",
                    "createdAt",
                    "id",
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
