import CoreData
import Foundation

@objc(CDRunError)
public class CDRunError: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var category: String
    @NSManaged public var count: Int32
    @NSManaged public var deduction: Double
    @NSManaged public var errorDescription: String?
    @NSManaged public var runRecord: CDRunRecord
}

extension CDRunError {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<CDRunError> {
        return NSFetchRequest<CDRunError>(entityName: "CDRunError")
    }
}

extension CDRunError: Identifiable {}