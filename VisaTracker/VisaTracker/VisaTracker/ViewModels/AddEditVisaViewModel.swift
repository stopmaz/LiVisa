//
//  AddEditVisaViewModel.swift
//  VisaTracker
//
//  Created by melih can durmaz on 24.01.2026.
//

import Foundation
internal import CoreData
import SwiftUI
internal import Combine

class AddEditVisaViewModel: ObservableObject {
    private let context: NSManagedObjectContext
    private let visaToEdit: VisaEntity? // Stores the reference to the existing visa
    
    // Fields
    @Published var countryName: String = ""
    @Published var visaTitle: String = ""
    @Published var selectedVisaType: VisaType = .tourist
    @Published var selectedEntryType: EntryType = .multiple
    @Published var issueDate: Date = Date()
    @Published var expirationDate: Date = Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date()
    
    // Changed to String for cleaner input handling, will convert to Int
    @Published var allowedStayDays: String = ""
    @Published var notes: String = ""
    
    // Validation
    @Published var showError: Bool = false
    @Published var errorMessage: String = ""
    
    var isEditing: Bool { visaToEdit != nil }
    var title: String { isEditing ? "Edit Visa" : "Add Visa" }
    
    init(context: NSManagedObjectContext, visa: VisaEntity? = nil) {
        self.context = context
        self.visaToEdit = visa
        
        if let visa = visa {
            // LOAD EXISTING DATA
            self.countryName = visa.countryName ?? ""
            self.visaTitle = visa.visaTitle ?? ""
            self.selectedVisaType = visa.typeEnum
            self.selectedEntryType = visa.entryEnum
            self.issueDate = visa.issueDate ?? Date()
            self.expirationDate = visa.expirationDate ?? Date()
            self.allowedStayDays = String(visa.allowedStayDays)
            self.notes = visa.notes ?? ""
        }
    }
    
    func save() -> Bool {
        // Validation
        guard !countryName.isEmpty else {
            errorMessage = "Country name is required."
            showError = true
            return false
        }
        
        guard let daysInt = Int(allowedStayDays), daysInt >= 0 else {
            errorMessage = "Allowed stay days must be a valid number."
            showError = true
            return false
        }
        
        // Update existing or create new
        let visa: VisaEntity
        if let existingVisa = visaToEdit {
            visa = existingVisa
        } else {
            visa = VisaEntity(context: context)
            visa.id = UUID()
        }
        
        // Map Data
        visa.countryName = countryName
        visa.visaTitle = visaTitle
        visa.typeEnum = selectedVisaType
        visa.entryEnum = selectedEntryType
        visa.issueDate = issueDate
        visa.expirationDate = expirationDate
        visa.allowedStayDays = Int32(daysInt)
        // Note: usedStayDays is removed, calculated dynamically via trips
        visa.notes = notes
        
        // Save
        do {
            try context.save()
            return true
        } catch {
            errorMessage = "Failed to save: \(error.localizedDescription)"
            showError = true
            return false
        }
    }
}
