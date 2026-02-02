//
//  AddTripSheet.swift
//  VisaTracker
//
//  Created by melih can durmaz on 29.01.2026.
//

import SwiftUI

struct AddTripSheet: View {
    @Environment(\.dismiss) var dismiss
    @StateObject var viewModel: TripViewModel
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Trip Dates")) {
                    // FIX: Constrain selection to Visa Validity Period
                    DatePicker("Start Date",
                               selection: $viewModel.startDate,
                               in: viewModel.dateRange,
                               displayedComponents: .date)
                    
                    DatePicker("End Date",
                               selection: $viewModel.endDate,
                               in: viewModel.dateRange,
                               displayedComponents: .date)
                }
                
                // Show dynamic validation errors
                if !viewModel.isValid {
                    Section {
                        Text(viewModel.validationMessage)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                }
                
                Section {
                    // Informational text
                    Text("Dates are limited to your visa validity period.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Add Trip")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        viewModel.addTrip()
                        if viewModel.isValid {
                            dismiss()
                        }
                    }
                }
            }
            // Real-time validation when dates change
            // FIX: iOS 17 deprecated .onChange syntax updated
            .onChange(of: viewModel.startDate) { _, _ in
                _ = viewModel.validateTrip()
            }
            .onChange(of: viewModel.endDate) { _, _ in
                _ = viewModel.validateTrip()
            }
        }
    }
}
