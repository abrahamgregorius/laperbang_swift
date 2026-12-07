import SwiftUI

// MARK: - Color tokens

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

enum Theme {
    static let primary = Color(hex: 0x2563EB)
    static let deep = Color(hex: 0x1E2A4A)
    static let background = Color(hex: 0xF8FAFC)
    static let success = Color(hex: 0x16A34A)
    static let successBg = Color(hex: 0xDCFCE7)
    static let warning = Color(hex: 0xEA580C)
    static let amberBg = Color(hex: 0xFEF3C7)
    static let iconContainer = Color(hex: 0xFDF0D5)
    static let danger = Color(hex: 0xDC2626)
    static let textMuted = Color(hex: 0x64748B)
    static let cardBorder = Color(hex: 0xE2E8F0)
    static let fieldBg = Color(hex: 0xF1F5F9)
    static let tintBlue = Color(hex: 0xEFF6FF)
    static let tileRed = Color(hex: 0xE4472E)
    static let tileAmber = Color(hex: 0xF59E0B)

    /// Subtle warm peach gradient used on auth screens.
    static let warmGradient = LinearGradient(
        colors: [Color(hex: 0xFDF0E7), Color(hex: 0xF8FAFC), Color(hex: 0xF8FAFC)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let ctaGradient = LinearGradient(
        colors: [Color(hex: 0x2563EB), Color(hex: 0x4F46E5)],
        startPoint: .leading,
        endPoint: .trailing
    )
}

// MARK: - Pills

enum PillStyle {
    case success(String)   // Buka / Selesai
    case warning(String)   // Diproses
    case danger(String)    // Dibatalkan
    case neutral(String)   // Sedang tutup
    case dark(String)      // Habis
    case amberChip(String) // Menunggu konfirmasi vendor

    var text: String {
        switch self {
        case .success(let t), .warning(let t), .danger(let t),
             .neutral(let t), .dark(let t), .amberChip(let t):
            return t
        }
    }
}

struct StatusPill: View {
    let style: PillStyle

    var body: some View {
        Text(style.text)
            .font(.system(size: 11, weight: .semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(backgroundColor)
            .foregroundStyle(foregroundColor)
            .clipShape(Capsule())
    }

    private var backgroundColor: Color {
        switch style {
        case .success: return Theme.successBg
        case .warning: return Theme.amberBg
        case .danger: return Color(hex: 0xFEE2E2)
        case .neutral: return Theme.fieldBg
        case .dark: return Color(hex: 0x1E293B)
        case .amberChip: return Theme.amberBg
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .success: return Theme.success
        case .warning: return Theme.warning
        case .danger: return Theme.danger
        case .neutral: return Theme.textMuted
        case .dark: return .white
        case .amberChip: return Theme.warning
        }
    }
}

// MARK: - Buttons

struct FilledButtonStyle: ButtonStyle {
    var color: Color = Theme.primary
    var textColor: Color = .white

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(textColor)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

struct OutlineButtonStyle: ButtonStyle {
    var color: Color = Theme.primary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(color)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(color, lineWidth: 1.5)
            )
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

struct PrimaryButton: View {
    let title: String
    var color: Color = Theme.primary
    var textColor: Color = .white
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
        }
        .buttonStyle(FilledButtonStyle(color: color, textColor: textColor))
    }
}

struct OutlinePrimaryButton: View {
    let title: String
    var systemImage: String?
    var color: Color = Theme.primary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 14, weight: .semibold))
                }
                Text(title)
            }
        }
        .buttonStyle(OutlineButtonStyle(color: color))
    }
}

// MARK: - Card modifier

struct CardBackground: ViewModifier {
    var cornerRadius: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
    }
}

extension View {
    func cardStyle(cornerRadius: CGFloat = 16) -> some View {
        modifier(CardBackground(cornerRadius: cornerRadius))
    }
}

// MARK: - Shared components

struct DragIndicator: View {
    var body: some View {
        Capsule()
            .fill(Color(hex: 0xCBD5E1))
            .frame(width: 44, height: 5)
            .frame(maxWidth: .infinity)
    }
}

struct SearchBar: View {
    var placeholder: String = "mau jajan apa hari ini?"
    @Binding var text: String
    var onSubmit: (() -> Void)?

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.gray)
            TextField(placeholder, text: $text)
                .font(.system(size: 14))
                .submitLabel(.search)
                .onSubmit { onSubmit?() }
        }
        .padding(.horizontal, 14)
        .frame(height: 44)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 2)
    }
}

/// Rounded square icon tile used for vendor / menu thumbnails.
struct IconTile: View {
    let systemImage: String
    var color: Color = Theme.tileRed
    var iconColor: Color = .white
    var size: CGFloat = 56
    var iconSize: CGFloat = 22
    var cornerRadius: CGFloat = 12

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(color)
            .frame(width: size, height: size)
            .overlay(
                Image(systemName: systemImage)
                    .font(.system(size: iconSize, weight: .semibold))
                    .foregroundStyle(iconColor)
            )
    }
}

struct LegendChips: View {
    var body: some View {
        HStack(spacing: 10) {
            legend(dot: Theme.danger, label: "Makanan")
            legend(dot: Theme.tileAmber, label: "Minuman")
            legend(dot: Theme.primary, label: "Lokasimu")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.95))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 2)
    }

    private func legend(dot: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle().fill(dot).frame(width: 7, height: 7)
            Text(label).font(.system(size: 11, weight: .medium)).foregroundStyle(Color(hex: 0x334155))
        }
    }
}

struct ReviewDots: View {
    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(Color(hex: 0xE4472E)).frame(width: 12, height: 12)
            Circle().fill(Color(hex: 0xEAB308)).frame(width: 12, height: 12)
            Circle().fill(Theme.success).frame(width: 12, height: 12)
            Circle().fill(Color(hex: 0x94A3B8)).frame(width: 12, height: 12)
        }
    }
}

struct QuantityStepper: View {
    let quantity: Int
    let onIncrement: () -> Void
    let onDecrement: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            stepperButton("plus", action: onIncrement)
            Text("\(quantity)")
                .font(.system(size: 15, weight: .semibold))
                .frame(minWidth: 24)
                .monospacedDigit()
            stepperButton("minus", action: onDecrement)
        }
    }

    private func stepperButton(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 26, height: 26)
                .background(Theme.primary)
                .clipShape(Circle())
        }
    }
}

struct AddButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(Theme.primary)
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
}

/// Vertical stepper used on the order-tracking screen.
struct OrderStepper: View {
    let currentIndex: Int
    let titles: [String]
    var captions: [String: String] = [:]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(titles.indices, id: \.self) { index in
                stepRow(index: index)
                if index < titles.count - 1 {
                    connector(progress: index < currentIndex)
                }
            }
        }
    }

    @ViewBuilder
    private func stepRow(index: Int) -> some View {
        let done = index < currentIndex
        let current = index == currentIndex
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                if done {
                    Circle().fill(Theme.success).frame(width: 26, height: 26)
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                } else if current {
                    Circle()
                        .fill(Theme.primary)
                        .frame(width: 26, height: 26)
                        .overlay(Circle().strokeBorder(Theme.primary.opacity(0.25), lineWidth: 4))
                } else {
                    Circle().fill(Color(hex: 0xE2E8F0)).frame(width: 26, height: 26)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(titles[index])
                    .font(.system(size: 15, weight: done || current ? .semibold : .regular))
                    .foregroundStyle(done || current ? Color(hex: 0x0F172A) : Theme.textMuted)
                if let caption = captions[titles[index]] {
                    Text(caption)
                        .font(.system(size: 12))
                        .foregroundStyle(done ? Theme.success : Theme.textMuted)
                }
            }
            Spacer(minLength: 0)
        }
    }

    private func connector(progress: Bool) -> some View {
        Rectangle()
            .fill(progress ? Theme.success : Color(hex: 0xE2E8F0))
            .frame(width: 2, height: 26)
            .padding(.leading, 12)
    }
}

/// Empty state container (used for notifications, chat, etc.)
struct EmptyStateView: View {
    let systemImage: String
    let title: String
    let caption: String
    var buttonTitle: String?
    var buttonIcon: String?
    var buttonAction: (() -> Void)?

    var body: some View {
        VStack(spacing: 14) {
            Circle()
                .fill(Theme.tintBlue)
                .frame(width: 96, height: 96)
                .overlay(
                    Image(systemName: systemImage)
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundStyle(Theme.primary)
                )
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color(hex: 0x0F172A))
            Text(caption)
                .font(.system(size: 13))
                .foregroundStyle(Theme.textMuted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            if let buttonTitle {
                Button(action: { buttonAction?() }) {
                    HStack(spacing: 8) {
                        if let buttonIcon {
                            Image(systemName: buttonIcon)
                                .font(.system(size: 14, weight: .semibold))
                        }
                        Text(buttonTitle)
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundStyle(Color(hex: 0x0F172A))
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Theme.cardBorder, lineWidth: 1))
                }
                .padding(.horizontal, 24)
                .padding(.top, 4)
            }
        }
    }
}

struct AvatarCircle: View {
    var icon: String = "person.fill"
    var size: CGFloat = 44

    var body: some View {
        Circle()
            .fill(Color(hex: 0xDBEAFE))
            .frame(width: size, height: size)
            .overlay(
                Image(systemName: icon)
                    .font(.system(size: size * 0.42, weight: .semibold))
                    .foregroundStyle(Theme.primary)
            )
    }
}
