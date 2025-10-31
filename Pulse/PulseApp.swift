//
//  PulseApp.swift
//  Pulse
//
//  Created by Kyle Gao on 10/26/25.
//

import SwiftUI
import CoreData

@main
struct PulseApp: App {
    @StateObject private var dataController = DataController()
    @StateObject private var categoryStore = MoodCategoryStore()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(categoryStore)
                .environment(\.managedObjectContext, dataController.container.viewContext)
        }
    }
}
