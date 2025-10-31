//
//  RootTabView.swift
//  Pulse
//
//  Created by Kyle Gao on 10/26/25.
//

import SwiftUI
import CoreData

struct RootTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                MainMoodCircleView()
            }
            .tabItem {
                Label("Home", systemImage: "heart.circle.fill")
            }

            NavigationStack {
                HistoryView()
            }
            .tabItem {
                Label("History", systemImage: "clock.fill")
            }
        }
    }
}

#Preview {
    RootTabView()
        .environment(\.managedObjectContext, DataController(inMemory: true).container.viewContext)
        .environmentObject(MoodCategoryStore())
}
