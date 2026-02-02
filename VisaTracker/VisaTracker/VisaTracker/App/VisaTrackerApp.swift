//
//  VisaTrackerApp.swift
//  VisaTracker
//
//  Created by melih can durmaz on 24.01.2026.
//

import SwiftUI
internal import CoreData

@main
struct VisaTrackerApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            VisaListView(context: persistenceController.container.viewContext)
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
