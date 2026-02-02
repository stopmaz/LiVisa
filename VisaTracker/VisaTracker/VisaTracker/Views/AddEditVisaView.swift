//
//  AddEditVisaView.swift
//  VisaTracker
//
//  Created by melih can durmaz on 24.01.2026.
//

import SwiftUI

struct AddEditVisaView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject var viewModel: AddEditVisaViewModel
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Info") {
                    TextField("Country Name", text: $viewModel.countryName)
                    TextField("Visa Title (Optional)", text: $viewModel.visaTitle)
                    
                    Picker("Visa Type", selection: $viewModel.selectedVisaType) {
                        ForEach(VisaType.allCases) { type in
                            Label(type.rawValue, systemImage: type.icon).tag(type)
                        }
                    }
                }
                
                Section("Dates") {
                    DatePicker("Issue Date", selection: $viewModel.issueDate, displayedComponents: .date)
                    DatePicker("Expires", selection: $viewModel.expirationDate, displayedComponents: .date)
                    
                    Picker("Entry Type", selection: $viewModel.selectedEntryType) {
                        ForEach(EntryType.allCases) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                }
                
                Section("Duration Limit") {
                    HStack {
                        Text("Allowed Days")
                        Spacer()
                        TextField("e.g. 90", text: $viewModel.allowedStayDays)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .onChange(of: viewModel.allowedStayDays) { oldValue, newValue in
                                let filtered = newValue.filter { "0123456789".contains($0) }
                                if filtered != newValue {
                                    viewModel.allowedStayDays = filtered
                                }
                            }
                    }
                }

                Section("Notes") {
                    TextEditor(text: $viewModel.notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle(viewModel.title)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if viewModel.save() { dismiss() }
                    }
                }
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }
}
