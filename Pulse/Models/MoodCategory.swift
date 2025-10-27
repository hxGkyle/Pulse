//
//  MoodCategory.swift
//  Pulse
//
//  Created by Kyle Gao on 10/26/25.
//

import SwiftUI

struct MoodCategory: Identifiable {
    enum Key: String, CaseIterable {
        case happy
        case anxious
        case tired
        case empty
        case angry
    }

    let id: Key
    let title: String
    let iconName: String
    let submoods: [String]

    var color: Color {
        ThemeManager.getColor(for: id)
    }
}

extension MoodCategory {
    static let all: [MoodCategory] = [
        MoodCategory(
            id: .happy,
            title: "开心",
            iconName: "sun.max.fill",
            submoods: ["兴奋", "轻松", "满足", "自信"]
        ),
        MoodCategory(
            id: .anxious,
            title: "焦虑",
            iconName: "exclamationmark.triangle.fill",
            submoods: ["考试焦虑", "社交焦虑", "未来不安", "拖延内疚"]
        ),
        MoodCategory(
            id: .tired,
            title: "疲惫",
            iconName: "moon.zzz.fill",
            submoods: ["身体累", "精神枯竭", "失眠困扰", "过度消耗"]
        ),
        MoodCategory(
            id: .empty,
            title: "空虚",
            iconName: "aqi.medium",
            submoods: ["无聊", "缺乏动力", "心如止水", "情绪麻木"]
        ),
        MoodCategory(
            id: .angry,
            title: "愤怒",
            iconName: "flame.fill",
            submoods: ["不耐烦", "生气爆发", "委屈", "烦躁"]
        )
    ]
}
