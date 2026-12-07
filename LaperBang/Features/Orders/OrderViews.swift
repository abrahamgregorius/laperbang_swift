import SwiftUI

// MARK: - Status Pesanan (C1)

struct StatusPesananView: View {
    @Environment(AppEnvironment.self) private var app
    let orderID: String

    var body: some View {
        let order = app.orderService.order(withID: orderID)
        ZStack {
            Theme.background.ignoresSafeArea()
            if let order {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        successBanner(order: order)
                        stepperCard(order: order)
                        contactCards(order: order)
                        summaryBar(order: order)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 10)
                    .padding(.bottom, 130)
                }
                .scrollIndicators(.hidden)

                VStack(spacing: 10) {
                    Spacer()
                    Button {
                        app.router.push(.riwayat, on: app.selectedTab)
                    } label: {
                        Text("Lihat Riwayat Pesanan")
                    }
                    .buttonStyle(OutlineButtonStyle(color: Color(hex: 0x334155)))

                    Button {
                        app.orderService.cancelOrder(order.id)
                    } label: {
                        Text("Batalkan Pesanan")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(Theme.danger)
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                    }
                    .disabled(order.status == .selesai || order.status == .dibatalkan)
                    .opacity(order.status == .selesai || order.status == .dibatalkan ? 0.4 : 1)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 14)
            } else {
                EmptyStateView(
                    systemImage: "shippingbox",
                    title: "Pesanan tidak ditemukan",
                    caption: "Pesanan yang kamu cari tidak tersedia."
                )
            }
        }
        .task {
            // Kick off live tracking for this order; the service advances the stepper.
            if let order = app.orderService.order(withID: orderID),
               order.status != .selesai && order.status != .dibatalkan {
                app.orderService.startTracking(order.id)
            }
        }
        .navigationTitle("Status Pesanan")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 1) {
                    Text("Status Pesanan")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.textMuted)
                }
            }
        }
    }

    private var orderValue: Order? {
        app.orderService.order(withID: orderID)
    }

    private var subtitle: String {
        guard let order = orderValue else { return "" }
        return "\(order.displayID) · \(order.vendorName)"
    }

    private func successBanner(order: Order) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.9))
                    .frame(width: 34, height: 34)
                Image(systemName: "checkmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.success)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Pesanan terkirim")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.success)
                Text("Penjual akan segera mengonfirmasi pesananmu.")
                    .font(.system(size: 12))
                    .foregroundStyle(Color(hex: 0x166534))
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(Theme.successBg)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Theme.success.opacity(0.35), lineWidth: 1))
    }

    private func stepperCard(order: Order) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            OrderStepper(
                currentIndex: order.status.stepperIndex,
                titles: [
                    "Terkirim ke penjual",
                    "Disiapkan penjual",
                    "Jastipper menuju penjual",
                    "Diantar ke kamu",
                    "Selesai"
                ],
                captions: ["Disiapkan penjual": "Menunggu penjual menyiapkan pesananmu"]
            )
            .padding(16)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 3)
    }

    private func contactCards(order: Order) -> some View {
        VStack(spacing: 12) {
            ContactCard(
                icon: "shippingbox.fill",
                title: "\(order.vendorName) (Penjual)",
                caption: "Hubungi penjual soal pesananmu",
                onChat: {
                    app.router.push(.chat("chat-\(order.vendorID.replacingOccurrences(of: "vendor-", with: ""))"), on: app.selectedTab)
                },
                onCall: {}
            )
            ContactCard(
                icon: "shippingbox.fill",
                title: "\(order.jastipper.name) (Jastipper)",
                caption: "Akan mengantar pesananmu",
                onChat: {},
                onCall: {}
            )
        }
    }

    private func summaryBar(order: Order) -> some View {
        HStack {
            Text("\(order.itemCount) item · termasuk fee Jastipper")
                .font(.system(size: 13))
                .foregroundStyle(Color(hex: 0x334155))
            Spacer()
            Text(Fmt.rupiah(order.total))
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color(hex: 0x0F172A))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .background(Theme.tintBlue)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

private struct ContactCard: View {
    let icon: String
    let title: String
    let caption: String
    var onChat: () -> Void
    var onCall: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            IconTile(systemImage: icon, color: Theme.iconContainer, iconColor: Color(hex: 0xC2703D), size: 44, iconSize: 18)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color(hex: 0x0F172A))
                Text(caption)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textMuted)
            }
            Spacer()
            HStack(spacing: 8) {
                circleButton("bubble.left", action: onChat)
                circleButton("phone", action: onCall)
            }
        }
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 5, x: 0, y: 2)
    }

    private func circleButton(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color(hex: 0x0F172A))
                .frame(width: 38, height: 38)
                .overlay(Circle().strokeBorder(Theme.cardBorder, lineWidth: 1))
        }
    }
}

// MARK: - Permintaan Gagal (C6)

struct PermintaanGagalView: View {
    @Environment(AppEnvironment.self) private var app
    let context: FailureContext

    @State private var isRetrying = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 40)

            ZStack {
                Circle()
                    .fill(Theme.amberBg)
                    .frame(width: 96, height: 96)
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(Theme.warning)
            }

            Text("Permintaan gagal dikirim")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color(hex: 0x0F172A))
                .padding(.top, 18)

            Text("Koneksi terputus saat mengirim permintaan ke penjual. Pesananmu belum diproses dan kamu belum dikenai biaya.")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textMuted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.top, 10)

            Spacer()

            if isRetrying {
                ProgressView()
                    .padding(.bottom, 40)
            } else {
                Button {
                    retry()
                } label: {
                    Text("Coba Lagi")
                }
                .buttonStyle(FilledButtonStyle())

                Button {
                    app.router.resetToBeranda()
                    app.selectedTab = .beranda
                } label: {
                    Text("Kembali ke Beranda")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color(hex: 0x1E293B))
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                }
                .padding(.bottom, 16)
            }
        }
        .padding(.horizontal, 18)
        .navigationTitle("Status Pesanan")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 1) {
                    Text(context.headerTitle)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    if let subtitle = context.subtitle {
                        Text(subtitle)
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.textMuted)
                    }
                }
            }
        }
    }

    private func retry() {
        isRetrying = true
        Task {
            defer { isRetrying = false }
            switch context.kind {
            case .callVendor(let vendor):
                do {
                    try await app.vendorService.callVendor(vendor)
                    app.activeCallVendor = vendor
                    app.router.push(.panggilTerkirim(vendor), on: app.selectedTab)
                } catch {
                    // stays on the error screen; user can retry again
                }
            case .payment(let amount, let vendor):
                do {
                    try await app.paymentService.charge(amount: amount, method: .gopay, card: nil)
                    let items = app.cartItems
                    let order = app.orderService.placeOrder(vendor: vendor, items: items, jastipper: MockData.shadowMilk)
                    app.clearCart()
                    app.router.push(.orderStatus(order.id), on: app.selectedTab)
                } catch {
                    // stays on the error screen; user can retry again
                }
            }
        }
    }
}

// MARK: - Riwayat Pesanan (C2)

struct RiwayatPesananView: View {
    @Environment(AppEnvironment.self) private var app
    @State private var filter: HistoryFilter = .berjalan

    enum HistoryFilter: String, CaseIterable {
        case berjalan = "Berjalan"
        case selesai = "Selesai"
        case dibatalkan = "Dibatalkan"

        func matches(_ status: OrderStatus) -> Bool {
            switch self {
            case .berjalan: return status != .selesai && status != .dibatalkan
            case .selesai: return status == .selesai
            case .dibatalkan: return status == .dibatalkan
            }
        }
    }

    var body: some View {
        let orders = app.orderService.orders
        ZStack {
            Theme.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    filterChips

                    if filter == .berjalan, hasRunning(orders) {
                        ForEach(orders.filter { filter.matches($0.status) }) { order in
                            HistoryCard(order: order, showDivider: false)
                        }
                        Text("SEBELUMNYA")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Theme.textMuted)
                            .padding(.top, 4)
                        pastOrders(orders)
                    } else {
                        ForEach(orders.filter { filter.matches($0.status) }) { order in
                            HistoryCard(order: order, showDivider: false)
                        }
                        if orders.filter({ filter.matches($0.status) }).isEmpty {
                            EmptyStateView(
                                systemImage: "shippingbox",
                                title: "Belum ada pesanan",
                                caption: "Pesanan dengan status ini akan muncul di sini."
                            )
                        }
                    }
                }
                .padding(18)
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle("Riwayat Pesanan")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 1) {
                    Text("Riwayat Pesanan")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    Text("Pesanan berjalan & selesai")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.textMuted)
                }
            }
        }
    }

    private func hasRunning(_ orders: [Order]) -> Bool {
        orders.contains { HistoryFilter.berjalan.matches($0.status) }
    }

    private func pastOrders(_ orders: [Order]) -> some View {
        ForEach(orders.filter { $0.status == .selesai || $0.status == .dibatalkan }) { order in
            HistoryCard(order: order, showDivider: true)
        }
    }

    private var filterChips: some View {
        HStack(spacing: 10) {
            ForEach(HistoryFilter.allCases, id: \.self) { chip in
                let isActive = filter == chip
                Button {
                    withAnimation(.easeOut(duration: 0.15)) {
                        filter = chip
                    }
                } label: {
                    Text(chip.rawValue)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(isActive ? .white : Theme.textMuted)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(isActive ? Theme.primary : Color.white)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule().strokeBorder(isActive ? .clear : Theme.cardBorder, lineWidth: 1)
                        )
                }
            }
        }
    }
}

private struct HistoryCard: View {
    @Environment(AppEnvironment.self) private var app
    let order: Order
    var showDivider: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                IconTile(systemImage: "shippingbox.fill", color: Theme.iconContainer, iconColor: Color(hex: 0xC2703D), size: 48, iconSize: 18)
                VStack(alignment: .leading, spacing: 3) {
                    Text(order.vendorName)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    Text("\(order.displayID) · \(order.itemCount) item · \(Fmt.chatTimestamp(order.placedAt))")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textMuted)
                }
                Spacer()
                StatusPill(style: order.status.pillStyle)
            }

            HStack {
                Text(Fmt.rupiah(order.status == .dibatalkan ? 0 : order.total))
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color(hex: 0x0F172A))
                Spacer()
                if order.status != .dibatalkan {
                    Button {
                        if order.status == .selesai {
                            reOrder()
                        } else {
                            app.router.push(.orderStatus(order.id), on: app.selectedTab)
                        }
                    } label: {
                        Text(order.status == .selesai ? "Pesan Lagi" : "Lihat Status")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Theme.primary)
                    }
                }
            }
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 5, x: 0, y: 2)
    }

    private func reOrder() {
        guard let vendor = app.vendorService.vendor(withID: order.vendorID) else { return }
        app.clearCart()
        for item in order.items {
            app.addToCart(
                MenuItem(
                    id: item.itemID,
                    vendorID: order.vendorID,
                    name: item.name,
                    detail: item.detail,
                    price: item.price,
                    unit: item.unit,
                    inStock: true,
                    category: "Makanan"
                ),
                vendor: vendor
            )
        }
        app.router.push(.vendorMenu(vendor), on: app.selectedTab)
    }
}

// MARK: - Pesanan tab

struct PesananTabView: View {
    @Environment(AppEnvironment.self) private var app
    @State private var filter: RiwayatPesananView.HistoryFilter = .berjalan

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            VStack(spacing: 12) {
                VStack(spacing: 10) {
                    Text("Pesanan")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                        .frame(maxWidth: .infinity, alignment: .leading)

                    HStack(spacing: 10) {
                        ForEach(RiwayatPesananView.HistoryFilter.allCases, id: \.self) { chip in
                            let isActive = filter == chip
                            Button {
                                filter = chip
                            } label: {
                                Text(chip.rawValue)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(isActive ? .white : Theme.textMuted)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(isActive ? Theme.primary : Color.white)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 18)

                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(app.orderService.orders.filter { filter.matches($0.status) }) { order in
                            OrderSummaryCard(order: order) {
                                app.router.push(.orderStatus(order.id), on: .pesanan)
                            }
                        }
                        if app.orderService.orders.filter({ filter.matches($0.status) }).isEmpty {
                            EmptyStateView(
                                systemImage: "shippingbox",
                                title: "Belum ada pesanan",
                                caption: "Pesanan dengan status ini akan muncul di sini."
                            )
                            .padding(.top, 40)
                        }
                    }
                    .padding(18)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

private struct OrderSummaryCard: View {
    @Environment(AppEnvironment.self) private var app
    let order: Order
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                IconTile(systemImage: "shippingbox.fill", color: Theme.iconContainer, iconColor: Color(hex: 0xC2703D), size: 48, iconSize: 18)
                VStack(alignment: .leading, spacing: 3) {
                    Text(order.vendorName)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    Text("\(order.displayID) · \(order.itemCount) item · \(Fmt.chatTimestamp(order.placedAt))")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textMuted)
                }
                Spacer()
                StatusPill(style: order.status.pillStyle)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color(hex: 0x94A3B8))
            }
            .padding(14)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.06), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}
