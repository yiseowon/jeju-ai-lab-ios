import SwiftUI
import PhotosUI
import MapKit
import UIKit

struct RootView: View {
    @State private var selectedTab = 0
    @State private var selectedPlace: Place?
    @State private var cameraEngaged = false

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LivingBackdrop()
                page(HomeView(selectedPlace: $selectedPlace, selectedTab: $selectedTab), index: 0, width: proxy.size.width)
                page(SearchView(selectedPlace: $selectedPlace), index: 1, width: proxy.size.width)
                page(PhotoGuideCameraView(isActive: selectedTab == 2, onCameraModeChange: { cameraEngaged = $0 }, onFinish: { cameraEngaged = false; selectedTab = 0 }), index: 2, width: proxy.size.width)
                page(SavedView(selectedPlace: $selectedPlace), index: 3, width: proxy.size.width)
                page(StatsView(), index: 4, width: proxy.size.width)
            }
            .clipped()
            .animation(.spring(response: 0.48, dampingFraction: 0.88), value: selectedTab)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !cameraEngaged {
                GlassTabBar(selection: $selectedTab).padding(.horizontal, 18).padding(.vertical, 8)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.42, dampingFraction: 0.86), value: cameraEngaged)
        .sensoryFeedback(.selection, trigger: selectedTab)
        .sheet(item: $selectedPlace) { PlaceDetailView(place: $0) }
    }

    private func page<Content: View>(_ content: Content, index: Int, width: CGFloat) -> some View {
        content.frame(width: width).offset(x: CGFloat(index - selectedTab) * width).allowsHitTesting(selectedTab == index)
    }
}

private struct LivingBackdrop: View {
    @State private var drift = false
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "F8FBF9"), Color(hex: "EAF7F0"), Color(hex: "F7FAF8")], startPoint: .topLeading, endPoint: .bottomTrailing)
            Circle().fill(JejuTheme.green.opacity(0.18)).frame(width: 310).blur(radius: 70).offset(x: drift ? 150 : -130, y: drift ? -260 : -80)
            Circle().fill(Color.cyan.opacity(0.12)).frame(width: 270).blur(radius: 65).offset(x: drift ? -150 : 130, y: drift ? 230 : 350)
            Circle().fill(Color.yellow.opacity(0.09)).frame(width: 210).blur(radius: 55).offset(x: drift ? 90 : -100, y: 80)
        }.ignoresSafeArea().onAppear { withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) { drift.toggle() } }
    }
}

private struct GlassTabBar: View {
    @Binding var selection: Int
    private let items = [("house.fill", "홈"), ("magnifyingglass", "검색"), ("camera.fill", "카메라"), ("heart.fill", "저장"), ("chart.bar.fill", "통계")]

    var body: some View {
        HStack {
            ForEach(items.indices, id: \.self) { index in
                Button {
                    withAnimation(.snappy) { selection = index }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: items[index].0).font(.system(size: 18, weight: .semibold))
                        Text(items[index].1).font(.caption2.weight(.semibold))
                    }
                    .scaleEffect(selection == index ? 1.05 : 0.94)
                    .foregroundStyle(selection == index ? JejuTheme.deepGreen : .secondary)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                    .padding(.vertical, 12)
                    .background(selection == index ? .white.opacity(0.42) : .clear, in: Capsule())
                }
                .buttonStyle(.plain).contentShape(Rectangle())
            }
        }
        .padding(6)
        .interactiveGlass(cornerRadius: 30, tint: JejuTheme.mint.opacity(0.22))
        .shadow(color: JejuTheme.deepGreen.opacity(0.16), radius: 28, y: 14)
    }
}

struct HomeView: View {
    @Binding var selectedPlace: Place?
    @Binding var selectedTab: Int
    @StateObject private var location = LocationService()
    @State private var popularPlaces: [Place] = []

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 26) {
                hero.onTapGesture { withAnimation(.snappy) { selectedTab = 1 } }

                sectionTitle("오늘의 제주", caption: "지금 가기 좋은 장소")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(popularPlaces.prefix(5)) { place in
                            PlaceCard(place: place).onTapGesture { selectedPlace = place }
                        }
                    }
                    .padding(.trailing, 20)
                }
                .scrollClipDisabled()

                locationHeader
                VStack(spacing: 10) {
                    ForEach(nearbyPlaces.prefix(4)) { place in
                        NearbyRow(place: place, distance: distanceText(place))
                            .onTapGesture { selectedPlace = place }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 110)
        }
        .task {
            location.request()
            if popularPlaces.isEmpty { popularPlaces = await PlaceService.enrich(PlaceService.popularPlaces) }
        }
    }

    private var nearbyPlaces: [Place] {
        let today = Set(popularPlaces.prefix(5).map(\.id))
        return popularPlaces.filter { !today.contains($0.id) }.sorted {
            (location.distance(to: $0) ?? .greatestFiniteMagnitude) < (location.distance(to: $1) ?? .greatestFiniteMagnitude)
        }
    }
    private func distanceText(_ place: Place) -> String { location.distance(to: place).map { String(format: "%.1fkm", $0) } ?? "위치 확인 중" }

    private var locationHeader: some View {
        HStack(spacing: 12) {
            Image(systemName: "location.fill").font(.system(size: 16, weight: .bold)).foregroundStyle(.white)
                .frame(width: 38, height: 38).background(JejuTheme.green.gradient, in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text("내 주변 인기 장소").font(.title3.bold())
                Text(location.placeName).font(.caption.weight(.medium)).foregroundStyle(JejuTheme.secondary).lineLimit(1)
            }
            Spacer()
            Button { location.request() } label: {
                Image(systemName: "location.viewfinder").font(.system(size: 18, weight: .semibold)).foregroundStyle(JejuTheme.deepGreen)
                    .frame(width: 38, height: 38).background(.white.opacity(0.5), in: Circle())
            }.buttonStyle(.plain)
        }
        .padding(14).glassPanel(cornerRadius: 22)
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("사진 한 장으로\n나만의 제주를 찾아보세요")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text("마음에 드는 분위기를 올리면 비슷한 장소를 찾아드려요")
                .font(.subheadline).foregroundStyle(.white.opacity(0.78))
            HStack(spacing: 10) {
                Label("사진으로 찾기", systemImage: "photo.on.rectangle.angled")
                    .font(.subheadline.bold()).foregroundStyle(JejuTheme.deepGreen)
                    .padding(.horizontal, 17).padding(.vertical, 13).background(.white, in: Capsule())
                Image(systemName: "arrow.up.right").foregroundStyle(.white).padding(13)
                    .background(.white.opacity(0.16), in: Circle())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background {
            AsyncImage(url: PlaceService.server.appending(path: "images/고흐의 정원/001.jpg")) { phase in
                if case .success(let image) = phase { image.resizable().scaledToFill().overlay { LinearGradient(colors: [JejuTheme.deepGreen.opacity(0.94), JejuTheme.green.opacity(0.35)], startPoint: .leading, endPoint: .trailing) } }
                else { LinearGradient(colors: [JejuTheme.deepGreen, JejuTheme.green], startPoint: .topLeading, endPoint: .bottomTrailing) }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: JejuTheme.deepGreen.opacity(0.13), radius: 20, y: 10)
    }

    private func sectionTitle(_ title: String, caption: String) -> some View {
        VStack(alignment: .leading, spacing: 4) { Text(title).font(.title3.bold()); Text(caption).font(.caption).foregroundStyle(JejuTheme.secondary) }
    }
}

private struct PlaceCard: View {
    let place: Place
    private let width: CGFloat = 184
    private let height: CGFloat = 232
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: [.init(hex: place.colors[0]), .init(hex: place.colors[1])], startPoint: .topLeading, endPoint: .bottomTrailing)
            if let url = place.imageURLs.first {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill().frame(width: width, height: height).clipped()
                } placeholder: { Color.clear }
                .frame(width: width, height: height)
            }
            if place.imageURLs.isEmpty { Image(systemName: place.symbol).font(.system(size: 64)).foregroundStyle(.white.opacity(0.25)).frame(maxWidth: .infinity, maxHeight: .infinity) }
            LinearGradient(colors: [.clear, .black.opacity(0.6)], startPoint: .center, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 5) {
                Text(place.category).font(.caption2.weight(.semibold)).lineLimit(1)
                Text(place.name)
                    .font(.headline.weight(.bold))
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .frame(width: 150, alignment: .leading)
                if let count = place.population { Text("최근 방문 \(count.formatted())명").font(.caption2.weight(.medium)).opacity(0.86) }
            }.foregroundStyle(.white).padding(17).frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: width, height: height).clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 26).stroke(.white.opacity(0.48), lineWidth: 1) }
        .shadow(color: JejuTheme.deepGreen.opacity(0.16), radius: 18, y: 10)
    }
}

private struct NearbyRow: View {
    let place: Place; let distance: String
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 16).fill(JejuTheme.mint)
                if let url = place.imageURLs.first { AsyncImage(url: url) { phase in if case .success(let image) = phase { image.resizable().scaledToFill().frame(width: 62, height: 62).clipped() } else { Image(systemName: place.symbol).foregroundStyle(JejuTheme.green) } }.frame(width: 62, height: 62) }
                else { Image(systemName: place.symbol).foregroundStyle(JejuTheme.green) }
            }.frame(width: 62, height: 62).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            VStack(alignment: .leading, spacing: 5) { Text(place.name).font(.headline); Text("\(place.area) · \(distance)").font(.caption).foregroundStyle(.secondary) }
            Spacer(); Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.tertiary)
        }
        .padding(11).glassPanel(cornerRadius: 20)
    }
}

struct SearchView: View {
    @Binding var selectedPlace: Place?
    @State private var query = ""
    @State private var photo: PhotosPickerItem?
    @State private var results: [Place] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var uploadedImage: UIImage?
    @State private var showCamera = false
    var body: some View {
        NavigationStack {
            ScrollView { VStack(alignment: .leading, spacing: 20) {
                HStack { Image(systemName: "magnifyingglass"); TextField("장소나 분위기를 검색해보세요", text: $query); Image(systemName: "slider.horizontal.3") }
                    .padding(16).glassPanel(cornerRadius: 20)
                    .submitLabel(.search).onSubmit { results = PlaceService.search(query) }
                if let uploadedImage {
                    GeometryReader { proxy in
                        ZStack(alignment: .bottomLeading) {
                            Image(uiImage: uploadedImage).resizable().scaledToFill().frame(width: proxy.size.width, height: 220).clipped()
                            LinearGradient(colors: [.clear, .black.opacity(0.68)], startPoint: .center, endPoint: .bottom)
                            VStack(alignment: .leading, spacing: 5) { Label("이 사진과 닮은 제주", systemImage: "sparkles").font(.title3.bold()); Text("사진을 바꾸려면 눌러주세요").font(.caption).opacity(0.8) }.foregroundStyle(.white).padding(18)
                        }.frame(width: proxy.size.width, height: 220).clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                    }.frame(height: 220)
                }
                HStack(spacing: 12) {
                    Button { photo = nil; showCamera = true } label: { sourceButton("카메라", "camera.fill") }
                    PhotosPicker(selection: $photo, matching: .images) { sourceButton("사진 보관함", "photo.on.rectangle") }
                }.buttonStyle(.plain).frame(height: 54)
                if uploadedImage == nil { VStack(spacing: 12) { Image(systemName: "sparkles.rectangle.stack").font(.system(size: 36, weight: .light)).foregroundStyle(JejuTheme.green); Text("사진 한 장으로 취향을 찾아요").font(.headline); Text("카메라로 찍거나 보관함에서 사진을 골라주세요").font(.subheadline).foregroundStyle(.secondary) }.frame(maxWidth: .infinity).padding(.vertical, 42).glassPanel(cornerRadius: 24) }
                if isLoading { HStack(spacing: 12) { ProgressView(); VStack(alignment: .leading) { Text("사진의 분위기를 분석하고 있어요").font(.subheadline.bold()); Text("가장 닮은 제주를 찾는 중").font(.caption).foregroundStyle(.secondary) } }.padding(18).frame(maxWidth: .infinity, alignment: .leading).glassPanel(cornerRadius: 20) }
                if let errorMessage { Label(errorMessage, systemImage: "exclamationmark.circle.fill").font(.footnote).foregroundStyle(.red).padding() }
                if uploadedImage != nil && !isLoading && !results.isEmpty { Text("이 사진과 닮은 제주").font(.title2.bold()).padding(.top, 4) }
                if !results.isEmpty { LazyVStack(spacing: 16) { ForEach(results) { place in RecommendationCard(place: place).onTapGesture { selectedPlace = place } } } }
            }.padding(20).padding(.bottom, 90) }
            .navigationTitle("사진으로 검색")
            .onChange(of: query) { _, value in results = value.isEmpty ? [] : PlaceService.search(value) }
            .onChange(of: photo) { _, item in
                guard let item else { return }
                Task {
                    isLoading = true; errorMessage = nil
                    defer { isLoading = false }
                    do {
                        guard let data = try await item.loadTransferable(type: Data.self) else { return }
                        uploadedImage = UIImage(data: data)
                        results = try await PlaceService.recommend(imageData: data, text: query)
                    } catch { errorMessage = "추천을 불러오지 못했어요: \(error.localizedDescription)" }
                }
            }
            .onChange(of: uploadedImage) { _, image in if let image, photo == nil { runRecommendation(image) } }
            .fullScreenCover(isPresented: $showCamera) { CameraPicker(image: $uploadedImage).ignoresSafeArea() }
        }
    }
    private func sourceButton(_ title: String, _ icon: String) -> some View { Label(title, systemImage: icon).font(.subheadline.bold()).foregroundStyle(JejuTheme.deepGreen).frame(maxWidth: .infinity, maxHeight: .infinity).contentShape(Rectangle()).interactiveGlass(cornerRadius: 18, tint: JejuTheme.mint.opacity(0.18)) }
    private func runRecommendation(_ image: UIImage) { guard let data = image.jpegData(compressionQuality: 0.82) else { return }; Task { isLoading = true; errorMessage = nil; defer { isLoading = false }; do { results = try await PlaceService.recommend(imageData: data, text: query) } catch { errorMessage = "추천을 불러오지 못했어요: \(error.localizedDescription)" } } }
}

private struct RecommendationCard: View {
    let place: Place
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            GeometryReader { proxy in
                ZStack {
                    LinearGradient(colors: [.init(hex: place.colors[0]), .init(hex: place.colors[1])], startPoint: .topLeading, endPoint: .bottomTrailing)
                    if let url = place.imageURLs.first { AsyncImage(url: url) { phase in switch phase { case .success(let image): image.resizable().scaledToFill().frame(width: proxy.size.width, height: 205).clipped(); case .failure: Image(systemName: place.symbol).font(.system(size: 52)).foregroundStyle(.white.opacity(0.5)); default: ProgressView().tint(.white) } } }
                }.frame(width: proxy.size.width, height: 205)
            }.frame(height: 205).clipped()
            VStack(alignment: .leading, spacing: 9) {
                Text(place.category).font(.caption.bold()).foregroundStyle(JejuTheme.green)
                Text(place.name).font(.title3.bold())
                if let description = place.descriptions.first { Text(description).font(.subheadline).foregroundStyle(.secondary).lineLimit(2).lineSpacing(3) }
                HStack { Label("상세 보기", systemImage: "location.fill"); Spacer(); Image(systemName: "arrow.right") }.font(.caption.bold()).foregroundStyle(JejuTheme.green).padding(.top, 4)
            }.padding(17)
        }.glassPanel(cornerRadius: 26).clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
    }
}

struct SavedView: View {
    @Binding var selectedPlace: Place?
    @EnvironmentObject private var state: AppState
    var body: some View {
        NavigationStack {
            Group {
                if state.favorites.isEmpty { ContentUnavailableView("저장한 장소가 없어요", systemImage: "heart", description: Text("상세 화면의 하트를 눌러 저장해보세요")) }
                else { ScrollView { VStack(spacing: 10) { ForEach(state.favorites) { place in NearbyRow(place: place, distance: "저장한 장소").onTapGesture { selectedPlace = place } } }.padding(20).padding(.bottom, 90) } }
            }.navigationTitle("저장한 장소")
        }
    }
}

struct StatsView: View {
    private let totals = [47048, 43842, 51011, 42479, 45892, 43894, 48953, 53609, 47684, 46177, 44657, 48519, 43414, 44348]
    var body: some View {
        NavigationStack {
            ScrollView { VStack(alignment: .leading, spacing: 18) {
                Text("이번 달 제주는").font(.title2.bold())
                VStack(alignment: .leading, spacing: 14) { Text("최근 제주 방문객").font(.headline); Text("44,348명").font(.system(size: 38, weight: .bold)).foregroundStyle(JejuTheme.green); HStack(alignment: .bottom, spacing: 6) { ForEach(Array(totals.enumerated()), id: \.offset) { _, value in Capsule().fill(JejuTheme.green.opacity(0.75)).frame(height: CGFloat(value) / 600) } } }.padding(22).glassPanel()
                HStack(spacing: 12) { metric("평균 체류", "3.8일", "moon.stars.fill"); metric("소비 피크", "오후 7시", "creditcard.fill") }
                Text("데이터로 보는 제주").font(.title3.bold()).padding(.top, 8)
                VStack(spacing: 0) {
                    insightRow("월간 방문객", "120만 5,549명", "person.3.fill")
                    Divider().opacity(0.4)
                    insightRow("가장 많은 여행 목적", "휴양 및 관람", "figure.walk")
                    Divider().opacity(0.4)
                    insightRow("가장 인기 있는 섬", "우도 · 21만 4,079명", "ferry.fill")
                    Divider().opacity(0.4)
                    insightRow("방문객이 많은 지역", "용담2동", "map.fill")
                }.padding(.horizontal, 18).glassPanel(cornerRadius: 24)
                Text("제주 관광 실데이터 · 2026.08.07 기준").font(.footnote).foregroundStyle(.secondary)
            }.padding(20).padding(.bottom, 100) }.navigationTitle("제주 인사이트")
        }
    }
    private func metric(_ title: String, _ value: String, _ icon: String) -> some View { VStack(alignment: .leading, spacing: 10) { Image(systemName: icon).foregroundStyle(JejuTheme.green); Text(title).font(.caption).foregroundStyle(.secondary); Text(value).font(.title3.bold()) }.frame(maxWidth: .infinity, alignment: .leading).padding(18).glassPanel(cornerRadius: 22) }
    private func insightRow(_ title: String, _ value: String, _ icon: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon).foregroundStyle(JejuTheme.green).frame(width: 34, height: 34).background(JejuTheme.mint, in: Circle())
            VStack(alignment: .leading, spacing: 3) { Text(title).font(.caption).foregroundStyle(.secondary); Text(value).font(.subheadline.bold()) }
            Spacer()
        }.padding(.vertical, 14)
    }
}

struct PlaceDetailView: View {
    let place: Place
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @EnvironmentObject private var state: AppState
    @State private var aiInfo: String?
    @State private var aiError = false
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    detailImage
                    VStack(alignment: .leading, spacing: 8) {
                        Text(place.category).font(.caption.bold()).foregroundStyle(JejuTheme.green)
                        Text(place.name).font(.largeTitle.bold()).lineLimit(3).fixedSize(horizontal: false, vertical: true)
                        Label(place.area, systemImage: "mappin.and.ellipse").foregroundStyle(.secondary).lineLimit(2)
                    }.frame(maxWidth: .infinity, alignment: .leading)
                    if let population = place.population { Label("최근 관광객 방문 약 \(population.formatted())건", systemImage: "person.2.fill").font(.subheadline.bold()).foregroundStyle(JejuTheme.green).padding(14).background(JejuTheme.mint, in: RoundedRectangle(cornerRadius: 16)) }
                    Group {
                        if let aiInfo {
                            VStack(alignment: .leading, spacing: 10) {
                                Label("AI가 알려주는 장소 이야기", systemImage: "sparkles").font(.headline).foregroundStyle(JejuTheme.deepGreen)
                                Text(aiInfo).font(.subheadline).lineSpacing(5)
                            }.padding(18).glassPanel(cornerRadius: 22)
                        } else if aiError {
                            Button { aiError = false; Task { await loadAIInfo() } } label: {
                                Label("장소 이야기 다시 불러오기", systemImage: "arrow.clockwise").font(.subheadline.bold()).frame(maxWidth: .infinity).padding(14)
                            }.buttonStyle(.bordered).buttonBorderShape(.roundedRectangle(radius: 18))
                        } else {
                            HStack(spacing: 12) { ProgressView(); Text("장소 이야기를 만들고 있어요").font(.subheadline).foregroundStyle(.secondary) }.padding(18).frame(maxWidth: .infinity, alignment: .leading).glassPanel(cornerRadius: 22)
                        }
                    }
                    Button { openMap() } label: { Label("지도에서 보기", systemImage: "map.fill").font(.headline).frame(maxWidth: .infinity).padding() }.buttonStyle(.borderedProminent).buttonBorderShape(.roundedRectangle(radius: 18))
                    ShareLink(item: shareURL, subject: Text(place.name), message: Text("제주에서 발견한 \(place.name)을 확인해보세요")) { Label("친구에게 공유", systemImage: "square.and.arrow.up").font(.headline).frame(maxWidth: .infinity).padding() }.buttonStyle(.bordered).buttonBorderShape(.roundedRectangle(radius: 18))
                }.padding(20)
            }.toolbar {
                ToolbarItem(placement: .topBarLeading) { Button { state.toggle(place) } label: { Image(systemName: state.contains(place) ? "heart.fill" : "heart").foregroundStyle(state.contains(place) ? .red : JejuTheme.deepGreen) } }
                ToolbarItem(placement: .topBarTrailing) { Button("닫기") { dismiss() } }
            }
        }.presentationDetents([.large]).presentationCornerRadius(32).task { await loadAIInfo() }
    }
    private var detailImage: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(colors: [.init(hex: place.colors[0]), .init(hex: place.colors[1])], startPoint: .topLeading, endPoint: .bottomTrailing)
                if let url = place.imageURLs.first {
                    AsyncImage(url: url) { image in
                        image.resizable().scaledToFill().frame(width: proxy.size.width, height: 280).clipped()
                    } placeholder: { ProgressView().tint(.white) }
                }
                if place.imageURLs.isEmpty { Image(systemName: place.symbol).font(.system(size: 90)).foregroundStyle(.white.opacity(0.3)) }
            }
            .frame(width: proxy.size.width, height: 280)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        }.frame(height: 280)
    }
    private var shareURL: URL { URL(string: "https://jeju-flow.app/?spot=\(place.name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? place.name)")! }
    private func loadAIInfo() async {
        do { aiInfo = try await PlaceInfoService.fetch(place) } catch { aiError = true }
    }
    private func openMap() {
        if let latitude = place.latitude, let longitude = place.longitude {
            let item = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude)))
            item.name = place.name
            item.openInMaps()
        } else if let query = place.name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed), let url = URL(string: "maps://?q=\(query)") {
            openURL(url)
        }
    }
}

private enum PlaceInfoService {
    private struct Message: Encodable { let role: String; let content: String }
    private struct Request: Encodable { let messages: [Message]; let maxNewTokens: Int; let temperature: Double; let topP: Double; enum CodingKeys: String, CodingKey { case messages, temperature; case maxNewTokens = "max_new_tokens"; case topP = "top_p" } }
    private struct Response: Decodable { let generatedText: String; enum CodingKeys: String, CodingKey { case generatedText = "generated_text" } }
    static func fetch(_ place: Place) async throws -> String {
        var request = URLRequest(url: AppConfig.url("LLMServerURL", fallback: "http://127.0.0.1:8002").appending(path: "v1/chat"))
        request.httpMethod = "POST"; request.timeoutInterval = 150; request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let address = place.address.isEmpty ? place.area : place.address
        let source = String((place.descriptions.first ?? "").prefix(800))
        let instruction = "당신은 문이진양 앱의 제주 관광지 전문 에디터입니다. 제공된 장소와 확실한 정보만 사용해 특징, 추천 방문 포인트, 사진 팁을 3~4문장의 자연스러운 한국어로 작성하세요. 제목, 목록, 마크다운, 운영시간, 요금은 쓰지 마세요."
        let question = "장소명: \(place.name)\n분류: \(place.category)\n주소: \(address)\n참고 정보: \(source)"
        request.httpBody = try JSONEncoder().encode(Request(messages: [.init(role: "system", content: instruction), .init(role: "user", content: question)], maxNewTokens: 320, temperature: 0.45, topP: 0.85))
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, 200..<300 ~= http.statusCode else { throw URLError(.badServerResponse) }
        return try JSONDecoder().decode(Response.self, from: data).generatedText
    }
}

private extension Color {
    init(hex: String) {
        let value = UInt64(hex, radix: 16) ?? 0
        self.init(red: Double((value >> 16) & 255) / 255, green: Double((value >> 8) & 255) / 255, blue: Double(value & 255) / 255)
    }
}

#Preview { RootView() }
