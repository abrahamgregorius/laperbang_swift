import SwiftUI
import UIKit

// MARK: - Metode Pembayaran (C0.10)

struct PaymentMethodSheet: View {
    @Environment(AppEnvironment.self) private var app
    @Environment(\.dismiss) private var dismiss
    let vendor: Vendor

    @State private var selectedMethod: PaymentMethod?

    var body: some View {
        VStack(spacing: 0) {
            header

            ScrollView {
                VStack(spacing: 2) {
                    ForEach(PaymentMethod.allCases) { method in
                        Button {
                            selectedMethod = method
                        } label: {
                            PaymentMethodRow(method: method)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(Color(hex: 0xF1F5F9))
            }
        }
        .background(Color(hex: 0xF1F5F9).ignoresSafeArea())
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .sheet(item: $selectedMethod) { method in
            if method == .card {
                CardPaymentSheet(amount: app.cartTotal, vendor: vendor) {
                    dismiss()
                }
            } else {
                MidtransCheckoutSheet(method: method, amount: app.cartTotal, vendor: vendor) {
                    dismiss()
                }
            }
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.textMuted)
            }
            Text("LaperBang")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color(hex: 0x0F172A))
            Spacer()
            Text("Select Payment")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.primary)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(Color.white)
    }
}

private struct PaymentMethodRow: View {
    let method: PaymentMethod

    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.white)
                .frame(width: 52, height: 34)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(Theme.cardBorder, lineWidth: 0.5)
                )
                .overlay(
                    Text(method.logoText)
                        .font(.system(size: method.logoText.count > 6 ? 9 : 11, weight: .bold))
                        .foregroundStyle(logoColor)
                        .minimumScaleFactor(0.6)
                        .padding(.horizontal, 4)
                )

            VStack(alignment: .leading, spacing: 3) {
                Text(method.name)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color(hex: 0x1E3A5F))
                Text(method.caption)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textMuted)
                    .lineLimit(1)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color(hex: 0x94A3B8))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color.white)
    }

    private var logoColor: Color {
        switch method {
        case .card: return Color(hex: 0x1A1F71)
        case .bankTransfer: return Color(hex: 0x475569)
        case .gopay: return Theme.success
        case .klikBCA, .bcaKlikPay, .epayBRI: return Theme.primary
        case .shopeePay: return Color(hex: 0xEE4D2D)
        case .octoClicks: return Theme.danger
        case .danamon: return Color(hex: 0x1E3A5F)
        case .indomaret: return Theme.danger
        case .alfaGroup: return Theme.danger
        }
    }
}

// MARK: - Kartu Kredit/Debit (C0.11) — Midtrans-style card form

@Observable
private final class CardFormViewModel {
    var card = CardDetails()
    var touched: Set<String> = []
    var isProcessing = false

    func markTouched(_ field: String) { touched.insert(field) }
    func showError(_ field: String) -> Bool {
        touched.contains(field) && !fieldValid(field)
    }

    private func fieldValid(_ field: String) -> Bool {
        switch field {
        case "email": return card.isEmailValid
        case "phone": return card.isPhoneValid
        case "number": return card.isCardNumberValid
        case "expiry": return card.isExpiryValid
        case "cvv": return card.isCVVValid
        default: return true
        }
    }

    var canPay: Bool { card.isComplete && !isProcessing }

    var formattedCardNumber: Binding<String> { Binding(
        get: { self.card.number },
        set: { newValue in
            let digits = newValue.filter(\.isNumber).prefix(19)
            var grouped = ""
            for (index, char) in digits.enumerated() {
                if index > 0, index % 4 == 0 { grouped.append(" ") }
                grouped.append(char)
            }
            self.card.number = grouped
        }
    ) }

    var formattedExpiry: Binding<String> { Binding(
        get: { self.card.expiry },
        set: { newValue in
            let digits = newValue.filter(\.isNumber).prefix(4)
            if digits.count <= 2 {
                self.card.expiry = String(digits)
            } else {
                let array = Array(digits)
                self.card.expiry = "\(String(array[0...1]))/\(String(array[2...]))"
            }
        }
    ) }
}

struct CardPaymentSheet: View {
    @Environment(AppEnvironment.self) private var app
    @Environment(\.dismiss) private var dismiss
    let amount: Int
    let vendor: Vendor
    var onFinish: (() -> Void)?

    @State private var form = CardFormViewModel()
    @State private var orderID: String = {
        let digits = Int.random(in: 100_000_000_000...999_999_999_999)
        return "demo-docs-main-\(digits)"
    }()

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(spacing: 12) {
                    amountCard
                    orderIDStrip
                    fieldsCard
                    trustBadges
                }
                .padding(14)
            }
            payNowBar
        }
        .background(Color(hex: 0xEAECEF).ignoresSafeArea())
        .presentationDetents([.large])
        .overlay {
            if form.isProcessing {
                processingOverlay
            }
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.textMuted)
            }
            Text("LaperBang")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color(hex: 0x0F172A))
            Spacer()
            Text("Credit/Debit Card")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color(hex: 0x0F172A))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.white)
    }

    private var amountCard: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("amount")
                .font(.system(size: 14))
                .foregroundStyle(Color(hex: 0x64748B))
            Spacer()
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("Rp")
                    .font(.system(size: 14, weight: .semibold))
                Text(Fmt.midtransAmount(amount))
                    .font(.system(size: 26, weight: .bold))
                    .monospacedDigit()
            }
            .foregroundStyle(Color(hex: 0x0F172A))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.white)
    }

    private var orderIDStrip: some View {
        HStack {
            Text("Order ID")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white)
            Spacer()
            Text(orderID)
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundStyle(.white.opacity(0.9))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            LinearGradient(
                colors: [Color(hex: 0x94A3B8), Color(hex: 0x64748B)],
                startPoint: .leading, endPoint: .trailing
            )
        )
        .overlay(
            HatchedStripes()
                .opacity(0.25)
                .allowsHitTesting(false)
        )
        .clipShape(Rectangle())
    }

    private var fieldsCard: some View {
        VStack(spacing: 8) {
            midtransField(
                placeholder: "Email",
                text: Binding(get: { form.card.email }, set: { form.card.email = $0 }),
                field: "email",
                error: "Email tidak valid",
                keyboard: .emailAddress
            )
            midtransField(
                placeholder: "Phone number",
                text: Binding(get: { form.card.phone }, set: { form.card.phone = $0 }),
                field: "phone",
                error: "Nomor telepon minimal 9 digit",
                keyboard: .numberPad
            )
            midtransField(
                placeholder: "Card number",
                text: form.formattedCardNumber,
                field: "number",
                error: "Nomor kartu tidak valid",
                keyboard: .numberPad
            )
            HStack(spacing: 8) {
                midtransField(
                    placeholder: "Expiry date",
                    text: form.formattedExpiry,
                    field: "expiry",
                    error: "MM/YY",
                    keyboard: .numberPad
                )
                midtransField(
                    placeholder: "CVV",
                    text: Binding(get: { form.card.cvv }, set: { newValue in
                        form.card.cvv = String(newValue.filter(\.isNumber).prefix(4))
                    }),
                    field: "cvv",
                    error: "3–4 digit",
                    keyboard: .numberPad,
                    secure: true
                )
            }
        }
    }

    private func midtransField(
        placeholder: String,
        text: Binding<String>,
        field: String,
        error: String,
        keyboard: UIKeyboardType,
        secure: Bool = false
    ) -> some View {
        VStack(spacing: 3) {
            Group {
                if secure {
                    SecureField(placeholder, text: text)
                } else {
                    TextField(placeholder, text: text)
                }
            }
            .font(.system(size: 15))
            .foregroundStyle(Color(hex: 0x0F172A))
            .keyboardType(keyboard)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .padding(.horizontal, 14)
            .frame(height: 46)
            .background(Color(hex: 0xF5F7FA))
            .clipShape(RoundedRectangle(cornerRadius: 4))
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .strokeBorder(form.showError(field) ? Theme.danger : .clear, lineWidth: 1.5)
            )
            .onSubmit { form.markTouched(field) }
            .onChange(of: text.wrappedValue) { _, _ in
                form.markTouched(field)
            }
            .submitLabel(.next)

            if form.showError(field) {
                Text(error)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.danger)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 4)
            }
        }
    }

    private var trustBadges: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Midtrans secured payments")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textMuted)
            HStack(spacing: 12) {
                trustBadge("SafeKey")
                trustBadge("JCB")
                trustBadge("VERIFIED by VISA")
                trustBadge("MasterCard SecureCode")
                trustBadge("Norton")
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(Color(hex: 0xD6DCE4), lineWidth: 1))
    }

    private func trustBadge(_ label: String) -> some View {
        Text(label)
            .font(.system(size: 8, weight: .bold))
            .foregroundStyle(Color(hex: 0x475569))
            .padding(.horizontal, 6)
            .padding(.vertical, 5)
            .background(Color(hex: 0xF8FAFC))
            .clipShape(RoundedRectangle(cornerRadius: 3))
            .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(Theme.cardBorder, lineWidth: 0.5))
    }

    private var payNowBar: some View {
        Button {
            pay()
        } label: {
            HStack {
                Text("PAY NOW")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 20)
            .frame(height: 56)
            .background(Theme.deep)
            .opacity(form.canPay ? 1 : 0.55)
        }
        .disabled(!form.canPay)
    }

    private var processingOverlay: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
            ProgressView()
                .controlSize(.large)
                .tint(.white)
                .padding(28)
                .background(Color(hex: 0x1E293B))
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    private func pay() {
        form.isProcessing = true
        Task {
            defer { form.isProcessing = false }
            do {
                try await app.paymentService.charge(
                    amount: amount,
                    method: .card,
                    card: form.card
                )
                finishOrder()
            } catch {
                failOrder()
            }
        }
    }

    private func finishOrder() {
        let items = app.cartItems
        let order = app.orderService.placeOrder(vendor: vendor, items: items, jastipper: MockData.shadowMilk)
        app.clearCart()
        dismiss()
        onFinish?()
        app.router.push(.orderStatus(order.id), on: app.selectedTab)
    }

    private func failOrder() {
        let context = FailureContext(kind: .payment(amount: amount, vendor: vendor))
        dismiss()
        onFinish?()
        app.router.push(.gagal(context), on: app.selectedTab)
    }
}

/// Diagonal hatch pattern behind the Order ID strip.
private struct HatchedStripes: View {
    var body: some View {
        GeometryReader { geo in
            Path { path in
                let step: CGFloat = 9
                var x = -geo.size.height
                while x < geo.size.width + geo.size.height {
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x + geo.size.height, y: geo.size.height))
                    x += step
                }
            }
            .stroke(Color.white, lineWidth: 2)
        }
    }
}

// MARK: - Midtrans sheet (non-card methods, simulated Snap checkout)

struct MidtransCheckoutSheet: View {
    @Environment(AppEnvironment.self) private var app
    @Environment(\.dismiss) private var dismiss
    let method: PaymentMethod
    let amount: Int
    let vendor: Vendor
    var onFinish: (() -> Void)?

    @State private var isProcessing = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.textMuted)
                }
                Text("LaperBang")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color(hex: 0x0F172A))
                Spacer()
                Text(method.name)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color(hex: 0x0F172A))
                    .lineLimit(1)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white)

            ScrollView {
                VStack(spacing: 14) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("Total")
                            .font(.system(size: 14))
                            .foregroundStyle(Theme.textMuted)
                        Spacer()
                        Text(Fmt.rupiah(amount))
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(Color(hex: 0x0F172A))
                    }
                    .padding(16)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                    VStack(spacing: 10) {
                        Image(systemName: "qrcode")
                            .font(.system(size: 84))
                            .foregroundStyle(Color(hex: 0x0F172A))
                        Text("Scan QR dengan \(method.name)")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textMuted)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 22)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                    Text("Simulasi pembayaran Midtrans Snap. Sambungkan SDK Midtrans asli melalui PaymentService.")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.textMuted)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                .padding(14)
            }

            Button {
                pay()
            } label: {
                HStack {
                    Text("PAY NOW")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 20)
                .frame(height: 56)
                .background(Theme.deep)
                .opacity(isProcessing ? 0.55 : 1)
            }
            .disabled(isProcessing)
        }
        .background(Color(hex: 0xEAECEF).ignoresSafeArea())
        .presentationDetents([.large])
        .overlay {
            if isProcessing {
                ZStack {
                    Color.black.opacity(0.35).ignoresSafeArea()
                    ProgressView()
                        .controlSize(.large)
                        .tint(.white)
                        .padding(28)
                        .background(Color(hex: 0x1E293B))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
        }
    }

    private func pay() {
        isProcessing = true
        Task {
            defer { isProcessing = false }
            do {
                try await app.paymentService.charge(amount: amount, method: method, card: nil)
                let items = app.cartItems
                let order = app.orderService.placeOrder(vendor: vendor, items: items, jastipper: MockData.shadowMilk)
                app.clearCart()
                dismiss()
                onFinish?()
                app.router.push(.orderStatus(order.id), on: app.selectedTab)
            } catch {
                let context = FailureContext(kind: .payment(amount: amount, vendor: vendor))
                dismiss()
                onFinish?()
                app.router.push(.gagal(context), on: app.selectedTab)
            }
        }
    }
}
