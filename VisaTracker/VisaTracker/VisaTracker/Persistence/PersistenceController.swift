//
//  PersistenceController.swift
//  VisaTracker
//
//  Created by melih can durmaz on 24.01.2026.
//

internal import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    // Setup for SwiftUI Previews
    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        // Create dummy data for preview
        for i in 0..<5 {
            let newItem = VisaEntity(context: viewContext)
            newItem.id = UUID()
            newItem.countryName = i % 2 == 0 ? "Japan" : "France"
            newItem.visaType = VisaType.tourist.rawValue
            newItem.entryType = EntryType.multiple.rawValue
            newItem.issueDate = Date()
            newItem.expirationDate = Calendar.current.date(byAdding: .year, value: 1, to: Date())!
            newItem.allowedStayDays = 90
            //newItem.usedStayDays = Int32(i * 10)
        }
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "VisaTracker") // Ensure this matches your .xcdatamodeld filename
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}
