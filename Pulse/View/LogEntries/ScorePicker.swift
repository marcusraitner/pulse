//
//  ScorePicker.swift
//  Pulse
//
//  Created by Marcus Raitner on 25.12.26.
//

import SwiftUI

/// The whole score scale (−2 to +2) as a row of circles, so any score is one tap away.
struct ScorePicker: View {
    @Binding var score: Int

    @Environment(\.self) private var env
    @AppStorage(AppStorageKeys.theme) private var themeName: String = "traffic"

    var body: some View {
        HStack(spacing: 8) {
            ForEach(-2...2, id: \.self) { value in
                Button {
                    score = value
                } label: {
                    circle(for: value)
                }
                .buttonStyle(.plain)
                .accessibilityHint("Capture your mood on a scale from -2 (bad) to 2 (good)")
                .accessibilityAddTraits(value == score ? .isSelected : [])
                .frame(maxWidth: .infinity)
            }
        }
        .sensoryFeedback(.selection, trigger: score)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("How are you feeling?")
    }

    private func circle(for value: Int) -> some View {
        let color = Theme.named(themeName).color(for: value)
        let isSelected = value == score

        return Text(value, format: .number.sign(strategy: .always(includingZero: false)))
            .font(.title3.bold())
            // the circles cannot grow with the text: all five have to fit into one row
            .lineLimit(1)
            .minimumScaleFactor(0.4)
            .padding(8)
            .foregroundStyle(isSelected ? color.contrastingTextColor(in: env) : .primary)
            .frame(width: 50, height: 50)
            .background(isSelected ? color : color.opacity(0.2), in: Circle())
            .overlay(Circle().strokeBorder(color, lineWidth: 3))
            .contentShape(Circle())
    }
}

#Preview {
    @Previewable @State var score = 0
    ScorePicker(score: $score)
        .padding()
        .preferredColorScheme(.dark)
}
