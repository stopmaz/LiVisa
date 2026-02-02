//
//  VisaDetailView.swift
//  VisaTracker
//
//  Created by melih can durmaz on 24.01.2026.
//

import SwiftUI
internal import CoreData
internal import Combine

struct VisaDetailView: View {
    @ObservedObject var visa: VisaEntity
    @Environment(\.managedObjectContext) var context
    
    @State private var showAddTrip = false
    @State private var showEditVisa = false
    
    private var dateFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                
                // MARK: - Status Cards
                HStack(spacing: 15) {
                    StatCard(title: "Allowed", value: "\(visa.allowedStayDays)", color: .blue)
                    StatCard(title: "Used", value: "\(visa.calculatedUsedDays)", color: .gray)
                    StatCard(
                        title: "Remaining",
                        value: "\(visa.remainingDays)",
                        color: visa.status.color
                    )
                }
                .padding(.horizontal)
                
                // MARK: - Visa Details
                VStack(alignment: .leading, spacing: 12) {
                    Text("Visa Details")
                        .font(.headline)
                    
                    DetailRow(label: "Type", value: visa.typeEnum.rawValue)
                    DetailRow(label: "Entry", value: visa.entryEnum.rawValue)
                    
                    Divider()
                    
                    DetailRow(
                        label: "Issue Date",
                        value: dateFormatter.string(from: visa.issueDate ?? Date())
                    )
                    DetailRow(
                        label: "Expires",
                        value: dateFormatter.string(from: visa.expirationDate ?? Date())
                    )
                }
                .padding()
                .background(Color(UIColor.secondarySystemBackground))
                .cornerRadius(12)
                .padding(.horizontal)
                
                // MARK: - Notes (Optional)
                if let notes = visa.notes, !notes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notes")
                            .font(.headline)
                        Text(notes)
                            .font(.body)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(UIColor.secondarySystemBackground))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }
                
                // MARK: - Trips Section
                VStack(alignment: .leading) {
                    HStack {
                        Text("Trips History")
                            .font(.headline)
                        Spacer()
                        Button {
                            showAddTrip = true
                        } label: {
                            Label("Add Trip", systemImage: "airplane.departure")
                        }
                    }
                    .padding(.horizontal)
                    
                    if visa.tripsArray.isEmpty {
                        ContentUnavailableView(
                            "No Trips Yet",
                            systemImage: "map",
                            description: Text("Add a trip to calculate used days.")
                        )
                        .frame(height: 150)
                    } else {
                        ForEach(visa.tripsArray, id: \.self) { trip in
                            HStack {
                                TripRowView(trip: trip)
                                
                                Button(role: .destructive) {
                                    deleteTrip(trip)
                                } label: {
                                    Image(systemName: "trash")
                                }
                                .padding(.trailing)
                            }
                        }
                    }
                }
            }
            .padding(.vertical)
        }
        .navigationTitle(visa.countryName ?? "Visa Details")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") {
                    showEditVisa = true
                }
            }
        }
        .sheet(isPresented: $showAddTrip) {
            AddTripSheet(
                viewModel: TripViewModel(context: context, visa: visa)
            )
        }
        .sheet(isPresented: $showEditVisa) {
            AddEditVisaView(
                viewModel: AddEditVisaViewModel(context: context, visa: visa)
            )
        }
    }
    
    // MARK: - Delete Trip
    private func deleteTrip(_ trip: TripEntity) {
        context.delete(trip)
        do {
            try context.save()
            visa.objectWillChange.send()
        } catch {
            print("Error deleting trip: \(error)")
        }
    }
}

//
// MARK: - Trip Row
//
struct TripRowView: View {
    let trip: TripEntity
    
    private var dateFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(dateFormatter.string(from: trip.startDate ?? Date()))
                    .font(.subheadline)
                    .fontWeight(.bold)
                Text("to \(dateFormatter.string(from: trip.endDate ?? Date()))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            let days = Calendar.current.dateComponents(
                [.day],
                from: trip.startDate ?? Date(),
                to: trip.endDate ?? Date()
            ).day ?? 0
            
            Text("\(days + 1) days")
                .font(.body)
                .monospacedDigit()
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(10)
        .padding(.horizontal)
    }
}

//
// MARK: - Helper Views
//
struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(10)
    }
}


