//
//  MainMoodCircleView.swift
//  Pulse
//
//  Created by Kyle Gao on 10/26/25.
//

import SwiftUI
import CoreData
#if canImport(UIKit)
import UIKit
#endif

struct MainMoodCircleView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var categoryStore: MoodCategoryStore

    @State private var selectedCategoryKey: MoodCategory.Key?
    @State private var showSubMenu = false
    @State private var activeSubcategoryTitle: String?
    @State private var showDetailSheet = false
    @State private var noteText = ""
    @State private var toastMessage: String?
    @State private var showToast = false

    var body: some View {
        ZStack {
            VStack(spacing: 28) {
                Text("How do you feel today?")
                    .font(.system(size: 24, weight: .bold))
                    .padding(.top, 40)

                Text("Two taps to capture a moment")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.secondary)

                Spacer()

                WheelMenu(categories: categoryStore.categories, selected: selectedCategoryKey) { category in
                    handleCategorySelection(category)
                }
                .frame(maxWidth: 360, maxHeight: 360)

                Spacer()
            }
            .padding(.horizontal, 24)

            if showSubMenu, let category = selectedCategory {
                SubMoodView(
                    category: category,
                    onDismiss: dismissSubMenu,
                    onTap: { subcategory in handleQuickLog(subcategory) },
                    onLongPress: { subcategory in presentDetailSheet(for: subcategory) }
                )
                .transition(.scale(scale: 0.88).combined(with: .opacity))
                .zIndex(2)
            }

            if showDetailSheet, let category = selectedCategory, let subcategory = activeSubcategory {
                ZStack {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                        .onTapGesture { dismissDetailSheet() }

                    SubMoodDetailSheet(
                        categoryTitle: category.title,
                        subcategory: subcategory,
                        note: $noteText,
                        onDismiss: { dismissDetailSheet() },
                        onSelectDetail: { detail in handleDetailSelection(detail) },
                        onCreateDetail: { newDetail in handleCustomDetail(newDetail) },
                        onLogLevelTwo: { handleSubSelection(subcategory.title, detail: nil, note: noteText) }
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(4)
            }

            if showToast, let toastMessage {
                VStack {
                    Spacer()
                    ToastView(message: toastMessage)
                        .padding(.bottom, 86)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(3)
            }
        }
        .background(Color.pulseGroupedBackground.ignoresSafeArea())
    }
}

private extension MainMoodCircleView {
    var selectedCategory: MoodCategory? {
        guard let key = selectedCategoryKey else { return nil }
        return categoryStore.category(for: key)
    }

    var activeSubcategory: MoodSubcategory? {
        guard let title = activeSubcategoryTitle else { return nil }
        return selectedCategory?.subcategories.first(where: { $0.title == title })
    }

    func handleCategorySelection(_ category: MoodCategory) {
#if canImport(UIKit)
        HapticFeedbackManager.shared.lightImpact()
#endif
        selectedCategoryKey = category.id
        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
            showSubMenu = true
        }
    }

    func handleQuickLog(_ subcategory: MoodSubcategory) {
        handleSubSelection(subcategory.title, detail: nil, note: nil)
    }

    func handleDetailSelection(_ detail: String) {
        guard let subcategory = activeSubcategory else { return }
        handleSubSelection(subcategory.title, detail: detail, note: noteText)
    }

    func handleCustomDetail(_ detail: String) {
        let trimmed = detail.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let subcategory = activeSubcategory,
              let category = selectedCategory else { return }

        categoryStore.addCustomDetail(trimmed, to: category.id, subcategoryTitle: subcategory.title)
        handleSubSelection(subcategory.title, detail: trimmed, note: noteText)
    }

    func presentDetailSheet(for subcategory: MoodSubcategory) {
#if canImport(UIKit)
        HapticFeedbackManager.shared.lightImpact()
#endif
        activeSubcategoryTitle = subcategory.title
        noteText = ""
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            showDetailSheet = true
        }
    }

    func handleSubSelection(_ subcategory: String, detail: String?, note: String?) {
        guard let category = selectedCategory else { return }

        let record = MoodRecord(context: viewContext)
        record.id = UUID()
        record.timestamp = Date()
        record.category = category.id.rawValue
        record.subcategory = subcategory
        record.detail = detail
        let trimmedNote = note?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        record.note = trimmedNote.isEmpty ? nil : trimmedNote

        do {
            try viewContext.save()
            triggerSuccessFeedback()
            showRecordToast(for: category, sub: subcategory, detail: detail)
        } catch {
            print("Failed to save record: \(error.localizedDescription)")
        }

        resetEntryState()
        if showDetailSheet {
            dismissDetailSheet()
        }
        dismissSubMenu()
    }

    func dismissSubMenu() {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.9)) {
            showSubMenu = false
            showDetailSheet = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            if !showSubMenu {
                selectedCategoryKey = nil
                if !showDetailSheet {
                    activeSubcategoryTitle = nil
                }
            }
        }
    }

    func dismissDetailSheet() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
            showDetailSheet = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            if !showDetailSheet {
                activeSubcategoryTitle = nil
                noteText = ""
            }
        }
    }

    func resetEntryState() {
        noteText = ""
    }

    func showRecordToast(for category: MoodCategory, sub subcategory: String, detail: String?) {
        if let detail {
            toastMessage = "Saved: \(category.title) - \(subcategory) - \(detail)"
        } else {
            toastMessage = "Saved: \(category.title) - \(subcategory)"
        }
        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
            showToast = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeOut) {
                showToast = false
            }
        }
    }

    func triggerSuccessFeedback() {
#if canImport(UIKit)
        HapticFeedbackManager.shared.success()
#endif
    }
}

private struct SubMoodDetailSheet: View {
    let categoryTitle: String
    let subcategory: MoodSubcategory
    @Binding var note: String
    let onDismiss: () -> Void
    let onSelectDetail: (String) -> Void
    let onCreateDetail: (String) -> Void
    let onLogLevelTwo: () -> Void

    @FocusState private var isNoteFocused: Bool
    @FocusState private var isNewDetailFocused: Bool
    @State private var showingNewDetailField = false
    @State private var newDetailText = ""

    var body: some View {
        VStack(spacing: 20) {
            Capsule()
                .fill(Color.white.opacity(0.4))
                .frame(width: 46, height: 5)
                .padding(.top, 8)

            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text(categoryTitle)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.secondary)
                    Text(subcategory.title)
                        .font(.system(size: 22, weight: .bold))
                }
                Spacer()
                Button("Close") { onDismiss() }
                    .font(.system(size: 15, weight: .semibold))
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Optional note")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.secondary)

                TextField("Write a quick reflection", text: $note, axis: .vertical)
                    .focused($isNoteFocused)
                    .lineLimit(1...2)
                    .padding(12)
                    .background(Color.pulseSecondaryBackground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }

            PrimaryActionRow(
                title: "Log \(subcategory.title)",
                systemImage: "checkmark.circle.fill",
                onTap: logLevelTwo
            )

            VStack(alignment: .leading, spacing: 12) {
                Text("Level 3 details")
                    .font(.system(size: 15, weight: .semibold))

                ForEach(subcategory.details, id: \.self) { detail in
                    DetailRow(text: detail, onTap: { onSelectDetail(detail) })
                }

                if showingNewDetailField {
                    VStack(spacing: 10) {
                        TextField("New Level 3 emotion", text: $newDetailText)
                            .textFieldStyle(.roundedBorder)
                            .padding(.horizontal, 4)
                            .focused($isNewDetailFocused)

                        HStack {
                            Button("Cancel") {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    showingNewDetailField = false
                                    newDetailText = ""
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                    isNoteFocused = true
                                }
                            }
                            .font(.system(size: 14, weight: .semibold))

                            Spacer()

                            Button {
                                let trimmed = newDetailText.trimmingCharacters(in: .whitespacesAndNewlines)
                                guard !trimmed.isEmpty else { return }
                                onCreateDetail(trimmed)
                                newDetailText = ""
                                showingNewDetailField = false
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                    isNoteFocused = true
                                }
                            } label: {
                                Label("Save & Log", systemImage: "arrow.down.circle.fill")
                                    .font(.system(size: 15, weight: .semibold))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16)
                    .background(Color.pulseSecondaryBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }

                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        showingNewDetailField.toggle()
                    }
                    if showingNewDetailField {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            isNoteFocused = false
                            isNewDetailFocused = true
                        }
                    } else {
                        isNewDetailFocused = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            isNoteFocused = true
                        }
                    }
                } label: {
                    Label("Add Custom Emotion", systemImage: "plus.circle.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.pulseSecondaryBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 28)
        .padding(.top, 12)
        .frame(maxWidth: .infinity)
        .background(Color.pulseGroupedBackground, in: RoundedRectangle(cornerRadius: 32, style: .continuous))
        .padding(.horizontal, 16)
        .padding(.bottom, 24)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                isNoteFocused = true
            }
        }
    }

    private func logLevelTwo() {
        onLogLevelTwo()
    }

    private struct PrimaryActionRow: View {
        let title: String
        let systemImage: String
        let onTap: () -> Void

        var body: some View {
            Button(action: onTap) {
                HStack {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.primary)
                    Spacer()
                    Image(systemName: systemImage)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.accentColor)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 16)
                .frame(maxWidth: .infinity)
                .background(Color.pulseSecondaryBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
        }
    }

    private struct DetailRow: View {
        let text: String
        let onTap: () -> Void

        var body: some View {
            Button(action: onTap) {
                HStack {
                    Text(text)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.primary)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity)
                .background(Color.pulseSecondaryBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
        }
    }
}
