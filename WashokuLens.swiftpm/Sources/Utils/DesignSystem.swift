import SwiftUI

// MARK: - Design System
// Mirrors the designer's React/TailwindCSS design tokens from washoku_lens_Demo_UI

// MARK: - Color Tokens

extension Color {
    // Helper to init with hex
    init(hex: UInt, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 08) & 0xff) / 255,
            blue: Double((hex >> 00) & 0xff) / 255,
            opacity: alpha
        )
    }

    /// Deep organic black — #1A1A1A (main background, as requested for wabi-sabi)
    static let lacquerBlack = Color(hex: 0x1A1A1A)

    /// Deep dark for cards — slightly lighter or same to blend seamlessly
    static let lacquerDark = Color(hex: 0x1A1A1A)

    /// Lacquer red — #A82B2B  (primary CTA)
    static let lacquerRed = Color(red: 0.659, green: 0.169, blue: 0.169)

    /// Lacquer red dark — #7A1E1E  (pressed state)
    static let lacquerRedDark = Color(red: 0.478, green: 0.118, blue: 0.118)

    /// Kintsugi bright gold — #E6B84A (accents, highlights)
    static let kintsugiGold = Color(hex: 0xE6B84A)

    /// Kintsugi gold light
    static let kintsugiGoldLight = Color(hex: 0xF2D48A)

    /// Paper white — #FDFBF7  (light surface text)
    static let paperWhite = Color(red: 0.992, green: 0.984, blue: 0.969)

    /// Washi surface (for modals) — #FDFBF7
    static let washiSurface = Color(red: 0.992, green: 0.984, blue: 0.969)

    // MARK: - New Brand Colors
    
    /// Primary background navy — #033F73
    static let brandNavy = Color(hex: 0x033F73)
    
    /// Dark navy for text/buttons — #023059
    static let brandNavyDark = Color(hex: 0x023059)
    
    /// Accent gold for rings and details — #F2BC79
    static let brandGold = Color(hex: 0xF2BC79)
    
    /// Light gray for buttons/elements — #DAD0DC
    static let brandLightGray = Color(hex: 0xDAD0DC)
    
    /// Soft red for specific accents — #A6374B
    static let brandSoftRed = Color(hex: 0xA6374B)
}

// MARK: - Typography

extension Font {
    /// Large serif heading — mirrors DM Serif Display
    static func serifDisplay(_ size: CGFloat) -> Font {
        .custom("Georgia", size: size)
    }

    /// Body serif — mirrors Noto Serif JP
    static func serifBody(_ size: CGFloat) -> Font {
        .custom("Georgia", size: size)
    }
}

// MARK: - Gradient Tokens

struct WashokuGradients {
    /// Gold leaf shimmer gradient (for progress bars, accents)
    static var goldLeaf: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.749, green: 0.584, blue: 0.247),
                Color(red: 0.988, green: 0.965, blue: 0.729),
                Color(red: 0.702, green: 0.529, blue: 0.157),
                Color(red: 0.984, green: 0.961, blue: 0.718),
                Color(red: 0.667, green: 0.467, blue: 0.110)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    /// Dark hero gradient (bottom image overlay)
    static var heroOverlay: LinearGradient {
        LinearGradient(
            colors: [Color.lacquerBlack.opacity(0.85), Color.clear],
            startPoint: .bottom,
            endPoint: .top
        )
    }

    /// Gold horizontal line for separators
    static var goldLine: LinearGradient {
        LinearGradient(
            colors: [Color.clear, Color.kintsugiGold, Color.clear],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    /// Dark card gradient
    static var cardSurface: LinearGradient {
        LinearGradient(
            colors: [Color.white.opacity(0.10), Color.clear],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Corner Ornament Shape
// Mimics the designer's top-right gold L-bracket corner ornament

struct CornerOrnament: Shape {
    var length: CGFloat = 16

    func path(in rect: CGRect) -> Path {
        var path = Path()
        // Top-right corner L-bracket
        path.move(to: CGPoint(x: rect.maxX - length, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + length))
        return path
    }
}

// MARK: - Reusable Modifier: Kintsugi Card

struct KintsugiCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.lacquerDark)
            .overlay(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .stroke(Color.white.opacity(0.06), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
    }
}

extension View {
    func kintsugiCard() -> some View {
        modifier(KintsugiCardModifier())
    }
}

// MARK: - Gold Glow Modifier

struct GoldGlowModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .shadow(color: Color.kintsugiGold.opacity(0.35), radius: 8, x: 0, y: 0)
    }
}

extension View {
    func goldGlow() -> some View {
        modifier(GoldGlowModifier())
    }
}

// MARK: - Diamond Separator

struct DiamondSeparator: View {
    var body: some View {
        HStack(spacing: 0) {
            Rectangle()
                .fill(WashokuGradients.goldLine)
                .frame(height: 1)
            Rectangle()
                .fill(Color.kintsugiGold)
                .frame(width: 6, height: 6)
                .rotationEffect(.degrees(45))
                .padding(.horizontal, 8)
            Rectangle()
                .fill(WashokuGradients.goldLine)
                .frame(height: 1)
        }
        .opacity(0.65)
    }
}

// MARK: - Native iOS 26 Liquid Glass Wrap
struct NativeLiquidGlass: UIViewRepresentable {
    func makeUIView(context: Context) -> UIVisualEffectView {
        let effectView = UIVisualEffectView()
        
        // Let the effect automatically adapt to the dark background organically
        if #available(iOS 26.0, *) {
            // Apply in an animation block to trigger the special fluid glass allocation
            DispatchQueue.main.async {
                UIView.animate(withDuration: 0.3) {
                    let glass = UIGlassEffect()
                    // Explicitly DO NOT set tintColor on the glass itself, as it can make it opaque.
                    effectView.effect = glass
                }
            }
        } else {
            effectView.effect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        }
        
        return effectView
    }
    
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {}
}

// MARK: - Liquid Glass Effect
struct LiquidGlassModifier: ViewModifier {
    var cornerRadius: CGFloat = 14
    var tint: Color = .clear

    func body(content: Content) -> some View {
        content
            .background {
                ZStack {
                    // 1. Native iOS 26 Glass with a VERY low alpha so it stays highly transparent
                    NativeLiquidGlass()
                        .opacity(0.4) // Reduced from 0.85 to make it way more transparent
                        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                    
                    // 1.5 Minimal Darkening Layer just to prevent it from looking like standard white glass
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(Color.black.opacity(tint == .clear ? 0.15 : 0.05)) // Extremely subtle black tint
                    
                    // 2. Tint Color
                    if tint != .clear {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(tint.opacity(0.3)) // Reduced from 0.4 for more clarity
                            .blendMode(.overlay)
                    }
                    
                    // 3. Ambient Edge Specular Reflection (ultra subtle)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.1), // Reduced from 0.2
                                    Color.white.opacity(0.0),
                                    Color.white.opacity(0.0)  // Reduced from 0.05
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 0.5
                        )
                        .blendMode(.screen)
                }
            }
            .shadow(color: Color.black.opacity(0.3), radius: 10, x: 0, y: 5)
    }
}

extension View {
    func liquidGlass(cornerRadius: CGFloat = 14, tint: Color = .clear) -> some View {
        modifier(LiquidGlassModifier(cornerRadius: cornerRadius, tint: tint))
    }
}

// MARK: - Kintsugi Shard Effect
struct KintsugiShardModifier: ViewModifier {
    var cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color.lacquerBlack) // Blends into the deep black background
            }
            .overlay {
                // Organic gold Kintsugi seam border
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.kintsugiGold,
                                Color.kintsugiGoldLight,
                                Color.kintsugiGold.opacity(0.85),
                                Color.kintsugiGold
                            ],
                            startPoint: UnitPoint(x: 0, y: 0),
                            endPoint: UnitPoint(x: 1, y: 1)
                        ),
                        lineWidth: 2.5 // Thick, visible painted gold
                    )
            }
            .shadow(color: Color.kintsugiGold.opacity(0.15), radius: 6, x: 0, y: 0)
    }
}

extension View {
    /// Applies a Kintsugi Shard look (deep black fill with thick gold border)
    func kintsugiShard(cornerRadius: CGFloat = 14) -> some View {
        modifier(KintsugiShardModifier(cornerRadius: cornerRadius))
    }
}

// SampleImage is defined in Data/Models/DemoStep.swift


// MARK: - Shared Dark Sticky Header
// Reusable top header for all dark screens (About, Picker, Demo etc.)

@ViewBuilder
func darkStickyHeader(title: String, router: Router) -> some View {
    HStack {
        Button {
            router.pop()
        } label: {
            Image(systemName: "chevron.left")
                .font(.title3)
                .foregroundStyle(Color.kintsugiGold)
                .frame(width: 44, height: 44)
        }
        .accessibilityLabel("Back")

        Spacer()

        Text(title.uppercased())
            .font(.system(size: 13, weight: .bold))
            .foregroundStyle(Color.paperWhite)
            .tracking(3)

        Spacer()

        // Balance spacer
        Color.clear.frame(width: 44, height: 44)
    }
    .padding(.horizontal, 12)
    .frame(height: 56)
    .background(Color.lacquerBlack.opacity(0.96))
    .overlay(alignment: .bottom) {
        Rectangle()
            .fill(Color.white.opacity(0.05))
            .frame(height: 1)
    }
}

