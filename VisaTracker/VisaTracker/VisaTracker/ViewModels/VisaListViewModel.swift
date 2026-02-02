//
//  VisaListViewModel.swift
//  VisaTracker
//
//  Created by melih can durmaz on 24.01.2026.
//

import Foundation
internal import CoreData
import SwiftUI
internal import Combine

// In strict MVVM with SwiftUI/CoreData, the ViewModel often sets up the
// FetchRequest or handles deletion/sorting logic, while the View observes the Request.
class VisaListViewModel: ObservableObject {
    //var objectWillChange: ObservableObjectPublisher
    
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    func deleteVisa(_ visa: VisaEntity) {
        context.delete(visa)
        saveContext()
    }
    
    private func saveContext() {
        do {
            try context.save()
        } catch {
            print("Error saving context: \(error)")
        }
    }
    
    func getFormattedDate(_ date: Date?) -> String {
        guard let date = date else { return "N/A" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}
