//
//  CustomEmotionsView.swift
//  Pulse
//
//  Created by Kyle Gao on 10/27/25.
//

import SwiftUI

struct CustomEmotionsView: View {
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "sparkles.rectangle.stack")
                .font(.system(size: 54, weight: .medium))
                .foregroundStyle(Color.accentColor)

            Text("My Emotions")
                .font(.system(size: 26, weight: .bold))

            Text("Personalize your emotion wheel by adding feelings that matter to you. This area is reserved for upcoming customization tools.")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 420)

            Button {
                // Placeholder action
            } label: {
                Label("Add Custom Emotion", systemImage: "plus.circle.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .padding(.vertical, 12)
                    .padding(.horizontal, 20)
                    .background(Color.accentColor.opacity(0.15), in: Capsule())
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color.accentColor)

            Spacer()
        }
        .padding(.top, 80)
        .padding(.horizontal, 24)
        .background(Color.pulseGroupedBackground.ignoresSafeArea())
    }
}

#Preview {
    CustomEmotionsView()
}
