//
//  ThemeManager.swift
//  Pulse
//
//  Created by Kyle Gao on 10/26/25.
//

import SwiftUI

struct ThemeManager {
    static func getColor(for category: MoodCategory.Key) -> Color {
        switch category {
        case .happy:
            return Color(red: 0.99, green: 0.84, blue: 0.30)
        case .anxious:
            return Color(red: 0.99, green: 0.65, blue: 0.26)
        case .tired:
            return Color(red: 0.33, green: 0.52, blue: 0.73)
        case .empty:
            return Color(red: 0.57, green: 0.47, blue: 0.84)
        case .angry:
            return Color(red: 0.90, green: 0.29, blue: 0.24)
        }
    }
}
