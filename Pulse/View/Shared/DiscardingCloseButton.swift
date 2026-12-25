//
//  DiscardingCloseButton.swift
//  Pulse
//
//  Created by Marcus Raitner on 25.12.26.
//

import SwiftUI

/// Close button for sheets with editable content: closes at once if nothing changed,
/// otherwise asks before the input is lost.
struct DiscardingCloseButton: View {
    let hasChanges: Bool
    let onClose: () -> Void

    @State private var isPresentingConfirm = false

    var body: some View {
        Button(role: .close) {
            if hasChanges {
                isPresentingConfirm = true
            } else {
                onClose()
            }
        }
        .confirmationDialog("Discard your changes?",
                            isPresented: $isPresentingConfirm,
                            titleVisibility: .visible) {
            Button("Discard", role: .destructive, action: onClose)
        }
    }
}
