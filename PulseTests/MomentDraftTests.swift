//
//  MomentDraftTests.swift
//  PulseTests
//
//  Created by Marcus Raitner on 25.12.26.
//

internal import Foundation
import Testing
@testable import Pulse

@Suite("Unsaved changes") @MainActor
struct UnsavedChangesTests {

    private let entry = DailyLogEntry(
        timestamp: Date(timeIntervalSince1970: 1_700_000_000), log: "Coffee", score: 1,
        latitude: 48.1, longitude: 11.6, address: "Munich", tagsRaw: "Focus,Family")

    @Test("An untouched moment has no changes, whatever the order of its tags")
    func untouchedMoment() {
        let draft = MomentDraft(
            log: "Coffee", score: 1, tags: ["Family", "Focus"], timestamp: entry.timestamp,
            location: MomentLocation(latitude: 48.1, longitude: 11.6, address: "Munich"))
        #expect(draft == MomentDraft(entry))
    }

    @Test("Every editable field counts as a change", arguments: [
        { $0.log = "Tea" },
        { $0.score = -1 },
        { $0.tags.remove("Focus") },
        { $0.timestamp += 60 },
        { $0.location = nil },
    ] as [@Sendable (inout MomentDraft) -> Void])
    func editedMoment(edit: @Sendable (inout MomentDraft) -> Void) {
        var draft = MomentDraft(entry)
        edit(&draft)
        #expect(draft != MomentDraft(entry))
    }

    @Test("Metrics count as changed only if saving would alter them")
    func metrics() {
        let sleep = UUID(), sport = UUID()
        let stored = [sleep: 7]
        #expect(!ReflectionSession.hasMetricChanges(entered: [sleep: "7"], stored: stored))
        #expect(!ReflectionSession.hasMetricChanges(entered: [sleep: "7", sport: ""], stored: stored))
        #expect(ReflectionSession.hasMetricChanges(entered: [sleep: "8"], stored: stored))
        #expect(ReflectionSession.hasMetricChanges(entered: [sleep: ""], stored: stored))
        #expect(ReflectionSession.hasMetricChanges(entered: [sleep: "7", sport: "30"], stored: stored))
    }
}
