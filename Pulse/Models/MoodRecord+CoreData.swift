//
//  MoodRecord+CoreData.swift
//  Pulse
//
//  Created by Kyle Gao on 10/26/25.
//

import CoreData

@objc(MoodRecord)
public class MoodRecord: NSManagedObject {}

extension MoodRecord {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<MoodRecord> {
        NSFetchRequest<MoodRecord>(entityName: "MoodRecord")
    }

    @NSManaged public var id: UUID
    @NSManaged public var timestamp: Date
    @NSManaged public var category: String
    @NSManaged public var subcategory: String
    @NSManaged public var detail: String?
    @NSManaged public var note: String?

    var categoryKey: MoodCategory.Key {
        MoodCategory.Key(rawValue: category) ?? .happy
    }
}

extension MoodRecord: Identifiable {}
