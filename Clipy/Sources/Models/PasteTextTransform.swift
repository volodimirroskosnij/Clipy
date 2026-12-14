//
//  PasteTextTransform.swift
//  Clipy
//
//  Copyright © 2015-2026 Clipy Project.
//

import Foundation

enum PasteTextTransform: String, CaseIterable, Identifiable {
    case plainText
    case trimWhitespace
    case uppercase
    case lowercase
    case titleCase
    case singleLine
    case stripTrackingURLs

    var id: String { rawValue }

    var title: String {
        switch self {
        case .plainText:
            String(localized: .transformPlainText)
        case .trimWhitespace:
            String(localized: .transformTrimWhitespace)
        case .uppercase:
            String(localized: .transformUppercase)
        case .lowercase:
            String(localized: .transformLowercase)
        case .titleCase:
            String(localized: .transformTitleCase)
        case .singleLine:
            String(localized: .transformSingleLine)
        case .stripTrackingURLs:
            String(localized: .transformStripTrackingURLs)
        }
    }

    static func apply(_ transform: PasteTextTransform, to string: String) -> String {
        switch transform {
        case .plainText:
            string
        case .trimWhitespace:
            string.trimmingCharacters(in: .whitespacesAndNewlines)
        case .uppercase:
            string.localizedUppercase
        case .lowercase:
            string.localizedLowercase
        case .titleCase:
            string.localizedCapitalized
        case .singleLine:
            string
                .split(whereSeparator: \.isNewline)
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
                .joined(separator: " ")
        case .stripTrackingURLs:
            stripTrackingParameters(in: string)
        }
    }

    static func cleanPasteText(
        _ string: String,
        trimWhitespace: Bool,
        stripTrackingURLs: Bool
    ) -> String {
        var result = string
        if stripTrackingURLs {
            result = stripTrackingParameters(in: result)
        }
        if trimWhitespace {
            result = result.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return result
    }

    static func stripTrackingParameters(in string: String) -> String {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else {
            return string
        }
        let nsRange = NSRange(string.startIndex..<string.endIndex, in: string)
        let matches = detector.matches(in: string, options: [], range: nsRange)
        guard !matches.isEmpty else { return string }

        var result = string
        for match in matches.reversed() {
            guard let range = Range(match.range, in: result) else { continue }
            let rawURL = String(result[range])
            guard let cleanedURL = cleanedURLString(from: rawURL), cleanedURL != rawURL else { continue }
            result.replaceSubrange(range, with: cleanedURL)
        }
        return result
    }

    private static func cleanedURLString(from rawURL: String) -> String? {
        guard var components = URLComponents(string: rawURL),
              let scheme = components.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              let queryItems = components.queryItems,
              !queryItems.isEmpty
        else {
            return nil
        }
        let filteredItems = queryItems.filter { !isTrackingQueryParameter($0.name) }
        guard filteredItems.count != queryItems.count else { return nil }
        components.queryItems = filteredItems.isEmpty ? nil : filteredItems
        return components.string
    }

    private static let trackingParameters: Set<String> = [
        "fbclid", "gclid", "gbraid", "wbraid", "dclid", "msclkid",
        "yclid", "ysclid", "mc_cid", "mc_eid", "igshid", "igsh",
        "si", "_hsenc", "_hsmi", "ref_src", "ref_url", "vero_id",
        "oly_enc_id", "oly_anon_id"
    ]

    private static func isTrackingQueryParameter(_ name: String) -> Bool {
        let lowercased = name.lowercased()
        return lowercased.hasPrefix("utm_") || trackingParameters.contains(lowercased)
    }
}
