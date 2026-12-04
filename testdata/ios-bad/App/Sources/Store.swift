import Foundation

// Inert fixture. Never compiled or executed.
enum Store {
    static func save() { UserDefaults.standard.set(1, forKey: "count") }
}
