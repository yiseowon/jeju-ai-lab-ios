import Foundation

struct Place: Identifiable, Hashable, Codable {
    var id: String { "\(name)|\(address)" }
    let name: String
    let area: String
    let category: String
    let symbol: String
    let colors: [String]
    var address = ""
    var population: Int?
    var imageURLs: [URL] = []
    var descriptions: [String] = []
    var latitude: Double?
    var longitude: Double?

    static let samples = [
        Place(name: "함덕해수욕장", area: "제주시 조천읍", category: "해수욕장", symbol: "water.waves", colors: ["147D86", "9AD9CA"], address: "제주 제주시 조천읍 조함해안로 525", imageURLs: [URL(string: "https://api.cdn.visitjeju.net/photomng/imgpath/202408/20/513120bd-dc32-4f3a-9cf1-64d7561990c3.webp")!], latitude: 33.5427261, longitude: 126.6690893),
        Place(name: "협재해수욕장", area: "제주시 한림읍", category: "해수욕장", symbol: "water.waves", colors: ["177987", "A3DED3"], address: "제주 제주시 한림읍 한림로 329-10", imageURLs: [URL(string: "https://api.cdn.visitjeju.net/photomng/imgpath/202408/27/e8a13893-251e-4acc-9657-34ba532426ad.webp")!], latitude: 33.393845, longitude: 126.239716),
        Place(name: "성산일출봉", area: "서귀포시 성산읍", category: "자연", symbol: "mountain.2.fill", colors: ["245B41", "8AB47B"], address: "제주 서귀포시 성산읍 일출로 284-12", imageURLs: [URL(string: "https://api.cdn.visitjeju.net/photomng/imgpath/201902/26/19b7fc31-8c21-4d4d-8ca2-2ec44c2341c6.jpg")!], latitude: 33.458111, longitude: 126.942439)
    ]
}
