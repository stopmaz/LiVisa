//
//  VisaListView.swift
//  VisaTracker
//
//  Created by melih can durmaz on 24.01.2026.
//

import SwiftUI
internal import CoreData

struct VisaListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    // Fetch Request (View observes Core Data directly for list updates)
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \VisaEntity.expirationDate, ascending: true)],
        animation: .default)
    private var visas: FetchedResults<VisaEntity>
    
    @StateObject private var viewModel: VisaListViewModel
    @State private var showingAddSheet = false
    
    init(context: NSManagedObjectContext) {
        _viewModel = StateObject(wrappedValue: VisaListViewModel(context: context))
    }
    
    var body: some View {
        NavigationStack {
            List {
                if visas.isEmpty {
                    ContentUnavailableView(
                        "No Visas Tracked",
                        systemImage: "passport",
                        description: Text("Tap the + button to add your first visa.")
                    )
                } else {
                    ForEach(visas) { visa in
                        NavigationLink(destination: VisaDetailView(visa: visa)) {
                            VisaRowView(visa: visa)
                        }
                    }
                    .onDelete { indexSet in
                        indexSet.map { visas[$0] }.forEach(viewModel.deleteVisa)
                    }
                }
            }
            .navigationTitle("My Visas")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingAddSheet = true }) {
                        Label("Add Visa", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddEditVisaView(viewModel: AddEditVisaViewModel(context: viewContext))
            }
        }
    }
}

// Subview for List Row to keep Main View clean
struct VisaRowView: View {
    @ObservedObject var visa: VisaEntity
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(visa.countryName ?? "Unknown")
                    .font(.headline)
                Text(visa.typeEnum.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text("\(visa.remainingDays) days")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(visa.status.color)
                
                Text("Left")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
