import Vision
import CoreML
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// 画像分類エンジン
/// Vision Framework + CoreML を使用
/// シングルトンではなく、都度生成またはDIで管理
final class ImageClassifier {
    
    // キャンセル制御用
    private var currentTask: Task<[(String, Double)], Never>?
    private var currentRequestID: UUID?

    /// 画像を分類し、(Label, Confidence) の配列を返す
    /// - Parameter image: 分類対象の画像
    /// - Returns: 信頼度順にソートされた予測結果（最大2件）
    func classify(image: UIImage) async -> [(String, Double)] {
        // 1. 既存の処理をキャンセル (修正 D)
        currentTask?.cancel()
        let requestID = UUID()
        currentRequestID = requestID
        
        // 2. 新しいタスクを開始
        let task = Task { () -> [(String, Double)] in
            // 安全な画像変換 (CIImage)
            var ciImage: CIImage? = nil

            #if canImport(UIKit)
            if let cg = image.cgImage {
                ciImage = CIImage(cgImage: cg)
            } else if let ci = image.ciImage {
                ciImage = ci
            }
            #elseif canImport(AppKit)
            if let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) {
                ciImage = CIImage(cgImage: cg)
            }
            #endif
            
            guard let validCIImage = ciImage else { return [] }
            
            // キャンセルチェック & RequestID ガード
            if Task.isCancelled || requestID != self.currentRequestID {
                return []
            }
            
            do {
                let configuration = MLModelConfiguration()
                let model = try WashokuClassifier(configuration: configuration)
                let visionModel = try VNCoreMLModel(for: model.model)
                
                return try await withCheckedThrowingContinuation { continuation in
                    let request = VNCoreMLRequest(model: visionModel) { request, error in
                        if let error = error {
                            continuation.resume(throwing: error)
                            return
                        }
                        
                        guard let results = request.results as? [VNClassificationObservation] else {
                            continuation.resume(returning: [])
                            return
                        }
                        
                        // 返すのは上位2件
                        let topResults = results.prefix(2).map { ($0.identifier, Double($0.confidence)) }
                        continuation.resume(returning: Array(topResults))
                    }
                    
                    let handler = VNImageRequestHandler(ciImage: validCIImage, options: [:])
                    DispatchQueue.global(qos: .userInitiated).async {
                        do {
                            try handler.perform([request])
                        } catch {
                            continuation.resume(throwing: error)
                        }
                    }
                }
            } catch {
                print("Classification error: \(error)")
                return []
            }
        }
        
        currentTask = task
        return await task.value
    }
}


