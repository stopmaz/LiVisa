//
//  TripViewModel.swift
//  VisaTracker
//
//  Created by melih can durmaz on 29.01.2026.
//

import Foundation
internal import CoreData
internal import Combine

class TripViewModel: ObservableObject {
    private let context: NSManagedObjectContext
    private let visa: VisaEntity
    
    @Published var startDate: Date
    @Published var endDate: Date
    
    // Validation UI States
    @Published var isValid: Bool = true
    @Published var validationMessage: String = ""
    
    init(context: NSManagedObjectContext, visa: VisaEntity) {
        self.context = context
        self.visa = visa
        
        // Default start date should be within visa validity or today
        let today = Date()
        let visaStart = visa.issueDate ?? today
        
        if today < visaStart {
            self.startDate = visaStart
            self.endDate = visaStart
        } else {
            self.startDate = today
            self.endDate = today
        }
    }
    
    // MARK: - Validation Rules
    
    // Rule 1: DatePicker Range
    // User can only scroll between Visa Issue Date and Visa Expiration Date
    var dateRange: ClosedRange<Date> {
        let start = visa.issueDate ?? Date()
        let end = visa.expirationDate ?? Date().addingTimeInterval(86400 * 365)
        
        // Safety check: if end is somehow before start, handle gracefully
        if end < start { return start...start }
        return start...end
    }
    
    // Rule 2: Logic Validation
    func validateTrip() -> Bool {
        // Check 1: End Date cannot be before Start Date
        if endDate < startDate {
            validationMessage = "End date cannot be before start date."
            isValid = false
            return false
        }
        
        // Check 2: Trip duration vs Remaining Days
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: startDate, to: endDate)
        let tripDays = (components.day ?? 0) + 1
        
        if tripDays > visa.remainingDays {
            validationMessage = "Trip duration (\(tripDays) days) exceeds remaining allowance (\(visa.remainingDays) days)."
            isValid = false
            return false
        }
        
        isValid = true
        validationMessage = ""
        return true
    }
    
    func addTrip() {
        guard validateTrip() else { return }
        
        let newTrip = TripEntity(context: context)
        newTrip.id = UUID()
        newTrip.startDate = startDate
        newTrip.endDate = endDate
        
        // Set Relationship (Inverse will handle the other side if set in Core Data)
        newTrip.visa = visa
        
        do {
            try context.save()
            // Important: Notify the VisaEntity that it has changed to refresh UI
            visa.objectWillChange.send()
        } catch {
            print("Error saving trip: \(error)")
        }
    }
}
