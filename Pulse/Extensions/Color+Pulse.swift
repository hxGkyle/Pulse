//
//  Color+Pulse.swift
//  Pulse
//
//  Created by Kyle Gao on 10/26/25.
//

import SwiftUI

extension Color {
    static var pulseGroupedBackground: Color {
#if canImport(UIKit)
        Color(uiColor: .systemGroupedBackground)
#else
        Color(.sRGB, red: 0.95, green: 0.95, blue: 0.97, opacity: 1)
#endif
    }

    static var pulseSecondaryBackground: Color {
#if canImport(UIKit)
        Color(uiColor: .secondarySystemBackground)
#else
        Color(.sRGB, red: 0.88, green: 0.88, blue: 0.92, opacity: 1)
#endif
    }

    static var pulseTertiaryBackground: Color {
#if canImport(UIKit)
        Color(uiColor: .tertiarySystemBackground)
#else
        Color(.sRGB, red: 0.82, green: 0.82, blue: 0.88, opacity: 1)
#endif
    }
}
