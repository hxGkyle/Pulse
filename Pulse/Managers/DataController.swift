//
//  DataController.swift
//  Pulse
//
//  Created by Kyle Gao on 10/26/25.
//

import CoreData
import Combine

final class DataController: ObservableObject {
    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        let model = DataController.makeModel()
        container = NSPersistentContainer(name: "Pulse", managedObjectModel: model)

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        if let description = container.persistentStoreDescriptions.first {
            description.setOption(true as NSNumber, forKey: NSMigratePersistentStoresAutomaticallyOption)
            description.setOption(true as NSNumber, forKey: NSInferMappingModelAutomaticallyOption)
        }

        container.loadPersistentStores { _, error in
            if let error {
                fatalError("Failed to load Core Data store: \(error.localizedDescription)")
            }
            self.container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
            self.container.viewContext.automaticallyMergesChangesFromParent = true
        }
    }

    func save(context: NSManagedObjectContext) {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            print("CoreData save error: \(error.localizedDescription)")
        }
    }
}

private extension DataController {
    static func makeModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        let entity = NSEntityDescription()
        entity.name = "MoodRecord"
        entity.managedObjectClassName = "MoodRecord"

        let idAttribute = NSAttributeDescription()
        idAttribute.name = "id"
        idAttribute.attributeType = .UUIDAttributeType
        idAttribute.isOptional = false

        let timestampAttribute = NSAttributeDescription()
        timestampAttribute.name = "timestamp"
        timestampAttribute.attributeType = .dateAttributeType
        timestampAttribute.isOptional = false

        let categoryAttribute = NSAttributeDescription()
        categoryAttribute.name = "category"
        categoryAttribute.attributeType = .stringAttributeType
        categoryAttribute.isOptional = false

        let subcategoryAttribute = NSAttributeDescription()
        subcategoryAttribute.name = "subcategory"
        subcategoryAttribute.attributeType = .stringAttributeType
        subcategoryAttribute.isOptional = false

        let noteAttribute = NSAttributeDescription()
        noteAttribute.name = "note"
        noteAttribute.attributeType = .stringAttributeType
        noteAttribute.isOptional = true

        let detailAttribute = NSAttributeDescription()
        detailAttribute.name = "detail"
        detailAttribute.attributeType = .stringAttributeType
        detailAttribute.isOptional = true

        entity.properties = [idAttribute, timestampAttribute, categoryAttribute, subcategoryAttribute, detailAttribute, noteAttribute]

        model.entities = [entity]
        return model
    }
}
