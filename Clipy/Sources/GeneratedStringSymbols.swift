// swiftlint:disable all
import Foundation
import SwiftUI

extension LocalizedStringResource {
    static var allowClipyInSystemSettingsPrivacySecurityAccessibility: LocalizedStringResource {
        LocalizedStringResource("Allow Clipy in System Settings > Privacy & Security > Accessibility.", defaultValue: "To paste automatically, allow Clipy in System Settings > Privacy & Security > Accessibility (the item is already copied to your clipboard).\n\nIf Clipy already appears enabled after an update, select it, click “−” to remove it, and add it again with “+” — toggling the switch alone does not refresh macOS permissions.", bundle: .main)
    }
    static var areYouSureWantToDeleteThisItem: LocalizedStringResource {
        LocalizedStringResource("Are you sure want to delete this item?", defaultValue: "Are you sure want to delete this item?", bundle: .main)
    }
    static var areYouSureYouWantToClearYourClipboardHistory: LocalizedStringResource {
        LocalizedStringResource("Are you sure you want to clear your clipboard history?", defaultValue: "Are you sure you want to clear your clipboard history?", bundle: .main)
    }
    static var cancel: LocalizedStringResource {
        LocalizedStringResource("Cancel", defaultValue: "Cancel", bundle: .main)
    }
    static var clearHistory: LocalizedStringResource {
        LocalizedStringResource("Clear History", defaultValue: "Clear History", bundle: .main)
    }
    static var clearSearch: LocalizedStringResource {
        LocalizedStringResource("Clear Search", defaultValue: "Clear Search", bundle: .main)
    }
    static var deleteItem: LocalizedStringResource {
        LocalizedStringResource("Delete Item", defaultValue: "Delete Item", bundle: .main)
    }
    static var dontAskAgainThisSession: LocalizedStringResource {
        LocalizedStringResource("Don't ask again in this session", defaultValue: "Don't ask again in this session", bundle: .main)
    }
    static var dontLaunch: LocalizedStringResource {
        LocalizedStringResource("Don't Launch", defaultValue: "Don't Launch", bundle: .main)
    }
    static var editSnippets: LocalizedStringResource {
        LocalizedStringResource("Edit Snippets", defaultValue: "Edit Snippets...", bundle: .main)
    }
    static var history: LocalizedStringResource {
        LocalizedStringResource("History", defaultValue: "History", bundle: .main)
    }
    static var launchClipyOnSystemStartup: LocalizedStringResource {
        LocalizedStringResource("Launch Clipy on system startup?", defaultValue: "Launch Clipy on system startup?", bundle: .main)
    }
    static var launchOnSystemStartup: LocalizedStringResource {
        LocalizedStringResource("Launch on system startup", defaultValue: "Launch on system startup", bundle: .main)
    }
    static var noSearchResults: LocalizedStringResource {
        LocalizedStringResource("No Search Results", defaultValue: "No Search Results", bundle: .main)
    }
    static var openSystemSettings: LocalizedStringResource {
        LocalizedStringResource("Open System Settings", defaultValue: "Open System Settings", bundle: .main)
    }
    static var pleaseAllowAccessibility: LocalizedStringResource {
        LocalizedStringResource("Please allow Accessibility", defaultValue: "Please allow Accessibility.", bundle: .main)
    }
    static var pleaseFillInTheContentsOfTheSnippet: LocalizedStringResource {
        LocalizedStringResource("Please fill in the contents of the snippet", defaultValue: "Please fill in the contents of the snippet", bundle: .main)
    }
    static var quitClipy: LocalizedStringResource {
        LocalizedStringResource("Quit Clipy", defaultValue: "Quit Clipy", bundle: .main)
    }
    static var search: LocalizedStringResource {
        LocalizedStringResource("Search", defaultValue: "Search", bundle: .main)
    }
    static var settings: LocalizedStringResource {
        LocalizedStringResource("Settings…", defaultValue: "Settings…", bundle: .main)
    }
    static var snippet: LocalizedStringResource {
        LocalizedStringResource("Snippet", defaultValue: "Snippet", bundle: .main)
    }
    static var pinned: LocalizedStringResource {
        LocalizedStringResource("Pinned", defaultValue: "Pinned", bundle: .main)
    }
    static var unpinAll: LocalizedStringResource {
        LocalizedStringResource("Unpin All", defaultValue: "Unpin All", bundle: .main)
    }
    static var transformAndPaste: LocalizedStringResource {
        LocalizedStringResource("Transform & Paste", defaultValue: "Transform & Paste", bundle: .main)
    }
    static var transformPlainText: LocalizedStringResource {
        LocalizedStringResource("Plain Text", defaultValue: "Plain Text", bundle: .main)
    }
    static var transformTrimWhitespace: LocalizedStringResource {
        LocalizedStringResource("Trim Whitespace & Newlines", defaultValue: "Trim Whitespace & Newlines", bundle: .main)
    }
    static var transformUppercase: LocalizedStringResource {
        LocalizedStringResource("UPPERCASE", defaultValue: "UPPERCASE", bundle: .main)
    }
    static var transformLowercase: LocalizedStringResource {
        LocalizedStringResource("lowercase", defaultValue: "lowercase", bundle: .main)
    }
    static var transformTitleCase: LocalizedStringResource {
        LocalizedStringResource("Title Case", defaultValue: "Title Case", bundle: .main)
    }
    static var transformSingleLine: LocalizedStringResource {
        LocalizedStringResource("Single Line", defaultValue: "Single Line", bundle: .main)
    }
    static var transformStripTrackingURLs: LocalizedStringResource {
        LocalizedStringResource("Clean Tracking URLs", defaultValue: "Clean Tracking URLs", bundle: .main)
    }
    static func unsupportedBackupSchemaVersion(_ version: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "Unsupported backup schema version: %lld",
            defaultValue: "Unsupported backup schema version: \(version)",
            bundle: .main
        )
    }
    static var youCanChangeThisLaterInSettings: LocalizedStringResource {
        LocalizedStringResource("You can change this later in Settings.", defaultValue: "You can change this later in Settings.", bundle: .main)
    }

    enum Settings {
        static var addApps: LocalizedStringResource {
            LocalizedStringResource("Add Apps…", defaultValue: "Add Apps…", table: "Settings", bundle: .main)
        }
        static var addAMenuItemToClearClipboardHistory: LocalizedStringResource {
            LocalizedStringResource("Add a menu item to clear clipboard history", defaultValue: "Add a menu item to clear clipboard history", table: "Settings", bundle: .main)
        }
        static var addAnAppToStopSavingItsClipboardHistory: LocalizedStringResource {
            LocalizedStringResource("Add an app to stop saving its clipboard history.", defaultValue: "Add an app to stop saving its clipboard history.", table: "Settings", bundle: .main)
        }
        static var additionalHistoryIsGroupedIntoFoldersSetTo0ToGroupAllHistoryIntoFolders: LocalizedStringResource {
            LocalizedStringResource("Additional history is grouped into folders. Set to 0 to group all history into folders.", defaultValue: "Additional history is grouped into folders. Set to 0 to group all history into folders.", table: "Settings", bundle: .main)
        }
        static var automaticHistoryDeletion: LocalizedStringResource {
            LocalizedStringResource("Automatic History Deletion", defaultValue: "Automatic History Deletion", table: "Settings", bundle: .main)
        }
        static var behavior: LocalizedStringResource {
            LocalizedStringResource("Behavior:", defaultValue: "Behavior:", table: "Settings", bundle: .main)
        }
        static var beta: LocalizedStringResource {
            LocalizedStringResource("Beta", defaultValue: "Beta", table: "Settings", bundle: .main)
        }
        static var betaFeatureSettingsMayNotBePreservedAfterAnUpdate: LocalizedStringResource {
            LocalizedStringResource("Beta feature settings may not be preserved after an update.", defaultValue: "Beta feature settings may not be preserved after an update.", table: "Settings", bundle: .main)
        }
        static var clearHistoryPeriodically: LocalizedStringResource {
            LocalizedStringResource("Clear History Periodically", defaultValue: "Clear History Periodically", table: "Settings", bundle: .main)
        }
        static var clearHistory: LocalizedStringResource {
            LocalizedStringResource("Clear History:", defaultValue: "Clear History:", table: "Settings", bundle: .main)
        }
        static var clearHistoryWhenClipyQuits: LocalizedStringResource {
            LocalizedStringResource("Clear history when Clipy quits", defaultValue: "Clear history when Clipy quits", table: "Settings", bundle: .main)
        }
        static var clipboardHistory: LocalizedStringResource {
            LocalizedStringResource("Clipboard History:", defaultValue: "Clipboard History:", table: "Settings", bundle: .main)
        }
        static var command: LocalizedStringResource {
            LocalizedStringResource("Command (⌘)", defaultValue: "Command (⌘)", table: "Settings", bundle: .main)
        }
        static var contentCopiedOnOtherAppleDevicesWillNotBeSavedToHistory: LocalizedStringResource {
            LocalizedStringResource("Content copied on other Apple devices will not be saved to history.", defaultValue: "Content copied on other Apple devices will not be saved to history.", table: "Settings", bundle: .main)
        }
        static var control: LocalizedStringResource {
            LocalizedStringResource("Control (⌃)", defaultValue: "Control (⌃)", table: "Settings", bundle: .main)
        }
        static var dateCreated: LocalizedStringResource {
            LocalizedStringResource("Date Created", defaultValue: "Date Created", table: "Settings", bundle: .main)
        }
        static var deleteFromHistory: LocalizedStringResource {
            LocalizedStringResource("Delete from history", defaultValue: "Delete from history", table: "Settings", bundle: .main)
        }
        static var doNotSaveUniversalClipboardContentToHistory: LocalizedStringResource {
            LocalizedStringResource("Do not save Universal Clipboard content to history", defaultValue: "Do not save Universal Clipboard content to history", table: "Settings", bundle: .main)
        }
        static var doNotSaveContentMarkedAsConfidentialToHistory: LocalizedStringResource {
            LocalizedStringResource("Do not save content marked as confidential to history", defaultValue: "Do not save content marked as confidential to history", table: "Settings", bundle: .main)
        }
        static var editSnippets: LocalizedStringResource {
            LocalizedStringResource("Edit Snippets:", defaultValue: "Edit Snippets:", table: "Settings", bundle: .main)
        }
        static var every3Days: LocalizedStringResource {
            LocalizedStringResource("Every 3 days", defaultValue: "Every 3 days", table: "Settings", bundle: .main)
        }
        static var every30Minutes: LocalizedStringResource {
            LocalizedStringResource("Every 30 minutes", defaultValue: "Every 30 minutes", table: "Settings", bundle: .main)
        }
        static var every4Hours: LocalizedStringResource {
            LocalizedStringResource("Every 4 hours", defaultValue: "Every 4 hours", table: "Settings", bundle: .main)
        }
        static var every5Minutes: LocalizedStringResource {
            LocalizedStringResource("Every 5 minutes", defaultValue: "Every 5 minutes", table: "Settings", bundle: .main)
        }
        static var every7Days: LocalizedStringResource {
            LocalizedStringResource("Every 7 days", defaultValue: "Every 7 days", table: "Settings", bundle: .main)
        }
        static var every8Hours: LocalizedStringResource {
            LocalizedStringResource("Every 8 hours", defaultValue: "Every 8 hours", table: "Settings", bundle: .main)
        }
        static var everyDay: LocalizedStringResource {
            LocalizedStringResource("Every day", defaultValue: "Every day", table: "Settings", bundle: .main)
        }
        static var everyHour: LocalizedStringResource {
            LocalizedStringResource("Every hour", defaultValue: "Every hour", table: "Settings", bundle: .main)
        }
        static var exclude: LocalizedStringResource {
            LocalizedStringResource("Exclude", defaultValue: "Exclude", table: "Settings", bundle: .main)
        }
        static var excludedApplications: LocalizedStringResource {
            LocalizedStringResource("Excluded applications", defaultValue: "Excluded applications", table: "Settings", bundle: .main)
        }
        static var files: LocalizedStringResource {
            LocalizedStringResource("Files", defaultValue: "Files", table: "Settings", bundle: .main)
        }
        static var general: LocalizedStringResource {
            LocalizedStringResource("General", defaultValue: "General", table: "Settings", bundle: .main)
        }
        static var html: LocalizedStringResource {
            LocalizedStringResource("HTML", defaultValue: "HTML", table: "Settings", bundle: .main)
        }
        static var height: LocalizedStringResource {
            LocalizedStringResource("Height", defaultValue: "Height", table: "Settings", bundle: .main)
        }
        static var hidden: LocalizedStringResource {
            LocalizedStringResource("Hidden", defaultValue: "Hidden", table: "Settings", bundle: .main)
        }
        static var highlightTheFirstItemWhenOpeningTheMenuWithAShortcut: LocalizedStringResource {
            LocalizedStringResource("Highlight the first item when opening the menu with a shortcut", defaultValue: "Highlight the first item when opening the menu with a shortcut", table: "Settings", bundle: .main)
        }
        static var historyItemsShownAtTheTopLevel: LocalizedStringResource {
            LocalizedStringResource("History items shown at the top level:", defaultValue: "History items shown at the top level:", table: "Settings", bundle: .main)
        }
        static var historyLimit: LocalizedStringResource {
            LocalizedStringResource("History limit:", defaultValue: "History limit:", table: "Settings", bundle: .main)
        }
        static var history: LocalizedStringResource {
            LocalizedStringResource("History:", defaultValue: "History:", table: "Settings", bundle: .main)
        }
        static var holdTheSelectedKeyWhileChoosingAHistoryItemToPerformTheAction: LocalizedStringResource {
            LocalizedStringResource("Hold the selected key while choosing a history item to perform the action.", defaultValue: "Hold the selected key while choosing a history item to perform the action.", table: "Settings", bundle: .main)
        }
        static var images: LocalizedStringResource {
            LocalizedStringResource("Images", defaultValue: "Images", table: "Settings", bundle: .main)
        }
        static var itemsPerFolder: LocalizedStringResource {
            LocalizedStringResource("Items per folder:", defaultValue: "Items per folder:", table: "Settings", bundle: .main)
        }
        static var lastUsed: LocalizedStringResource {
            LocalizedStringResource("Last Used", defaultValue: "Last Used", table: "Settings", bundle: .main)
        }
        static var launchOnLogin: LocalizedStringResource {
            LocalizedStringResource("Launch on Login", defaultValue: "Launch on Login", table: "Settings", bundle: .main)
        }
        static var mainMenu: LocalizedStringResource {
            LocalizedStringResource("Main Menu:", defaultValue: "Main Menu:", table: "Settings", bundle: .main)
        }
        static var markMenuItemsWithNumbers: LocalizedStringResource {
            LocalizedStringResource("Mark menu items with numbers", defaultValue: "Mark menu items with numbers", table: "Settings", bundle: .main)
        }
        static var maximumCharacters: LocalizedStringResource {
            LocalizedStringResource("Maximum characters:", defaultValue: "Maximum characters:", table: "Settings", bundle: .main)
        }
        static var maximumDisplayedTextLength: LocalizedStringResource {
            LocalizedStringResource("Maximum displayed text length:", defaultValue: "Maximum displayed text length:", table: "Settings", bundle: .main)
        }
        static var menu: LocalizedStringResource {
            LocalizedStringResource("Menu", defaultValue: "Menu", table: "Settings", bundle: .main)
        }
        static var menuItems: LocalizedStringResource {
            LocalizedStringResource("Menu Items:", defaultValue: "Menu Items:", table: "Settings", bundle: .main)
        }
        static var menuBarIcon: LocalizedStringResource {
            LocalizedStringResource("Menu bar icon:", defaultValue: "Menu bar icon:", table: "Settings", bundle: .main)
        }
        static var modifierKeyActions: LocalizedStringResource {
            LocalizedStringResource("Modifier Key Actions:", defaultValue: "Modifier Key Actions:", table: "Settings", bundle: .main)
        }
        static var noExcludedApps: LocalizedStringResource {
            LocalizedStringResource("No Excluded Apps", defaultValue: "No Excluded Apps", table: "Settings", bundle: .main)
        }
        static var openSettings: LocalizedStringResource {
            LocalizedStringResource("Open Settings", defaultValue: "Open Settings", table: "Settings", bundle: .main)
        }
        static var option: LocalizedStringResource {
            LocalizedStringResource("Option (⌥)", defaultValue: "Option (⌥)", table: "Settings", bundle: .main)
        }
        static var pdf: LocalizedStringResource {
            LocalizedStringResource("PDF", defaultValue: "PDF", table: "Settings", bundle: .main)
        }
        static var paneType: LocalizedStringResource {
            LocalizedStringResource("Pane Type", defaultValue: "Type", table: "Settings", bundle: .main)
        }
        static var pasteAndDeleteFromHistory: LocalizedStringResource {
            LocalizedStringResource("Paste and delete from history", defaultValue: "Paste and delete from history", table: "Settings", bundle: .main)
        }
        static var pasteAsPlainText: LocalizedStringResource {
            LocalizedStringResource("Paste as plain text", defaultValue: "Paste as plain text", table: "Settings", bundle: .main)
        }
        static var pasteAutomaticallyAfterSelection: LocalizedStringResource {
            LocalizedStringResource("Paste automatically after selection", defaultValue: "Paste automatically after selection", table: "Settings", bundle: .main)
        }
        static var plainText: LocalizedStringResource {
            LocalizedStringResource("Plain Text", defaultValue: "Plain Text", table: "Settings", bundle: .main)
        }
        static var previews: LocalizedStringResource {
            LocalizedStringResource("Previews:", defaultValue: "Previews:", table: "Settings", bundle: .main)
        }
        static var remove: LocalizedStringResource {
            LocalizedStringResource("Remove", defaultValue: "Remove", table: "Settings", bundle: .main)
        }
        static var replaceThePreviousEntry: LocalizedStringResource {
            LocalizedStringResource("Replace the previous entry", defaultValue: "Replace the previous entry", table: "Settings", bundle: .main)
        }
        static var reversed: LocalizedStringResource {
            LocalizedStringResource("Reversed", defaultValue: "Reversed", table: "Settings", bundle: .main)
        }
        static var richTextFormatRtf: LocalizedStringResource {
            LocalizedStringResource("Rich Text Format (RTF)", defaultValue: "Rich Text Format (RTF)", table: "Settings", bundle: .main)
        }
        static var richTextFormatDirectoryRtfd: LocalizedStringResource {
            LocalizedStringResource("Rich Text Format Directory (RTFD)", defaultValue: "Rich Text Format Directory (RTFD)", table: "Settings", bundle: .main)
        }
        static var saveDuplicateClipboardContent: LocalizedStringResource {
            LocalizedStringResource("Save duplicate clipboard content", defaultValue: "Save duplicate clipboard content", table: "Settings", bundle: .main)
        }
        static var saveScreenshotsInHistory: LocalizedStringResource {
            LocalizedStringResource("Save screenshots in history", defaultValue: "Save screenshots in history", table: "Settings", bundle: .main)
        }
        static var saveToHistory: LocalizedStringResource {
            LocalizedStringResource("Save to History:", defaultValue: "Save to History:", table: "Settings", bundle: .main)
        }
        static var screenshot: LocalizedStringResource {
            LocalizedStringResource("Screenshot:", defaultValue: "Screenshot:", table: "Settings", bundle: .main)
        }
        static var shift: LocalizedStringResource {
            LocalizedStringResource("Shift (⇧)", defaultValue: "Shift (⇧)", table: "Settings", bundle: .main)
        }
        static var shortcuts: LocalizedStringResource {
            LocalizedStringResource("Shortcuts", defaultValue: "Shortcuts", table: "Settings", bundle: .main)
        }
        static var showSearchBarInShortcutMenus: LocalizedStringResource {
            LocalizedStringResource("Show Search Bar in Shortcut Menus", defaultValue: "Show Search Bar in Shortcut Menus", table: "Settings", bundle: .main)
        }
        static var showAWarningBeforeClearingHistory: LocalizedStringResource {
            LocalizedStringResource("Show a warning before clearing history", defaultValue: "Show a warning before clearing history", table: "Settings", bundle: .main)
        }
        static var showColorCodePreview: LocalizedStringResource {
            LocalizedStringResource("Show color code preview", defaultValue: "Show color code preview", table: "Settings", bundle: .main)
        }
        static var showImages: LocalizedStringResource {
            LocalizedStringResource("Show images", defaultValue: "Show images", table: "Settings", bundle: .main)
        }
        static var showSnippetsAboveHistory: LocalizedStringResource {
            LocalizedStringResource("Show snippets above history", defaultValue: "Show snippets above history", table: "Settings", bundle: .main)
        }
        static var showTooltipsOnMenuItems: LocalizedStringResource {
            LocalizedStringResource("Show tooltips on menu items", defaultValue: "Show tooltips on menu items", table: "Settings", bundle: .main)
        }
        static var snippets: LocalizedStringResource {
            LocalizedStringResource("Snippets:", defaultValue: "Snippets:", table: "Settings", bundle: .main)
        }
        static var someAppsSuchAsPasswordManagersMarkSensitiveContentAsConfidential: LocalizedStringResource {
            LocalizedStringResource("Some apps, such as password managers, mark sensitive content as confidential.", defaultValue: "Some apps, such as password managers, mark sensitive content as confidential.", table: "Settings", bundle: .main)
        }
        static var sortHistoryBy: LocalizedStringResource {
            LocalizedStringResource("Sort history by:", defaultValue: "Sort history by:", table: "Settings", bundle: .main)
        }
        static var standard: LocalizedStringResource {
            LocalizedStringResource("Standard", defaultValue: "Standard", table: "Settings", bundle: .main)
        }
        static var startNumberingAt0: LocalizedStringResource {
            LocalizedStringResource("Start numbering at 0", defaultValue: "Start numbering at 0", table: "Settings", bundle: .main)
        }
        static var toKeepSettingsAccessibleEvenIfYouCannotOpenTheMenuThisShortcutCanBeChangedButCannotBeRemoved: LocalizedStringResource {
            LocalizedStringResource("To keep Settings accessible even if you cannot open the menu, this shortcut can be changed but cannot be removed.", defaultValue: "To keep Settings accessible even if you cannot open the menu, this shortcut can be changed but cannot be removed.", table: "Settings", bundle: .main)
        }
        static var tooltips: LocalizedStringResource {
            LocalizedStringResource("Tooltips:", defaultValue: "Tooltips:", table: "Settings", bundle: .main)
        }
        static var url: LocalizedStringResource {
            LocalizedStringResource("URL", defaultValue: "URL", table: "Settings", bundle: .main)
        }
        static var useNumberKeysAsShortcuts: LocalizedStringResource {
            LocalizedStringResource("Use number keys as shortcuts", defaultValue: "Use number keys as shortcuts", table: "Settings", bundle: .main)
        }
        static var width: LocalizedStringResource {
            LocalizedStringResource("Width", defaultValue: "Width", table: "Settings", bundle: .main)
        }
        static var characters: LocalizedStringResource {
            LocalizedStringResource("characters", defaultValue: "characters", table: "Settings", bundle: .main)
        }
        static var colorCodeParsingDescription: LocalizedStringResource {
            LocalizedStringResource("colorCodeParsingDescription", defaultValue: "Previews use the settings at copy time. Saved previews stay unchanged.", table: "Settings", bundle: .main)
        }
        static var firstItemHighlightDescription: LocalizedStringResource {
            LocalizedStringResource("firstItemHighlightDescription", defaultValue: "Turn off to let the Up Arrow key move to the last item.", table: "Settings", bundle: .main)
        }
        static var historyClearIntervalDescription: LocalizedStringResource {
            LocalizedStringResource("historyClearIntervalDescription", defaultValue: "Clears all history at the selected interval while Clipy is running. Snippets are not deleted.", table: "Settings", bundle: .main)
        }
        static var items: LocalizedStringResource {
            LocalizedStringResource("items", defaultValue: "items", table: "Settings", bundle: .main)
        }
        static var parseCSSNamedColors: LocalizedStringResource {
            LocalizedStringResource("parseCSSNamedColors", defaultValue: "CSS named colors", table: "Settings", bundle: .main)
        }
        static var parseColorCodesWithoutHash: LocalizedStringResource {
            LocalizedStringResource("parseColorCodesWithoutHash", defaultValue: "Color codes not starting with #", table: "Settings", bundle: .main)
        }
        static var px: LocalizedStringResource {
            LocalizedStringResource("px", defaultValue: "px", table: "Settings", bundle: .main)
        }
        static var pinOrUnpinFromHistory: LocalizedStringResource {
            LocalizedStringResource("Pin / Unpin from history", defaultValue: "Pin / Unpin from history", table: "Settings", bundle: .main)
        }
        static var alwaysPasteAsPlainText: LocalizedStringResource {
            LocalizedStringResource("Always paste as plain text", defaultValue: "Always paste as plain text", table: "Settings", bundle: .main)
        }
        static var trimWhitespaceOnPlainTextPaste: LocalizedStringResource {
            LocalizedStringResource("Trim whitespace when pasting plain text", defaultValue: "Trim whitespace when pasting plain text", table: "Settings", bundle: .main)
        }
        static var stripURLTrackingParametersOnPaste: LocalizedStringResource {
            LocalizedStringResource("Strip URL tracking parameters on paste", defaultValue: "Strip URL tracking parameters on paste", table: "Settings", bundle: .main)
        }
        static var backup: LocalizedStringResource {
            LocalizedStringResource("Backup:", defaultValue: "Backup:", table: "Settings", bundle: .main)
        }
        static var exportBackup: LocalizedStringResource {
            LocalizedStringResource("Export Backup…", defaultValue: "Export Backup…", table: "Settings", bundle: .main)
        }
        static var importBackup: LocalizedStringResource {
            LocalizedStringResource("Import Backup…", defaultValue: "Import Backup…", table: "Settings", bundle: .main)
        }
        static var backupDescription: LocalizedStringResource {
            LocalizedStringResource("Export or import settings, shortcuts, and snippets as JSON.", defaultValue: "Export or import settings, shortcuts, and snippets as JSON.", table: "Settings", bundle: .main)
        }
        static var importBackupQuestion: LocalizedStringResource {
            LocalizedStringResource("Import Snippets Backup?", defaultValue: "Import Snippets Backup?", table: "Settings", bundle: .main)
        }
        static var importBackupQuestionDescription: LocalizedStringResource {
            LocalizedStringResource("Choose whether to replace existing snippet folders or merge imported folders with your current snippets.", defaultValue: "Choose whether to replace existing snippet folders or merge imported folders with your current snippets.", table: "Settings", bundle: .main)
        }
        static var replaceSnippets: LocalizedStringResource {
            LocalizedStringResource("Replace Snippets", defaultValue: "Replace Snippets", table: "Settings", bundle: .main)
        }
        static var mergeSnippets: LocalizedStringResource {
            LocalizedStringResource("Keep & Merge", defaultValue: "Keep & Merge", table: "Settings", bundle: .main)
        }
        static var backupRestored: LocalizedStringResource {
            LocalizedStringResource("Backup Restored", defaultValue: "Backup Restored", table: "Settings", bundle: .main)
        }
        static var backupRestoredDescription: LocalizedStringResource {
            LocalizedStringResource("Your settings, shortcuts, and snippets have been updated.", defaultValue: "Your settings, shortcuts, and snippets have been updated.", table: "Settings", bundle: .main)
        }
        static var accessibilityPermissionRequiredDescription: LocalizedStringResource {
            LocalizedStringResource("Accessibility permission is inactive for this build. If Clipy is already toggled on, remove it with “−” and add it again with “+”.", defaultValue: "Accessibility permission is inactive for this build. If Clipy is already toggled on, remove it with “−” and add it again with “+”.", table: "Settings", bundle: .main)
        }
        static var openAccessibilitySettings: LocalizedStringResource {
            LocalizedStringResource("Open Accessibility Settings", defaultValue: "Open Accessibility Settings", table: "Settings", bundle: .main)
        }
    }
}

#if compiler(<6.2)
extension Toggle where Label == Text {
    nonisolated init(_ titleResource: LocalizedStringResource, isOn: Binding<Bool>) {
        self.init(isOn: isOn) {
            Text(titleResource)
        }
    }
}

extension Picker where Label == Text {
    nonisolated init(
        _ titleResource: LocalizedStringResource,
        selection: Binding<SelectionValue>,
        @ViewBuilder content: () -> Content
    ) {
        self.init(selection: selection, content: content) {
            Text(titleResource)
        }
    }
}

extension Label where Title == Text, Icon == Image {
    nonisolated init(_ titleResource: LocalizedStringResource, systemImage name: String) {
        self.init {
            Text(titleResource)
        } icon: {
            Image(systemName: name)
        }
    }
}

extension TextField where Label == Text {
    nonisolated init(
        _ titleResource: LocalizedStringResource,
        text: Binding<String>,
        prompt: Text? = nil
    ) {
        self.init(text: text, prompt: prompt) {
            Text(titleResource)
        }
    }
}
#endif
// swiftlint:enable all
