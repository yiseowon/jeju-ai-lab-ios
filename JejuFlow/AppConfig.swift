import Foundation

enum AppConfig {
    private static let values: [String: Any] = {
        guard let url = Bundle.main.url(forResource: "Secrets", withExtension: "plist"),
              let data = try? Data(contentsOf: url),
              let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] else { return [:] }
        return plist
    }()

    static func string(_ key: String) -> String { values[key] as? String ?? "" }
    static func url(_ key: String, fallback: String) -> URL { URL(string: string(key)) ?? URL(string: fallback)! }
}
