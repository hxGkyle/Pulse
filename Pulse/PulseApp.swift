//
//  PulseApp.swift
//  Pulse
//
//  Created by Kyle Gao on 10/26/25.
//

import SwiftUI

@main
struct PulseApp: App {
    @StateObject private var dataController = DataController()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(\.managedObjectContext, dataController.container.viewContext)
        }
    }
}
