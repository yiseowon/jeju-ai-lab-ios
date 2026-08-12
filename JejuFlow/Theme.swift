import SwiftUI

enum JejuTheme {
    static let green = Color(red: 0.08, green: 0.62, blue: 0.42)
    static let deepGreen = Color(red: 0.02, green: 0.24, blue: 0.17)
    static let mint = Color(red: 0.85, green: 0.97, blue: 0.91)
    static let background = Color(red: 0.96, green: 0.97, blue: 0.96)
    static let secondary = Color(red: 0.42, green: 0.46, blue: 0.44)
}

extension View {
    func glassPanel(cornerRadius: CGFloat = 26) -> some View {
        self.modifier(AdaptiveGlass(cornerRadius: cornerRadius))
    }
    func interactiveGlass(cornerRadius: CGFloat = 26, tint: Color? = nil) -> some View {
        modifier(InteractiveGlass(cornerRadius: cornerRadius, tint: tint))
    }
}

private struct InteractiveGlass: ViewModifier {
    let cornerRadius: CGFloat
    let tint: Color?
    @ViewBuilder func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular.tint(tint).interactive(), in: .rect(cornerRadius: cornerRadius))
        } else {
            content.background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .overlay { RoundedRectangle(cornerRadius: cornerRadius).stroke(.white.opacity(0.7)) }
        }
    }
}

private struct AdaptiveGlass: ViewModifier {
    let cornerRadius: CGFloat
    @ViewBuilder func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: .rect(cornerRadius: cornerRadius))
        } else {
            content.background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(LinearGradient(colors: [.white.opacity(0.28), .white.opacity(0.06)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .stroke(LinearGradient(colors: [.white.opacity(0.95), .white.opacity(0.25)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
            }
            .shadow(color: JejuTheme.deepGreen.opacity(0.09), radius: 28, y: 14)
        }
    }
}
