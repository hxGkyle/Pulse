//
//  SubMoodView.swift
//  Pulse
//
//  Created by Kyle Gao on 10/26/25.
//

import SwiftUI

struct SubMoodView: View {
    let category: MoodCategory
    let onDismiss: () -> Void
    let onTap: (String) -> Void
    let onLongPress: (String) -> Void

    @State private var animateIn = false

    var body: some View {
        GeometryReader { proxy in
            let minSide = min(proxy.size.width, proxy.size.height)

            ZStack {
                Color.black.opacity(animateIn ? 0.35 : 0)
                    .ignoresSafeArea()
                    .onTapGesture(perform: onDismiss)

                VStack(spacing: 24) {
                    Text(category.title)
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(.white)

                    Text("选择具体感受（长按可添加备注）")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.85))

                    SubWheelMenu(category: category, onTap: onTap, onLongPress: onLongPress)
                        .frame(width: minSide * 0.92, height: minSide * 0.92)
                        .shadow(color: category.color.opacity(0.4), radius: 18, x: 0, y: 12)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 32)
                .background(
                    Circle()
                        .fill(category.color.opacity(0.2))
                        .scaleEffect(1.25)
                        .blur(radius: 80)
                )
                .opacity(animateIn ? 1 : 0)
                .scaleEffect(animateIn ? 1 : 0.9)
            }
            .onAppear {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                    animateIn = true
                }
            }
            .onChange(of: category.id) { _ in
                animateIn = false
                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                    animateIn = true
                }
            }
        }
    }
}
