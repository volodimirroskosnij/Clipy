//
//  SQLiteDataDatabase.swift
//
//  Clipy
//  HP: https://clipy-app.com
//
//  Created by Shunsuke Furubayashi on 2026/05/22.
//
//  Copyright © 2015-2026 Clipy Project.
//

import Dependencies
import Foundation
import SQLiteData

enum SQLiteDataDatabase {
    static func databaseURL() throws -> URL {
        var applicationSupportDirectory = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        if let bundleIdentifier = Bundle.main.bundleIdentifier {
            applicationSupportDirectory.append(path: bundleIdentifier)
            try? FileManager.default.createDirectory(
                at: applicationSupportDirectory,
                withIntermediateDirectories: true,
                attributes: nil
            )
        }
        return applicationSupportDirectory.appendingPathComponent("sqlite.db")
    }

    static var configuration: Configuration {
        @Dependency(\.context) var context

        var configuration = Configuration()
        configuration.prepareDatabase {
            $0.add(function: $normalizeSearchText)
            #if DEBUG
            switch context {
            case .live, .preview:
                $0.trace { print($0.expandedDescription) }
            case .test:
                break
            }
            #endif
        }
        return configuration
    }

    @DatabaseFunction(isDeterministic: true)
    static func normalizeSearchText(_ text: String?) -> String {
        (text ?? "").precomposedStringWithCanonicalMapping
            .folding(options: .caseInsensitive, locale: nil)
            .precomposedStringWithCanonicalMapping
    }
}

extension DependencyValues {
    mutating func bootstrapDatabase() throws {
        let database = try SQLiteData.defaultDatabase(
            path: SQLiteDataDatabase.databaseURL().absoluteString,
            configuration: SQLiteDataDatabase.configuration
        )

        var migrator = DatabaseMigrator()
        migrator.registerMigration()

        #if DEBUG
        @Dependency(\.context) var context
        switch context {
        case .live, .preview:
            migrator.eraseDatabaseOnSchemaChange = true
        case .test:
            break
        }
        #endif

        try migrator.migrate(database)

        defaultDatabase = database
    }
}
