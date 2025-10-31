//
//  SubWheelMenu.swift
//  Pulse
//
//  Created by Kyle Gao on 10/26/25.
//

import SwiftUI

struct SubWheelMenu: View {
    let category: MoodCategory
    let onTap: (MoodSubcategory) -> Void
    let onLongPress: (MoodSubcategory) -> Void

    var body: some View {
        GeometryReader { proxy in
            let minSide = min(proxy.size.width, proxy.size.height)
            let anglePerSlice = 360.0 / Double(category.subcategories.count)
            let outerRadius = minSide / 2
            let innerRadius = outerRadius * 0.65

            ZStack {
                ForEach(Array(category.subcategories.enumerated()), id: \.element.id) { index, subcategory in
                    let startAngle = Angle(degrees: -90 + anglePerSlice * Double(index))
                    let endAngle = Angle(degrees: -90 + anglePerSlice * Double(index + 1))

                    SubWheelSlice(
                        subcategory: subcategory,
                        iconName: category.iconName,
                        startAngle: startAngle,
                        endAngle: endAngle,
                        outerRadius: outerRadius,
                        innerRadius: innerRadius,
                        color: category.color.opacity(0.92),
                        onTap: { onTap(subcategory) },
                        onLongPress: { onLongPress(subcategory) }
                    )
                }
            }
            .frame(width: minSide, height: minSide)
        }
    }
}

private struct SubWheelSlice: View {
    let subcategory: MoodSubcategory
    let iconName: String
    let startAngle: Angle
    let endAngle: Angle
    let outerRadius: CGFloat
    let innerRadius: CGFloat
    let color: Color
    let onTap: () -> Void
    let onLongPress: () -> Void

    @State private var isPressing = false

    var body: some View {
        ZStack {
            RingSliceShape(startAngle: startAngle, endAngle: endAngle, innerRadiusRatio: innerRadius / outerRadius)
                .fill(color.gradient)
                .overlay(
                    RingSliceShape(startAngle: startAngle, endAngle: endAngle, innerRadiusRatio: innerRadius / outerRadius)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
                .scaleEffect(isPressing ? 1.03 : 1)

            contentLabel
        }
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isPressing)
        .contentShape(RingSliceShape(startAngle: startAngle, endAngle: endAngle, innerRadiusRatio: innerRadius / outerRadius))
        .onTapGesture {
            guard !isPressing else { return }
            onTap()
        }
        .onLongPressGesture(minimumDuration: 0.45, perform: {
            isPressing = false
            onLongPress()
        }, onPressingChanged: { pressing in
            isPressing = pressing
        })
    }

    private var contentLabel: some View {
        GeometryReader { proxy in
            let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)
            let radius = (outerRadius + innerRadius) / 2
            let angle = (startAngle.degrees + endAngle.degrees) / 2
            let radians = CGFloat(angle * .pi / 180)
            let position = CGPoint(
                x: center.x + radius * cos(radians),
                y: center.y + radius * sin(radians)
            )

            VStack(spacing: 4) {
                Image(systemName: iconName)
                    .font(.system(size: 18, weight: .medium))
                Text(subcategory.title)
                    .font(.system(size: 14, weight: .semibold))
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(Color.white)
            .lineLimit(2)
            .minimumScaleFactor(0.8)
            .position(position)
        }
    }
}

struct RingSliceShape: Shape {
    let startAngle: Angle
    let endAngle: Angle
    /// Ratio relative to outer radius (0 < ratio < 1)
    let innerRadiusRatio: CGFloat

    func path(in rect: CGRect) -> Path {
        Path { path in
            let center = CGPoint(x: rect.midX, y: rect.midY)
            let outerRadius = min(rect.width, rect.height) / 2
            let innerRadius = outerRadius * innerRadiusRatio

            path.addArc(
                center: center,
                radius: outerRadius,
                startAngle: startAngle,
                endAngle: endAngle,
                clockwise: false
            )

            path.addArc(
                center: center,
                radius: innerRadius,
                startAngle: endAngle,
                endAngle: startAngle,
                clockwise: true
            )

            path.closeSubpath()
        }
    }
}
