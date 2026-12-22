//
//  ExportTagSelection.swift
//  Pulse
//
//  Created by Marcus Raitner on 22.12.26.
//

import Foundation

/// The tags chosen for the JSON export, relative to the tags that exist.
/// `nonisolated`: pure set logic, so it must not inherit the app's default main-actor isolation.
nonisolated struct ExportTagSelection {
    let selected: Set<String>
    let tagNames: [String]

    /// Without any tags there is nothing to select, so an empty selection must not block the export.
    var allowsExport: Bool {
        tagNames.isEmpty || !selected.isEmpty
    }

    /// `nil` means no restriction, so untagged moments are exported too.
    /// Compares names, not counts: iCloud sync can leave two tags with the same name.
    var filter: Set<String>? {
        selected.isSuperset(of: tagNames) ? nil : selected
    }
}
