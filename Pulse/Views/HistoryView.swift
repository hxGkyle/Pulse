//
//  HistoryView.swift
//  Pulse
//
//  Created by Kyle Gao on 10/26/25.
//

import SwiftUI
import CoreData

struct HistoryView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \MoodRecord.timestamp, ascending: false)],
        animation: .easeInOut
    )
    private var records: FetchedResults<MoodRecord>

    @State private var expandedRecords: Set<NSManagedObjectID> = []

    var body: some View {
        Group {
            if records.isEmpty {
                EmptyHistoryView()
            } else {
                List {
                    ForEach(records) { record in
                        HistoryRow(
                            record: record,
                            isExpanded: expandedRecords.contains(record.objectID)
                        )
                        .listRowBackground(Color.pulseSecondaryBackground)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            toggleExpansion(for: record)
                        }
                    }
                    .onDelete(perform: deleteRecords)
                }
                #if os(iOS)
                .listStyle(.insetGrouped)
                #else
                .listStyle(.inset)
                #endif
            }
        }
        .navigationTitle("History")
    }
}

private extension HistoryView {
    func toggleExpansion(for record: MoodRecord) {
        let id = record.objectID
        if expandedRecords.contains(id) {
            expandedRecords.remove(id)
        } else {
            expandedRecords.insert(id)
        }
    }

    func deleteRecords(at offsets: IndexSet) {
        offsets.map { records[$0] }.forEach(viewContext.delete)
        do {
            try viewContext.save()
        } catch {
            print("Delete error: \(error.localizedDescription)")
        }
    }
}

private struct HistoryRow: View {
    let record: MoodRecord
    let isExpanded: Bool

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 16) {
                Circle()
                    .fill(ThemeManager.getColor(for: record.categoryKey))
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: MoodCategory.all.first(where: { $0.id == record.categoryKey })?.iconName ?? "heart.fill")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(.white)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(record.subcategory)
                        .font(.system(size: 17, weight: .semibold))
                    if let detail = record.detail, !detail.isEmpty {
                        Text(detail)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                    Text(dateFormatter.string(from: record.timestamp))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.down")
                    .font(.system(size: 14, weight: .bold))
                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
                    .foregroundStyle(.secondary)
                    .animation(.easeInOut(duration: 0.2), value: isExpanded)
            }

            if isExpanded, let note = record.note, !note.isEmpty {
                Text(note)
                    .font(.system(size: 15))
                    .foregroundStyle(.primary)
                    .padding(12)
                    .background(Color.pulseTertiaryBackground, in: RoundedRectangle(cornerRadius: 14))
            }
        }
        .padding(.vertical, 8)
    }
}

private struct EmptyHistoryView: View {
    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "clock.badge.questionmark")
                .font(.system(size: 48, weight: .medium))
                .foregroundStyle(.secondary)
            Text("No entries yet")
                .font(.system(size: 20, weight: .semibold))
            Text("Tap the emotion wheel to capture your first emotion.")
                .font(.system(size: 15))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.pulseGroupedBackground)
    }
}
