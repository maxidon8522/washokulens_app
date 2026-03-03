import SwiftUI
import PhotosUI

/// カメラ / フォトライブラリ画面
struct CaptureView: View {
    let namespace: Namespace.ID
    @EnvironmentObject var state: AppState
    @EnvironmentObject var router: Router

    @State private var selectedItem: PhotosPickerItem?
    @State private var isLoadingImage = false
    @State private var showCamera = false

    var body: some View {
        ZStack {
            Color.brandNavy.ignoresSafeArea()

            VStack(spacing: 0) {
                darkStickyHeader(title: "Capture", router: router)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        Spacer().frame(height: 8)

                        // Camera viewfinder area / Preview
                        imagePreview
                            .padding(.horizontal, 24)

                        // Action buttons
                        VStack(spacing: 14) {
                            // Primary — Choose from library
                            PhotosPicker(
                                selection: $selectedItem,
                                matching: .images
                            ) {
                                HStack(spacing: 12) {
                                    Image(systemName: "photo.on.rectangle")
                                        .font(.title3)
                                    Text("Choose from Library")
                                        .font(.system(size: 18, weight: .bold)) // Changed from serifDisplay to match HomeView SCAN MEAL button text
                                }
                                .foregroundStyle(Color.brandNavyDark) // Text color
                                .frame(maxWidth: .infinity)
                                .frame(height: 58)
                                .background(Color.brandLightGray) // Button background
                                .clipShape(Capsule()) // Changed to capsule for consistency
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Choose from library")
                            .accessibilityHint("Select a photo from your library")

                            // Secondary — Use sample
                            Button {
                                loadSampleAndNavigate()
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "sparkles")
                                        .font(.body)
                                        .foregroundStyle(Color.brandGold)
                                    Text("Use Sushi Sample")
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundStyle(Color.brandGold)
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .overlay(
                                    Capsule()
                                        .stroke(Color.brandGold.opacity(0.5), lineWidth: 1)
                                )
                                .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Use sushi sample image")
                            .accessibilityHint("Loads a sushi example without needing the camera")

                            // Tertiary — Manual pick
                            Button {
                                router.navigate(to: .categoryPicker(source: .home))
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "hand.tap")
                                        .font(.caption)
                                        .foregroundStyle(Color.brandGold.opacity(0.8))
                                    Text("I'll choose manually →")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundStyle(Color.brandGold.opacity(0.8))
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Choose a dish manually")
                            .accessibilityHint("Skip photo recognition and pick from the list")
                        }
                        .padding(.horizontal, 24)

                        Spacer()
                    }
                }
            }

            // Loading overlay
            if isLoadingImage {
                Color.black.opacity(0.5).ignoresSafeArea()
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(Color.brandGold)
                    .scaleEffect(1.5)
            }
        }
        #if os(iOS)
        .toolbar(.hidden, for: .navigationBar)
        #endif
        .onChange(of: selectedItem) { _, newItem in
            guard let newItem else { return }
            loadSelectedImage(from: newItem)
        }
        .fullScreenCover(isPresented: $showCamera) {
            #if canImport(UIKit)
            CameraView { image in
                processCapturedImage(image)
            }
            .ignoresSafeArea()
            #endif
        }
        .onAppear {
            state.reset()
            selectedItem = nil
        }
    }

    // MARK: - Image Preview
    private var imagePreview: some View {
        ZStack {
            Color.brandNavyDark // Replaced lacquerDark
            // Corner brackets
            Group {
                cornerBracket(.topLeading)
                cornerBracket(.topTrailing)
                cornerBracket(.bottomLeading)
                cornerBracket(.bottomTrailing)
            }

            // Placeholder
            VStack(spacing: 14) {
                Image(systemName: "camera.viewfinder")
                    .font(.system(size: 52))
                    .foregroundStyle(Color.brandGold.opacity(0.6))
                Text("USE CAMERA")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color.brandGold.opacity(0.5))
                    .tracking(3)
            }
        }
        .frame(height: 280)
        .clipShape(RoundedRectangle(cornerRadius: 12)) // Slightly rounder for aesthetic
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.washiSurface.opacity(0.2), lineWidth: 1)
        )
        .onTapGesture {
            showCamera = true
        }
    }

    // MARK: - Corner Bracket
    private func cornerBracket(_ alignment: Alignment) -> some View {
        let vFlip = alignment == .bottomLeading || alignment == .bottomTrailing
        let hFlip = alignment == .topTrailing || alignment == .bottomTrailing
        return GeometryReader { geo in
            Path { path in
                let l: CGFloat = 20
                let o: CGFloat = 12
                let x: CGFloat = hFlip ? geo.size.width - o : o
                let y: CGFloat = vFlip ? geo.size.height - o : o
                let dx: CGFloat = hFlip ? -l : l
                let dy: CGFloat = vFlip ? -l : l
                path.move(to: CGPoint(x: x + dx, y: y))
                path.addLine(to: CGPoint(x: x, y: y))
                path.addLine(to: CGPoint(x: x, y: y + dy))
            }
            .stroke(Color.brandGold.opacity(0.7), lineWidth: 2) // Update from kintsugiGold
        }
    }

    // MARK: - Load Selected Image
    private func loadSelectedImage(from item: PhotosPickerItem) {
        isLoadingImage = true
        Task {
            defer { isLoadingImage = false }
            guard let data = try? await item.loadTransferable(type: Data.self) else { return }
            #if canImport(UIKit)
            guard let uiImage = UIImage(data: data) else { return }
            
            let classifier = ImageClassifier()
            let predictions = await classifier.classify(image: uiImage)
            
            await MainActor.run {
                state.selectedImage = uiImage
                state.topPredictions = predictions
                router.navigate(to: .learn)
            }
            #endif
        }
    }

    // MARK: - Process Captured Image (Camera)
    private func processCapturedImage(_ image: UIImage) {
        isLoadingImage = true
        Task {
            // A tiny delay to let the sheet dismiss smoothly
            try? await Task.sleep(nanoseconds: 500_000_000)
            
            let classifier = ImageClassifier()
            let predictions = await classifier.classify(image: image)
            
            await MainActor.run {
                isLoadingImage = false
                state.selectedImage = image
                state.topPredictions = predictions
                router.navigate(to: .learn)
            }
        }
    }

    // MARK: - Load Sample
    private func loadSampleAndNavigate() {
        let assetName = "IMG_1799"
        let predictions: [(label: String, confidence: Double)] = [("sushi", 0.92), ("sashimi", 0.05)]
        #if canImport(UIKit)
        state.selectedImage = UIImage(named: assetName)
        #endif
        state.topPredictions = predictions
        if let category = state.db?.categories.first(where: { $0.id == "sushi" }) {
            state.selectCategory(category.id)
        }
        router.navigate(to: .learn)
    }
}
import SwiftUI

#if canImport(UIKit)
import UIKit
import UniformTypeIdentifiers

struct CameraView: UIViewControllerRepresentable {
    var onImageCaptured: (UIImage) -> Void
    @Environment(\.dismiss) var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .camera
        picker.mediaTypes = [UTType.image.identifier]
        picker.allowsEditing = false
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: CameraView

        init(_ parent: CameraView) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.onImageCaptured(uiImage)
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
#endif
