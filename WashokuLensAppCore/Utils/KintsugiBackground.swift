import SwiftUI
import Foundation

// MARK: - Data Model

struct CrackSegment {
    let start: CGPoint
    let end: CGPoint
    let thickness: CGFloat
    let opacity: Double
}

// MARK: - Crack Generator

enum KintsugiCrackGenerator {

    private static let rootCount = 1

    static func generate(in size: CGSize) -> [CrackSegment] {
        guard size.width > 0, size.height > 0 else { return [] }
        var segments: [CrackSegment] = []

        // Create starting points around the edges
        let origins: [CGPoint] = [
            CGPoint(x: size.width * 0.2, y: -20),
            CGPoint(x: size.width * 0.8, y: -20),
            CGPoint(x: -20, y: size.height * 0.3),
            CGPoint(x: size.width + 20, y: size.height * 0.6),
            CGPoint(x: size.width * 0.3, y: size.height + 20),
            CGPoint(x: size.width * 0.7, y: size.height + 20)
        ]

        for origin in origins {
            // Point inward
            let dx = (size.width / 2) - origin.x
            let dy = (size.height / 2) - origin.y
            let baseAngle = atan2(dy, dx)
            let angle = baseAngle + Double.random(in: -0.5...0.5)

            let root = walk(from: origin, angle: angle,
                            stepCount: Int.random(in: 3...5),
                            stepLength: CGFloat.random(in: 60...100),
                            thickness: CGFloat.random(in: 3.0...5.0),
                            opacity: Double.random(in: 0.7...0.95))
            segments.append(contentsOf: root.segments)
        }

        return segments
    }

    private struct WalkResult {
        var segments: [CrackSegment]
        var branchPoints: [CGPoint]
    }

    private static func walk(
        from start: CGPoint,
        angle: Double,
        stepCount: Int,
        stepLength: CGFloat,
        thickness: CGFloat,
        opacity: Double
    ) -> WalkResult {
        var segs: [CrackSegment] = []
        var branches: [CGPoint] = []
        var point = start
        var currentAngle = angle

        for step in 0..<stepCount {
            // Add organic wobble to the angle
            currentAngle += Double.random(in: -0.4...0.4)
            let length = stepLength * CGFloat.random(in: 0.7...1.3)
            let next = CGPoint(
                x: point.x + Foundation.cos(currentAngle) * length,
                y: point.y + Foundation.sin(currentAngle) * length
            )
            let progress = CGFloat(step) / CGFloat(stepCount)
            let taperedThickness = max(0.5, thickness * (1.0 - progress * 0.7))
            let taperedOpacity   = opacity * Double(1.0 - progress * 0.3)

            segs.append(CrackSegment(start: point, end: next,
                                     thickness: taperedThickness, opacity: taperedOpacity))
            if step > 0, step < stepCount - 1, Bool.random() {
                branches.append(point)
            }
            point = next
        }
        return WalkResult(segments: segs, branchPoints: branches)
    }
}

// MARK: - KintsugiBackground View

struct KintsugiBackground: View {
    var intensity: Double = 1.0

    @State private var cracks: [CrackSegment] = []
    @State private var initialized = false

    var body: some View {
        GeometryReader { geo in
            Canvas { ctx, _ in
                guard initialized else { return }

                for crack in cracks {
                    var path = Path()
                    path.move(to: crack.start)
                    
                    // Inject organic wobbly curves instead of straight lines
                    let midX = (crack.start.x + crack.end.x) / 2
                    let midY = (crack.start.y + crack.end.y) / 2
                    let noiseX = CGFloat.random(in: -15...15)
                    let noiseY = CGFloat.random(in: -15...15)
                    let controlPoint = CGPoint(x: midX + noiseX, y: midY + noiseY)
                    
                    path.addQuadCurve(to: crack.end, control: controlPoint)

                    ctx.stroke(
                        path,
                        with: .linearGradient(
                            Gradient(colors: [
                                Color.kintsugiGold.opacity(crack.opacity * intensity),
                                Color.kintsugiGoldLight.opacity(crack.opacity * 0.8 * intensity),
                                Color.kintsugiGold.opacity(crack.opacity * 0.9 * intensity)
                            ]),
                            startPoint: crack.start,
                            endPoint: crack.end
                        ),
                        style: StrokeStyle(lineWidth: crack.thickness, lineCap: .round, lineJoin: .round)
                    )
                }
            }
            .task {
                if !initialized && geo.size.width > 0 {
                    cracks = KintsugiCrackGenerator.generate(in: geo.size)
                    initialized = true
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .allowsHitTesting(false)
    }
}

// MARK: - Convenience Modifier

extension View {
    func kintsugiOverlay(intensity: Double = 0.6) -> some View {
        overlay {
            KintsugiBackground(intensity: intensity).ignoresSafeArea()
        }
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        KintsugiBackground(intensity: 1.0)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

