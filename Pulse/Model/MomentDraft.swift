//
//  MomentDraft.swift
//  Pulse
//
//  Created by Marcus Raitner on 25.12.26.
//

import Foundation

/// The editable content of a moment, used to tell whether closing the sheet would lose input.
nonisolated struct MomentDraft: Equatable {
    var log: String
    var score: Int
    var tags: Set<String>
    var timestamp: Date
    var location: MomentLocation?
}

extension MomentDraft {
    @MainActor init(_ entry: DailyLogEntry) {
        self.init(log: entry.log, score: entry.score, tags: Set(entry.tags),
                  timestamp: entry.timestamp, location: entry.location)
    }
}
