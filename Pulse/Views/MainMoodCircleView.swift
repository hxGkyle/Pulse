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

    @State private var selectedCategory: MoodCategory?
    @State private var showSubMenu = false
    @State private var showNoteSheet = false
    @State private var noteText = ""
    @State private var pendingSubcategory: String?
    @State private var toastMessage: String?
    @State private var showToast = false

    private let categories = MoodCategory.all

    var body: some View {
        ZStack {
            VStack(spacing: 28) {
                Text("今天的心情是？")
                    .font(.system(size: 24, weight: .bold))
                    .padding(.top, 40)

                Text("轻触两下即可完成记录")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.secondary)

                Spacer()

                WheelMenu(categories: categories, selected: selectedCategory?.id) { category in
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
                    onTap: { mood in handleSubSelection(mood, withNote: nil) },
                    onLongPress: { mood in prepareNote(for: mood) }
                )
                .transition(.scale(scale: 0.88).combined(with: .opacity))
                .zIndex(2)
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
        .sheet(isPresented: $showNoteSheet, onDismiss: resetPendingNote) {
            NoteInputSheet(
                categoryTitle: selectedCategory?.title ?? "",
                subcategory: pendingSubcategory ?? "",
                note: $noteText,
                onSave: {
                    guard let mood = pendingSubcategory else {
                        showNoteSheet = false
                        return
                    }
                    let note = noteText.trimmingCharacters(in: .whitespacesAndNewlines)
                    handleSubSelection(mood, withNote: note.isEmpty ? nil : note)
                    showNoteSheet = false
                },
                onCancel: {
                    showNoteSheet = false
                }
            )
            .presentationDetents([.fraction(0.35)])
            .presentationDragIndicator(.visible)
        }
    }
}

private extension MainMoodCircleView {
    func handleCategorySelection(_ category: MoodCategory) {
#if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
#endif
        selectedCategory = category
        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
            showSubMenu = true
        }
    }

    func handleSubSelection(_ mood: String, withNote note: String?) {
        guard let category = selectedCategory else { return }
        pendingSubcategory = mood

        let record = MoodRecord(context: viewContext)
        record.id = UUID()
        record.timestamp = Date()
        record.category = category.id.rawValue
        record.subcategory = mood
        record.note = note

        do {
            try viewContext.save()
            triggerSuccessFeedback()
            showRecordToast(for: category, sub: mood)
        } catch {
            print("Failed to save record: \(error.localizedDescription)")
        }

        resetPendingNote()
        dismissSubMenu()
    }

    func prepareNote(for mood: String) {
        pendingSubcategory = mood
        noteText = ""
        showNoteSheet = true
    }

    func dismissSubMenu() {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.9)) {
            showSubMenu = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            if !showSubMenu {
                selectedCategory = nil
            }
        }
    }

    func resetPendingNote() {
        pendingSubcategory = nil
        noteText = ""
    }

    func showRecordToast(for category: MoodCategory, sub mood: String) {
        toastMessage = "\(category.title) · \(mood) 记录成功 ✓"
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
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
#endif
    }
}

private struct NoteInputSheet: View {
    let categoryTitle: String
    let subcategory: String
    @Binding var note: String
    let onSave: () -> Void
    let onCancel: () -> Void

    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("\(categoryTitle) · \(subcategory)")
                        .font(.system(size: 18, weight: .semibold))
                    Text("写下想记住的瞬间（可选）")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button("取消", action: onCancel)
                    .font(.system(size: 15, weight: .semibold))
            }

            TextField("备注，不超过 50 字", text: $note, axis: .vertical)
                .focused($isFocused)
                .lineLimit(1...2)
                .padding(12)
                .background(Color.pulseSecondaryBackground, in: RoundedRectangle(cornerRadius: 14))

            HStack {
                Spacer()
                Button {
                    onSave()
                } label: {
                    Text("保存记录")
                        .font(.system(size: 16, weight: .bold))
                        .padding(.vertical, 10)
                        .padding(.horizontal, 28)
                        .background(Color.accentColor, in: Capsule())
                        .foregroundStyle(.white)
                }
            }
        }
        .padding(20)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                isFocused = true
            }
        }
    }

}
