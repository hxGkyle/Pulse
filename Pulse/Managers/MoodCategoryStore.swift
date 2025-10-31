//
//  MoodCategoryStore.swift
//  Pulse
//
//  Created by Kyle Gao on 10/27/25.
//

import Foundation
import Combine

final class MoodCategoryStore: ObservableObject {
    typealias CustomDetailMap = [String: [String: [String]]]

    @Published private(set) var categories: [MoodCategory]

    private let storageKey = "pulse.customEmotionDetails"
    private var customDetails: CustomDetailMap = [:]

    init() {
        categories = MoodCategory.all
        loadCustomDetails()
    }

    func category(for key: MoodCategory.Key) -> MoodCategory? {
        categories.first { $0.id == key }
    }

    func addCustomDetail(_ detail: String, to category: MoodCategory.Key, subcategoryTitle: String) {
        let trimmed = detail.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        guard let categoryIndex = categories.firstIndex(where: { $0.id == category }) else { return }

        var subcategoryMap = customDetails[category.rawValue] ?? [:]
        var storedDetails = subcategoryMap[subcategoryTitle] ?? []
        guard !storedDetails.contains(trimmed) else { return }

        storedDetails.append(trimmed)
        subcategoryMap[subcategoryTitle] = storedDetails
        customDetails[category.rawValue] = subcategoryMap

        objectWillChange.send()
        categories[categoryIndex].addDetail(trimmed, toSubcategoryNamed: subcategoryTitle)
        saveCustomDetails()
    }
}

private extension MoodCategoryStore {
    func loadCustomDetails() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return }
        let decoder = JSONDecoder()
        guard let decoded = try? decoder.decode(CustomDetailMap.self, from: data) else { return }
        customDetails = decoded

        for (categoryKey, subcategoryMap) in decoded {
            guard let key = MoodCategory.Key(rawValue: categoryKey),
                  let categoryIndex = categories.firstIndex(where: { $0.id == key }) else { continue }

            for (subcategoryTitle, details) in subcategoryMap {
                for detail in details {
                    categories[categoryIndex].addDetail(detail, toSubcategoryNamed: subcategoryTitle)
                }
            }
        }
    }

    func saveCustomDetails() {
        let encoder = JSONEncoder()
        guard let data = try? encoder.encode(customDetails) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}
