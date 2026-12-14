//
//  PasteTextTransformTests.swift
//  ClipyTests
//
//  Copyright © 2015-2026 Clipy Project.
//

import Testing
@testable import Clipy

struct PasteTextTransformTests {
    @Test
    func basicTransforms() {
        #expect(PasteTextTransform.apply(.plainText, to: "  Hello\nWorld  ") == "  Hello\nWorld  ")
        #expect(PasteTextTransform.apply(.trimWhitespace, to: "  Hello World \n ") == "Hello World")
        #expect(PasteTextTransform.apply(.uppercase, to: "Clipy App") == "CLIPY APP")
        #expect(PasteTextTransform.apply(.lowercase, to: "Clipy App") == "clipy app")
        #expect(PasteTextTransform.apply(.titleCase, to: "hello clipy world") == "Hello Clipy World")
        #expect(
            PasteTextTransform.apply(.singleLine, to: "  first line  \n\n  second line \n third ")
                == "first line second line third"
        )
    }

    @Test
    func stripTrackingParametersRemovesTrackersAndKeepsContentParams() {
        let input = "https://example.com/article?utm_source=x&id=42&fbclid=abc#section"
        let expected = "https://example.com/article?id=42#section"
        #expect(PasteTextTransform.apply(.stripTrackingURLs, to: input) == expected)

        let onlyTracking = "https://example.com/clean?utm_medium=social&gclid=123"
        #expect(PasteTextTransform.apply(.stripTrackingURLs, to: onlyTracking) == "https://example.com/clean")

        let noTracking = "https://example.com/page?page=2&sort=asc"
        #expect(PasteTextTransform.apply(.stripTrackingURLs, to: noTracking) == noTracking)
    }

    @Test
    func cleanPasteTextCombinesOptionsSafely() {
        let raw = "  https://youtu.be/abc123?si=track123&t=42  \n"
        #expect(
            PasteTextTransform.cleanPasteText(
                raw,
                trimWhitespace: true,
                stripTrackingURLs: true
            ) == "https://youtu.be/abc123?t=42"
        )
    }
}
