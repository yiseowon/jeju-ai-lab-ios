import Foundation

enum PlaceService {
    static let server = AppConfig.url("RecommendationServerURL", fallback: "http://127.0.0.1:8000")
    private static let visitJejuAPIKey = AppConfig.string("VisitJejuAPIKey")

    private struct AttractionFile: Decodable { let attractions: [Attraction] }
    private struct Attraction: Decodable {
        let name: String, addr: String, dong: String, cat: String
        let pop: Int
    }
    private struct Response: Decodable { let results: [Recommendation]; let error: String? }
    private struct Recommendation: Decodable {
        let spotName: String
        let category, address: String?
        let imageUrls: [String]?
        let description: DescriptionValue?
        enum CodingKeys: String, CodingKey { case spotName = "spot_name", category, address, description; case imageUrls = "image_urls" }
    }
    private enum DescriptionValue: Decodable {
        case text(String), list([String])
        init(from decoder: Decoder) throws {
            let value = try decoder.singleValueContainer()
            if let list = try? value.decode([String].self) { self = .list(list) }
            else { self = .text((try? value.decode(String.self)) ?? "") }
        }
        var lines: [String] { switch self { case .text(let text): [text]; case .list(let list): list } }
    }

    static let localPlaces: [Place] = {
        guard let url = Bundle.main.url(forResource: "attractions", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let file = try? JSONDecoder().decode(AttractionFile.self, from: data) else { return Place.samples }
        return file.attractions.map {
            Place(name: $0.name, area: $0.dong, category: $0.cat, symbol: symbol($0.cat), colors: colors($0.cat), address: $0.addr, population: $0.pop)
        }
    }()

    static var popularPlaces: [Place] {
        Array(localPlaces.sorted { ($0.population ?? 0) > ($1.population ?? 0) }.prefix(12))
    }

    private struct VisitJejuResponse: Decodable { let items: [VisitJejuItem] }
    private struct VisitJejuItem: Decodable {
        let title: String
        let latitude, longitude: Double?
        let roadaddress, address, introduction: String?
        let repPhoto: VisitPhoto?
    }
    private struct VisitPhoto: Decodable { let photoid: VisitPhotoID? }
    private struct VisitPhotoID: Decodable { let imgpath: String? }

    static func enrich(_ places: [Place]) async -> [Place] {
        await withTaskGroup(of: (Int, Place).self) { group in
            for (index, place) in places.enumerated() {
                group.addTask { (index, await officialDetails(for: place)) }
            }
            var result = places
            for await (index, place) in group { result[index] = place }
            return result
        }
    }

    private static func officialDetails(for place: Place) async -> Place {
        guard !visitJejuAPIKey.isEmpty else { return place }
        var components = URLComponents(string: "http://api.visitjeju.net/vsjApi/contents/searchList")!
        let query = place.name.replacingOccurrences(of: "/제주", with: "").replacingOccurrences(of: "티뮤지엄", with: " 티 뮤지엄")
        components.queryItems = [
            .init(name: "apiKey", value: visitJejuAPIKey),
            .init(name: "locale", value: "kr"),
            .init(name: "title", value: query)
        ]
        guard let url = components.url,
              let (data, _) = try? await URLSession.shared.data(from: url),
              let items = try? JSONDecoder().decode(VisitJejuResponse.self, from: data).items,
              let item = items.first(where: { normalized($0.title) == normalized(place.name) }) ?? items.first else { return place }
        var enriched = place
        if let latitude = item.latitude, let longitude = item.longitude, latitude.isFinite, longitude.isFinite {
            enriched.latitude = latitude; enriched.longitude = longitude
        }
        if let path = item.repPhoto?.photoid?.imgpath, let image = URL(string: path) { enriched.imageURLs = [image] }
        if let intro = item.introduction, !intro.isEmpty { enriched.descriptions = [intro] }
        return enriched
    }

    private static func normalized(_ value: String) -> String {
        value.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "/제주", with: "").lowercased()
    }

    static func search(_ query: String, limit: Int = 10) -> [Place] {
        let words = query.lowercased().split(separator: " ").map(String.init)
        guard !words.isEmpty else { return [] }
        return localPlaces.compactMap { place -> (Place, Int)? in
            let text = "\(place.name) \(place.address) \(place.area) \(place.category)".lowercased()
            let matches = words.filter(text.contains).count
            return matches > 0 ? (place, matches) : nil
        }.sorted {
            $0.1 == $1.1 ? ($0.0.population ?? 0) > ($1.0.population ?? 0) : $0.1 > $1.1
        }.prefix(limit).map(\.0)
    }

    static func recommend(imageData: Data, text: String = "", limit: Int = 5) async throws -> [Place] {
        var request = URLRequest(url: server.appending(path: "recommend"))
        request.httpMethod = "POST"
        request.timeoutInterval = 60
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        var body = Data()
        func field(_ name: String, _ value: String) {
            body.append("--\(boundary)\r\nContent-Disposition: form-data; name=\"\(name)\"\r\n\r\n\(value)\r\n".data(using: .utf8)!)
        }
        field("top_k", String(limit))
        if !text.isEmpty { field("text", text) }
        body.append("--\(boundary)\r\nContent-Disposition: form-data; name=\"image\"; filename=\"jeju.jpg\"\r\nContent-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, 200..<300 ~= http.statusCode else { throw URLError(.badServerResponse) }
        let payload = try JSONDecoder().decode(Response.self, from: data)
        if let error = payload.error { throw NSError(domain: "JejuFlow", code: 1, userInfo: [NSLocalizedDescriptionKey: error]) }
        return payload.results.map { item in
            let urls = (item.imageUrls ?? []).compactMap { raw -> URL? in
                let full = raw.hasPrefix("http://") || raw.hasPrefix("https://") ? raw : server.absoluteString.trimmingCharacters(in: CharacterSet(charactersIn: "/")) + "/" + raw.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
                return URL(string: full)
            }
            let address = clean(item.address, fallback: "제주")
            let category = clean(item.category, fallback: "AI 추천")
            let descriptions = (item.description?.lines ?? []).filter { clean($0, fallback: "").isEmpty == false }
            return Place(name: clean(item.spotName, fallback: "제주 추천 장소"), area: address, category: category, symbol: symbol(category), colors: colors(category), address: address == "제주" ? "" : address, imageURLs: urls, descriptions: descriptions)
        }
    }

    static func sanitized(_ place: Place) -> Place {
        Place(
            name: clean(place.name, fallback: "제주 추천 장소"), area: clean(place.area, fallback: "제주"),
            category: clean(place.category, fallback: "AI 추천"), symbol: place.symbol, colors: place.colors,
            address: clean(place.address, fallback: ""), population: place.population, imageURLs: place.imageURLs,
            descriptions: place.descriptions.filter { !clean($0, fallback: "").isEmpty },
            latitude: place.latitude?.isFinite == true ? place.latitude : nil,
            longitude: place.longitude?.isFinite == true ? place.longitude : nil
        )
    }

    private static func clean(_ value: String?, fallback: String) -> String {
        let text = (value ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return ["", "nan", "null", "none", "undefined"].contains(text.lowercased()) ? fallback : text
    }

    private static func symbol(_ category: String) -> String {
        if category.contains("해") || category.contains("포구") { return "water.waves" }
        if category.contains("오름") || category.contains("공원") { return "mountain.2.fill" }
        if category.contains("박물관") || category.contains("전시") { return "building.columns.fill" }
        return "leaf.fill"
    }
    private static func colors(_ category: String) -> [String] { category.contains("해") ? ["147D86", "9AD9CA"] : ["164E3C", "79B88B"] }
}
