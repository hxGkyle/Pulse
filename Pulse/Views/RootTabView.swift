//
//  RootTabView.swift
//  Pulse
//
//  Created by Kyle Gao on 10/26/25.
//

import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                MainMoodCircleView()
                    .navigationBarTitleDisplayMode(.inline)
            }
            .tabItem {
                Label("首页", systemImage: "heart.circle.fill")
            }

            NavigationStack {
                HistoryView()
            }
            .tabItem {
                Label("回顾", systemImage: "clock.fill")
            }
        }
    }
}

#Preview {
    RootTabView()
        .environment(\.managedObjectContext, DataController(inMemory: true).container.viewContext)
}
