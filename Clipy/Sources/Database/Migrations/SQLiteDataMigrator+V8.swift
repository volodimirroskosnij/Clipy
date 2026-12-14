//
//  SQLiteDataMigrator+V8.swift
//  Clipy
//
//  Copyright © 2015-2026 Clipy Project.
//

import SQLiteData

extension DatabaseMigrator {
    mutating func registerMigrationV8() {
        registerMigration("Add isPinned to pasteboardHistories") { database in
            try #sql(
                """
                ALTER TABLE "pasteboardHistories"
                ADD COLUMN "isPinned" INTEGER NOT NULL DEFAULT 0
                """
            )
            .execute(database)

            try #sql(
                """
                CREATE INDEX "index_pasteboardHistories_on_isPinned"
                ON "pasteboardHistories" ("isPinned")
                """
            )
            .execute(database)
        }
    }
}
