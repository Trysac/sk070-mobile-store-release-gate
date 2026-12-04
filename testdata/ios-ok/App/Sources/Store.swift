import Foundation

// Inert fixture. Never compiled or executed.
enum Store {
    static let key = "lastVisit"
    static func save() { UserDefaults.standard.set(Date(), forKey: key) }
}
