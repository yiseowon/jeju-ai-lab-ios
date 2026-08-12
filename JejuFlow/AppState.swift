import Foundation

@MainActor
final class AppState: ObservableObject {
    @Published private(set) var favorites: [Place] = []
    private let key = "jeju.favorite.ids"

    init() {
        if let data = UserDefaults.standard.data(forKey: key), let saved = try? JSONDecoder().decode([Place].self, from: data) {
            favorites = saved.map(PlaceService.sanitized)
        }
    }

    func contains(_ place: Place) -> Bool { favorites.contains(where: { $0.id == place.id }) }

    func toggle(_ place: Place) {
        if let index = favorites.firstIndex(where: { $0.id == place.id }) { favorites.remove(at: index) }
        else { favorites.insert(PlaceService.sanitized(place), at: 0) }
        UserDefaults.standard.set(try? JSONEncoder().encode(favorites), forKey: key)
    }
}
