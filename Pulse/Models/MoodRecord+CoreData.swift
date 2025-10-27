//
//  MoodRecord+CoreData.swift
//  Pulse
//
//  Created by Kyle Gao on 10/26/25.
//

import CoreData

@objc(MoodRecord)
public class MoodRecord: NSManagedObject {}

public extension MoodRecord {
    @nonobjc class func fetchRequest() -> NSFetchRequest<MoodRecord> {
        NSFetchRequest<MoodRecord>(entityName: "MoodRecord")
    }

    @NSManaged var id: UUID
    @NSManaged var timestamp: Date
    @NSManaged var category: String
    @NSManaged var subcategory: String
    @NSManaged var note: String?

    var categoryKey: MoodCategory.Key {
        MoodCategory.Key(rawValue: category) ?? .happy
    }
}

extension MoodRecord: Identifiable {}
