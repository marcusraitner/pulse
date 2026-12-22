//
//  ExportTagSelectionTests.swift
//  PulseTests
//
//  Created by Marcus Raitner on 22.12.26.
//

import Testing
@testable import Pulse
internal import Foundation

@Suite("ExportTagSelection")
struct ExportTagSelectionTests {

    // MARK: allowsExport

    @Test("Export is possible when no tags exist")
    func allowsExportWithoutTags() {
        #expect(ExportTagSelection(selected: [], tagNames: []).allowsExport)
    }

    @Test("Export is blocked when tags exist but none is selected")
    func blocksExportWithNothingSelected() {
        #expect(!ExportTagSelection(selected: [], tagNames: ["Focus", "Sleep"]).allowsExport)
    }

    @Test("Export is possible with some tags selected")
    func allowsExportWithPartialSelection() {
        #expect(ExportTagSelection(selected: ["Focus"], tagNames: ["Focus", "Sleep"]).allowsExport)
    }

    // MARK: filter

    @Test("No filter when no tags exist")
    func noFilterWithoutTags() {
        #expect(ExportTagSelection(selected: [], tagNames: []).filter == nil)
    }

    @Test("No filter when every tag is selected")
    func noFilterWithAllSelected() {
        #expect(ExportTagSelection(selected: ["Focus", "Sleep"], tagNames: ["Focus", "Sleep"]).filter == nil)
    }

    @Test("No filter when every tag is selected and a name exists twice")
    func noFilterWithDuplicateNames() {
        // CloudKit rules out unique constraints, so two devices can each create the same tag
        #expect(ExportTagSelection(selected: ["Focus", "Sleep"], tagNames: ["Focus", "Focus", "Sleep"]).filter == nil)
    }

    @Test("A partial selection filters by the selected tags")
    func filtersByPartialSelection() {
        #expect(ExportTagSelection(selected: ["Focus"], tagNames: ["Focus", "Focus", "Sleep"]).filter == ["Focus"])
    }

    // MARK: Exported moments

    @MainActor
    @Test("Untagged moments are exported when every tag is selected and a name exists twice")
    func exportsUntaggedMomentsWithDuplicateNames() {
        let entry = DailyEntry(date: .now, logEntries: [
            DailyLogEntry(timestamp: .now, log: "Tagged", score: 1, tagsRaw: "Focus"),
            DailyLogEntry(timestamp: .now, log: "Untagged", score: 0),
        ])
        let selection = ExportTagSelection(selected: ["Focus"], tagNames: ["Focus", "Focus"])

        let payload = ExportPayloadMapper.exportPayload(from: [entry], kpiTemplates: [], tags: selection.filter)

        #expect(Set(payload.entries[0].logEntries.map(\.log)) == ["Tagged", "Untagged"])
    }
}
