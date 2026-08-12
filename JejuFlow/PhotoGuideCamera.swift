import SwiftUI
@preconcurrency import AVFoundation
import Photos
import CoreImage

struct PhotoGuideCameraView: View {
    let isActive: Bool
    let onCameraModeChange: (Bool) -> Void
    let onFinish: () -> Void
    @StateObject private var camera = GuideCameraController()
    @State private var selectedGuide: PhotoGuide?
    @State private var overlayOpacity = 0.46

    private let guides = [
        PhotoGuide(title: "제주 감성 구도", subtitle: "인물 중심 세로 사진", resource: "test"),
        PhotoGuide(title: "두 번째 인생샷", subtitle: "새로운 포토스팟 구도", resource: "test2")
    ]

    var body: some View {
        Group {
            if let selectedGuide { cameraScreen(selectedGuide) }
            else { selectionScreen }
        }
        .background(Color.white.opacity(0.34))
        .onChange(of: isActive) { _, active in
            if active && selectedGuide != nil { camera.start() } else { camera.stop() }
        }
        .onChange(of: selectedGuide) { _, guide in
            onCameraModeChange(guide != nil)
            if guide != nil && isActive { camera.start() } else { camera.stop() }
        }
        .fullScreenCover(isPresented: Binding(get: { camera.capturedImage != nil }, set: { if !$0 { camera.capturedImage = nil } })) {
            if let image = camera.capturedImage {
                PhotoFinishView(image: image, onDelete: { camera.capturedImage = nil; camera.start() }, onSaved: { camera.capturedImage = nil; selectedGuide = nil; onCameraModeChange(false); onFinish() })
            }
        }
    }

    private var selectionScreen: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    Text("따라 찍을 구도를 선택하세요").font(.title3.bold())
                    Text("투명한 인물 자리에 피사체를 맞추면 같은 구도로 촬영할 수 있어요.").font(.subheadline).foregroundStyle(.secondary).lineSpacing(3)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            ForEach(guides) { guide in
                                Button { withAnimation(.spring(response: 0.4, dampingFraction: 0.84)) { selectedGuide = guide } } label: {
                                    VStack(alignment: .leading, spacing: 12) {
                                        if let image = guideImage(guide.resource) {
                                            Image(uiImage: image).resizable().scaledToFill().frame(width: 222, height: 292).clipped()
                                                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                                        }
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(guide.title).font(.headline).foregroundStyle(.primary).lineLimit(2)
                                            Text(guide.subtitle).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                                        }.padding(.horizontal, 4).padding(.bottom, 4)
                                    }.frame(width: 222).padding(9).glassPanel(cornerRadius: 28)
                                }.buttonStyle(.plain)
                            }
                        }
                    }.scrollTargetBehavior(.viewAligned).scrollClipDisabled()
                    Label("테스트 모드 · 위치 제한 없음", systemImage: "location.circle.fill")
                        .font(.footnote.weight(.semibold)).foregroundStyle(JejuTheme.green).padding(14).glassPanel(cornerRadius: 18)
                }.padding(20).padding(.bottom, 100)
            }.navigationTitle("촬영 가이드")
        }
    }

    private func cameraScreen(_ guide: PhotoGuide) -> some View {
        VStack(spacing: 14) {
            HStack {
                Button { withAnimation(.spring(response: 0.36, dampingFraction: 0.86)) { selectedGuide = nil } } label: {
                    Image(systemName: "xmark").font(.headline).foregroundStyle(JejuTheme.deepGreen).frame(width: 44, height: 44).interactiveGlass(cornerRadius: 22)
                }.buttonStyle(.plain)
                Spacer()
                VStack(spacing: 2) { Text(guide.title).font(.headline); Text("가이드에 피사체를 맞춰주세요").font(.caption).foregroundStyle(.secondary) }
                Spacer()
                Color.clear.frame(width: 44, height: 44)
            }.padding(.horizontal, 18)

            ZStack(alignment: .top) {
                CameraPreview(session: camera.session)
                if let image = guideImage(guide.resource) { Image(uiImage: image).resizable().scaledToFill().opacity(overlayOpacity).allowsHitTesting(false) }
                Label("투명한 자리에 맞춰주세요", systemImage: "viewfinder")
                    .font(.caption.bold()).foregroundStyle(.white).padding(.horizontal, 12).padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: Capsule()).padding(.top, 12)
            }
            .aspectRatio(3.0 / 4.0, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: 28).stroke(.white.opacity(0.85), lineWidth: 1) }
            .shadow(color: JejuTheme.deepGreen.opacity(0.15), radius: 24, y: 12)
            .padding(.horizontal, 16)

            HStack(spacing: 9) {
                ForEach(camera.availableZooms, id: \.self) { zoom in
                    Button { camera.selectZoom(zoom) } label: {
                        Text(zoom == 0.5 ? "0.5×" : "\(Int(zoom))×").font(.subheadline.bold())
                            .foregroundStyle(camera.selectedZoom == zoom ? .white : JejuTheme.deepGreen)
                            .frame(width: 52, height: 34).background(camera.selectedZoom == zoom ? JejuTheme.green : JejuTheme.mint.opacity(0.7), in: Capsule())
                    }.buttonStyle(.plain)
                }
            }

            HStack(spacing: 16) {
                Image(systemName: "circle.lefthalf.filled").foregroundStyle(JejuTheme.green)
                Slider(value: $overlayOpacity, in: 0.15...0.78).tint(JejuTheme.green).frame(maxWidth: 130)
                Button { camera.capture() } label: {
                    Circle().stroke(JejuTheme.green, lineWidth: 4).frame(width: 70, height: 70).overlay { Circle().fill(JejuTheme.green).padding(8) }
                }.buttonStyle(.plain).disabled(!camera.isReady).accessibilityLabel("사진 촬영")
                Spacer().frame(width: 8)
            }.frame(maxWidth: .infinity).padding(.horizontal, 24)
            if let message = camera.message { Text(message).font(.footnote.bold()).foregroundStyle(.red) }
            Spacer(minLength: 6)
        }.padding(.top, 8).background(Color.white.ignoresSafeArea())
    }

    private func guideImage(_ resource: String) -> UIImage? {
        Bundle.main.url(forResource: resource, withExtension: "png").flatMap { UIImage(contentsOfFile: $0.path) }
    }
}

private struct PhotoGuide: Identifiable, Equatable {
    var id: String { resource }
    let title: String
    let subtitle: String
    let resource: String
}

private struct PhotoFinishView: View {
    let image: UIImage
    let onDelete: () -> Void
    let onSaved: () -> Void
    @State private var selectedFilter = PhotoFilter.original
    @State private var editedImage: UIImage
    @State private var isSharing = false
    @State private var isSaved = false
    @State private var saveError: String?

    init(image: UIImage, onDelete: @escaping () -> Void, onSaved: @escaping () -> Void) {
        self.image = image; self.onDelete = onDelete; self.onSaved = onSaved; _editedImage = State(initialValue: image)
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    Image(uiImage: editedImage).resizable().scaledToFit().frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous)).shadow(color: .black.opacity(0.12), radius: 22, y: 10)
                    VStack(alignment: .leading, spacing: 12) {
                        Text("사진 보정").font(.headline)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 9) {
                                ForEach(PhotoFilter.allCases) { filter in
                                    Button { selectedFilter = filter; editedImage = filter.apply(to: image) } label: {
                                        Text(filter.rawValue).font(.subheadline.bold()).foregroundStyle(selectedFilter == filter ? .white : JejuTheme.deepGreen)
                                            .padding(.horizontal, 16).padding(.vertical, 10).background(selectedFilter == filter ? JejuTheme.green : JejuTheme.mint.opacity(0.68), in: Capsule())
                                    }.buttonStyle(.plain)
                                }
                            }
                        }
                    }.frame(maxWidth: .infinity, alignment: .leading).padding(18).glassPanel(cornerRadius: 24)
                    if let saveError { Label(saveError, systemImage: "exclamationmark.circle.fill").font(.footnote).foregroundStyle(.red) }
                    HStack(spacing: 12) {
                        Button { save() } label: { Label("사진 저장", systemImage: "square.and.arrow.down").frame(maxWidth: .infinity).padding(14) }.buttonStyle(.borderedProminent)
                        Button { isSharing = true } label: { Label("공유", systemImage: "square.and.arrow.up").frame(maxWidth: .infinity).padding(14) }.buttonStyle(.bordered)
                    }.font(.headline).buttonBorderShape(.roundedRectangle(radius: 18))
                    Button(role: .destructive, action: onDelete) { Label("사진 삭제하고 다시 찍기", systemImage: "trash").font(.subheadline.bold()) }
                }.padding(20).padding(.bottom, 30)
            }
            .background(LivingPhotoBackdrop())
            .navigationTitle("사진 완성하기").navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $isSharing) { ShareSheet(items: [editedImage]) }
            .overlay { if isSaved { Label("사진에 저장했어요", systemImage: "checkmark.circle.fill").font(.headline).foregroundStyle(.white).padding(.horizontal, 20).padding(.vertical, 15).background(JejuTheme.deepGreen.opacity(0.92), in: Capsule()).transition(.scale.combined(with: .opacity)) } }
        }
    }

    private func save() {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else { DispatchQueue.main.async { saveError = "사진 저장 권한을 허용해주세요" }; return }
            PHPhotoLibrary.shared().performChanges({ PHAssetChangeRequest.creationRequestForAsset(from: editedImage) }) { success, error in
                DispatchQueue.main.async {
                    guard success else { saveError = error?.localizedDescription ?? "저장하지 못했어요"; return }
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) { isSaved = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) { onSaved() }
                }
            }
        }
    }
}

private enum PhotoFilter: String, CaseIterable, Identifiable {
    case original = "원본", bright = "화사하게", vivid = "선명하게", warm = "따뜻하게", cool = "청량하게"
    var id: Self { self }

    func apply(to image: UIImage) -> UIImage {
        guard self != .original, let input = CIImage(image: image) else { return image }
        let filter: CIFilter?
        switch self {
        case .original: return image
        case .bright:
            filter = CIFilter(name: "CIColorControls", parameters: [kCIInputImageKey: input, kCIInputBrightnessKey: 0.09, kCIInputSaturationKey: 1.08, kCIInputContrastKey: 1.03])
        case .vivid:
            filter = CIFilter(name: "CIColorControls", parameters: [kCIInputImageKey: input, kCIInputSaturationKey: 1.2, kCIInputContrastKey: 1.1])
        case .warm:
            filter = CIFilter(name: "CITemperatureAndTint", parameters: [kCIInputImageKey: input, "inputNeutral": CIVector(x: 6500, y: 0), "inputTargetNeutral": CIVector(x: 5200, y: 0)])
        case .cool:
            filter = CIFilter(name: "CITemperatureAndTint", parameters: [kCIInputImageKey: input, "inputNeutral": CIVector(x: 6500, y: 0), "inputTargetNeutral": CIVector(x: 7600, y: 0)])
        }
        guard let output = filter?.outputImage, let cgImage = CIContext(options: [.useSoftwareRenderer: false]).createCGImage(output, from: output.extent) else { return image }
        return UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
    }
}

private struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController { UIActivityViewController(activityItems: items, applicationActivities: nil) }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

private struct LivingPhotoBackdrop: View {
    var body: some View { LinearGradient(colors: [Color.white, JejuTheme.mint.opacity(0.55), Color.white], startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea() }
}

private struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession
    func makeUIView(context: Context) -> PreviewView { let view = PreviewView(); view.layerView.session = session; view.layerView.videoGravity = .resizeAspectFill; return view }
    func updateUIView(_ uiView: PreviewView, context: Context) { uiView.layerView.session = session }
}

private final class PreviewView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    var layerView: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
}

@MainActor
private final class GuideCameraController: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate {
    let session = AVCaptureSession()
    @Published var isReady = false
    @Published var message: String?
    @Published var selectedZoom = 1.0
    @Published var capturedImage: UIImage?
    let availableZooms: [Double]
    private let output = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "guide.camera.session")
    private var configured = false

    override init() {
        availableZooms = AVCaptureDevice.default(.builtInUltraWideCamera, for: .video, position: .back) == nil ? [1, 2] : [0.5, 1, 2]
        super.init()
    }

    func start() {
        Task {
            guard await AVCaptureDevice.requestAccess(for: .video) else { message = "설정에서 카메라 권한을 허용해주세요"; return }
            configureIfNeeded()
            queue.async { [session] in if !session.isRunning { session.startRunning() } }
            isReady = true
        }
    }

    func stop() { queue.async { [session] in if session.isRunning { session.stopRunning() } }; isReady = false }

    private func configureIfNeeded() {
        guard !configured else { return }
        session.beginConfiguration(); session.sessionPreset = .photo
        defer { session.commitConfiguration() }
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back), let input = try? AVCaptureDeviceInput(device: device), session.canAddInput(input), session.canAddOutput(output) else { message = "카메라를 사용할 수 없어요"; return }
        session.addInput(input); session.addOutput(output); configured = true
    }

    func capture() { guard isReady else { return }; output.capturePhoto(with: AVCapturePhotoSettings(), delegate: self) }

    func selectZoom(_ zoom: Double) {
        selectedZoom = zoom
        let type: AVCaptureDevice.DeviceType = zoom == 0.5 ? .builtInUltraWideCamera : .builtInWideAngleCamera
        guard let device = AVCaptureDevice.default(type, for: .video, position: .back), let input = try? AVCaptureDeviceInput(device: device) else { return }
        session.beginConfiguration(); session.inputs.forEach(session.removeInput)
        if session.canAddInput(input) { session.addInput(input) }
        session.commitConfiguration()
        if zoom == 2, let active = (session.inputs.first as? AVCaptureDeviceInput)?.device { try? active.lockForConfiguration(); active.videoZoomFactor = min(2, active.activeFormat.videoMaxZoomFactor); active.unlockForConfiguration() }
    }

    nonisolated func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard error == nil, let data = photo.fileDataRepresentation() else { Task { @MainActor in self.message = "촬영에 실패했어요" }; return }
        Task { @MainActor in self.capturedImage = UIImage(data: data); self.stop() }
    }
}
