import Vision
import CoreVideo
import CoreImage
import CoreImage.CIFilterBuiltins
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

private final class SafeContinuation<T> {
    private var continuation: CheckedContinuation<T, Never>?
    private let lock = NSLock()
    
    init(_ continuation: CheckedContinuation<T, Never>) {
        self.continuation = continuation
    }
    
    func resume(returning value: T) {
        lock.lock()
        defer { lock.unlock() }
        continuation?.resume(returning: value)
        continuation = nil
    }
}

/// Vision Framework を使用して Saliency Map（注目領域）を生成するエンジン
final class SaliencyEngine {

    /// AI が注目した領域（Saliency Map）を生成
    /// - Parameter image: 解析対象画像
    /// - Returns: ヒートマップ画像（UIImage）
    func generateSaliencyMap(from image: UIImage) async -> UIImage? {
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
        guard let validCIImage = ciImage else { return nil }

        return await withCheckedContinuation { continuation in
            let safeContinuation = SafeContinuation(continuation)
            let request = VNGenerateAttentionBasedSaliencyImageRequest { request, error in
                if let error = error {
                    print("Saliency Error: \(error)")
                    safeContinuation.resume(returning: nil)
                    return
                }
                
                guard let observation = request.results?.first as? VNSaliencyImageObservation else {
                    safeContinuation.resume(returning: nil)
                    return
                }
                let pixelBuffer = observation.pixelBuffer
                
                // PixelBuffer -> CIImage -> UIImage
                let saliencyCIImage = CIImage(cvPixelBuffer: pixelBuffer)
                let context = CIContext() // 重いので実際は共有推奨だが、頻度が低いのでここでも可
                
                guard let cgImage = context.createCGImage(
                    saliencyCIImage, from: saliencyCIImage.extent
                ) else {
                    safeContinuation.resume(returning: nil)
                    return
                }
                
                #if canImport(UIKit)
                safeContinuation.resume(returning: UIImage(cgImage: cgImage))
                #elseif canImport(AppKit)
                let nsImage = NSImage(cgImage: cgImage, size: NSSize(width: cgImage.width, height: cgImage.height))
                safeContinuation.resume(returning: nsImage)
                #endif
            }
            
            #if os(macOS)
            request.revision = VNGenerateAttentionBasedSaliencyImageRequestRevision1
            #endif

            let handler = VNImageRequestHandler(ciImage: validCIImage, options: [:])
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    try handler.perform([request])
                } catch {
                    print("Handler Error: \(error)")
                    safeContinuation.resume(returning: nil)
                }
            }
        }
    }

    /// Reduce Transparency ON 時用：CPU で pixelBuffer を直接二値化 → 輪郭強調
    /// 修正 A: CIColorThreshold が iOS 非標準のため、CPU で二値化
    func generateOutlineHighlight(from image: UIImage) async -> UIImage? {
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
        guard let validCIImage = ciImage else { return nil }

        return await withCheckedContinuation { continuation in
            let safeContinuation = SafeContinuation(continuation)
            let request = VNGenerateAttentionBasedSaliencyImageRequest { request, _ in
                guard let observation = request.results?.first as? VNSaliencyImageObservation else {
                    safeContinuation.resume(returning: nil)
                    return
                }
                let pixelBuffer = observation.pixelBuffer

                // CPU で二値化（Thresholding）
                let result = Self.thresholdPixelBuffer(pixelBuffer, threshold: 0.3)
                safeContinuation.resume(returning: result)
            }
            #if os(macOS)
            request.revision = VNGenerateAttentionBasedSaliencyImageRequestRevision1
            #endif
            
            let handler = VNImageRequestHandler(ciImage: validCIImage, options: [:])
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    try handler.perform([request])
                } catch {
                    safeContinuation.resume(returning: nil)
                }
            }
        }
    }

    /// pixelBuffer のグレースケール値を閾値で二値化し UIImage を返す
    /// 修正 A: CPU direct processing
    private static func thresholdPixelBuffer(
        _ buffer: CVPixelBuffer, threshold: Float
    ) -> UIImage? {
        CVPixelBufferLockBaseAddress(buffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }

        let width = CVPixelBufferGetWidth(buffer)
        let height = CVPixelBufferGetHeight(buffer)
        guard let baseAddress = CVPixelBufferGetBaseAddress(buffer) else { return nil }

        let floatBuffer = baseAddress.assumingMemoryBound(to: Float.self)
        let bytesPerRow = CVPixelBufferGetBytesPerRow(buffer) / MemoryLayout<Float>.size

        // RGBA 画像を生成（簡略化のため、ハイライト部分のみ色付け）
        // 4 bytes per pixel (RGBA)
        var rgbaData = [UInt8](repeating: 0, count: width * height * 4)
        
        for y in 0..<height {
            for x in 0..<width {
                // Saliency map is usually single channel float or similar
                // VNSaliencyImageObservation typically returns float32 0.0...1.0
                let val = floatBuffer[y * bytesPerRow + x] // Assuming tight packing if bytesPerRow matches width, but rely on stride
                
                let idx = (y * width + x) * 4
                // 閾値を超えたら黄色でハイライト
                let isSalient = val >= threshold
                
                if isSalient {
                    rgbaData[idx]     = 255 // R
                    rgbaData[idx + 1] = 255 // G
                    rgbaData[idx + 2] = 0   // B
                    rgbaData[idx + 3] = 180 // A (半透明)
                } else {
                    rgbaData[idx + 3] = 0   // 透明
                }
            }
        }
        
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
        
        guard let context = CGContext(
            data: &rgbaData,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: bitmapInfo.rawValue
        ) else { return nil }
        
        guard let cgImage = context.makeImage() else { return nil }
        
        #if canImport(UIKit)
        return UIImage(cgImage: cgImage)
        #elseif canImport(AppKit)
        return NSImage(cgImage: cgImage, size: NSSize(width: width, height: height))
        #endif
    }
}
