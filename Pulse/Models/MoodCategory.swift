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
    var subcategories: [MoodSubcategory]

    var color: Color {
        ThemeManager.getColor(for: id)
    }

    mutating func addDetail(_ detail: String, toSubcategoryNamed name: String) {
        guard !detail.isEmpty else { return }
        guard let index = subcategories.firstIndex(where: { $0.title == name }) else { return }
        if !subcategories[index].details.contains(detail) {
            subcategories[index].details.append(detail)
        }
    }
}

struct MoodSubcategory: Identifiable {
    let id = UUID()
    let title: String
    var details: [String]
}

extension MoodCategory {
    static let all: [MoodCategory] = [
        MoodCategory(
            id: .happy,
            title: "Happiness",
            iconName: "sun.max.fill",
            subcategories: [
                MoodSubcategory(title: "Joyful", details: ["Delighted", "Ecstatic", "Cheerful"]),
                MoodSubcategory(title: "Relaxed", details: ["Calm", "Peaceful", "Content"]),
                MoodSubcategory(title: "Satisfied", details: ["Accomplished", "Grateful", "Fulfilled"]),
                MoodSubcategory(title: "Confident", details: ["Proud", "Optimistic", "Motivated"])
            ]
        ),
        MoodCategory(
            id: .anxious,
            title: "Anxiety",
            iconName: "exclamationmark.triangle.fill",
            subcategories: [
                MoodSubcategory(title: "Exam Anxiety", details: ["Fear of failure", "Time pressure", "Perfectionism"]),
                MoodSubcategory(title: "Social Anxiety", details: ["Self-conscious", "Afraid of judgment", "Awkward"]),
                MoodSubcategory(title: "Future Uncertainty", details: ["Worry", "Doubt", "Overthinking"]),
                MoodSubcategory(title: "Procrastination Guilt", details: ["Avoidance", "Frustration", "Regret"])
            ]
        ),
        MoodCategory(
            id: .tired,
            title: "Tiredness",
            iconName: "moon.zzz.fill",
            subcategories: [
                MoodSubcategory(title: "Physically Exhausted", details: ["Lack of sleep", "Overworked", "Low energy"]),
                MoodSubcategory(title: "Mentally Drained", details: ["Information overload", "Decision fatigue", "Stress"]),
                MoodSubcategory(title: "Insomnia", details: ["Restless", "Overthinking", "Late-night screen time"]),
                MoodSubcategory(title: "Burned Out", details: ["Cynical", "Demotivated", "Detached"])
            ]
        ),
        MoodCategory(
            id: .empty,
            title: "Emptiness",
            iconName: "aqi.medium",
            subcategories: [
                MoodSubcategory(title: "Bored", details: ["Unstimulated", "Repeating routines", "Seeking novelty"]),
                MoodSubcategory(title: "Unmotivated", details: ["No goal", "Disconnection", "Hopeless"]),
                MoodSubcategory(title: "Emotionally Numb", details: ["Indifferent", "Flat", "Dissociated"]),
                MoodSubcategory(title: "Spiritless", details: ["Aimless", "Lost", "Tired of trying"])
            ]
        ),
        MoodCategory(
            id: .angry,
            title: "Anger",
            iconName: "flame.fill",
            subcategories: [
                MoodSubcategory(title: "Impatient", details: ["Irritated", "Restless", "Snappy"]),
                MoodSubcategory(title: "Outburst", details: ["Furious", "Explosive", "Rage"]),
                MoodSubcategory(title: "Wronged", details: ["Misunderstood", "Unfairly treated", "Resentful"]),
                MoodSubcategory(title: "Frustrated", details: ["Blocked", "Powerless", "Tense"])
            ]
        )
    ]
}
