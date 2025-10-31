//
//  WheelMenu.swift
//  Pulse
//
//  Created by Kyle Gao on 10/26/25.
//

import SwiftUI

struct WheelMenu: View {
    let categories: [MoodCategory]
    let selected: MoodCategory.Key?
    let onSelect: (MoodCategory) -> Void

    var body: some View {
        GeometryReader { proxy in
            let minSide = min(proxy.size.width, proxy.size.height)
            let diameter = minSide * 0.92
            let anglePerSlice = 360.0 / Double(categories.count)
            ZStack {
                ForEach(Array(categories.enumerated()), id: \.element.id) { index, category in
                    let startAngle = Angle(degrees: -90 + anglePerSlice * Double(index))
                    let endAngle = Angle(degrees: -90 + anglePerSlice * Double(index + 1))
                    let isSelected = selected == category.id
                    WheelSliceButton(
                        category: category,
                        startAngle: startAngle,
                        endAngle: endAngle,
                        diameter: diameter,
                        isSelected: isSelected,
                        action: { onSelect(category) }
                    )
                }
            }
            .frame(width: diameter, height: diameter)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
    }
}

private struct WheelSliceButton: View {
    let category: MoodCategory
    let startAngle: Angle
    let endAngle: Angle
    let diameter: CGFloat
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            let radius = diameter / 2
            let midAngleDegrees = (startAngle.degrees + endAngle.degrees) / 2
            let midAngleRadians = CGFloat(midAngleDegrees * .pi / 180)
            let textRadius = radius * 0.65

            ZStack {
                WheelSliceShape(startAngle: startAngle, endAngle: endAngle)
                    .fill(category.color.gradient)
                    .overlay(
                        WheelSliceShape(startAngle: startAngle, endAngle: endAngle)
                            .stroke(Color.white.opacity(0.15), lineWidth: 1)
                    )

                VStack(spacing: 6) {
                    Image(systemName: category.iconName)
                        .font(.system(size: 24, weight: .semibold))
                    Text(category.title)
                        .font(.system(size: 16, weight: .medium))
                }
                .foregroundStyle(Color.white)
                .position(
                    x: radius + textRadius * cos(midAngleRadians),
                    y: radius + textRadius * sin(midAngleRadians)
                )
            }
            .frame(width: diameter, height: diameter)
            .scaleEffect(isSelected ? 1.05 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        }
        .buttonStyle(.plain)
    }
}

struct WheelSliceShape: Shape {
    let startAngle: Angle
    let endAngle: Angle

    func path(in rect: CGRect) -> Path {
        Path { path in
            let center = CGPoint(x: rect.midX, y: rect.midY)
            let radius = min(rect.width, rect.height) / 2

            path.move(to: center)
            path.addArc(
                center: center,
                radius: radius,
                startAngle: startAngle,
                endAngle: endAngle,
                clockwise: false
            )
            path.closeSubpath()
        }
    }
}
