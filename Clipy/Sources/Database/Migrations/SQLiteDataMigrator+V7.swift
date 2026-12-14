//
//  SQLiteDataMigrator+V7.swift
//  Clipy
//
//  Copyright © 2015-2026 Clipy Project.
//

import SQLiteData

extension DatabaseMigrator {
    mutating func registerMigrationV7() {
        registerMigration("Drop deviceID from pasteboardHistories") { database in
            try #sql(
                """
                ALTER TABLE "pasteboardHistories"
                DROP COLUMN "deviceID"
                """
            )
            .execute(database)
        }
    }
}
