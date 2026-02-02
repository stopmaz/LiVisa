//
//  VisaModels.swift
//  VisaTracker
//
//  Created by melih can durmaz on 24.01.2026.
//

import Foundation
import SwiftUI

import Foundation
import SwiftUI

// MARK: - Enums

enum VisaType: String, CaseIterable, Identifiable {
    case tourist = "Tourist"
    case student = "Student"
    case business = "Business"
    case work = "Work"
    case other = "Other"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .tourist: return "airplane"
        case .student: return "book.fill"
        case .business: return "briefcase.fill"
        case .work: return "building.2.fill"
        case .other: return "doc.text.fill"
        }
    }
}

enum EntryType: String, CaseIterable, Identifiable {
    case single = "Single Entry"
    case multiple = "Multiple Entry"
    
    var id: String { rawValue }
}

enum VisaStatus {
    case active
    case expiringSoon
    case lowDays
    case expired
    
    var color: Color {
        switch self {
        case .active: return .green
        case .expiringSoon: return .orange
        case .lowDays: return .orange
        case .expired: return .red
        }
    }
    
    var label: String {
        switch self {
        case .active: return "Active"
        case .expiringSoon: return "Expiring Soon"
        case .lowDays: return "Low Days"
        case .expired: return "Expired"
        }
    }
}

// MARK: - VisaEntity Extension (Domain Logic)

extension VisaEntity {
    
    // MARK: Enum Mappings
    
    var typeEnum: VisaType {
        get { VisaType(rawValue: visaType ?? "") ?? .other }
        set { visaType = newValue.rawValue }
    }
    
    var entryEnum: EntryType {
        get { EntryType(rawValue: entryType ?? "") ?? .single }
        set { entryType = newValue.rawValue }
    }
    
    // MARK: - FIXED: Safe Core Data Relationship Conversion
    
    /// Converts Core Data NSSet to sorted Swift Array
    var tripsArray: [TripEntity] {
        guard let set = trips as? Set<TripEntity> else {
            return []
        }
        
        return set.sorted {
            ($0.startDate ?? Date()) < ($1.startDate ?? Date())
        }
    }
    
    // MARK: - Calculations
    
    /// Total used days calculated from all trips (inclusive)
    var calculatedUsedDays: Int {
        var total = 0
        
        for trip in tripsArray {
            guard let start = trip.startDate,
                  let end = trip.endDate else { continue }
            
            let components = Calendar.current.dateComponents([.day], from: start, to: end)
            let days = (components.day ?? 0) + 1
            total += max(days, 0)
        }
        
        return total
    }
    
    /// Remaining allowed days
    var remainingDays: Int {
        let allowed = Int(allowedStayDays)
        let used = calculatedUsedDays
        return max(allowed - used, 0)
    }
    
    /// Days until visa expiration
    var daysUntilExpiration: Int {
        guard let expiration = expirationDate else { return 0 }
        
        let calendar = Calendar.current
        let components = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: Date()),
            to: calendar.startOfDay(for: expiration)
        )
        
        return components.day ?? 0
    }
    
    var isExpired: Bool {
        daysUntilExpiration < 0
    }
    
    /// Overall visa status
    var status: VisaStatus {
        if isExpired { return .expired }
        if remainingDays < 10 { return .lowDays }
        if daysUntilExpiration < 30 { return .expiringSoon }
        return .active
    }
}

