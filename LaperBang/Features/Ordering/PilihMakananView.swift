import SwiftUI

// MARK: - Pilih Makanan (C0.8)

struct PilihMakananView: View {
    @Environment(AppEnvironment.self) private var app
    let vendor: Vendor

    @State private var selectedFilter: String?
    @State private var isFavorite = false

    private var menuItems: [MenuItem] {
        let items = app.vendorService.menu(forVendorID: vendor.id)
        guard let selectedFilter else { return items }
        return items.filter { $0.category == selectedFilter }
    }

    private var filterChips: [String?] {
        var chips: [String?] = [nil]
        let categories = app.vendorService.menu(forVendorID: vendor.id).map(\.category)
        chips.append(contentsOf: Set(categories).sorted())
        return chips
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Theme.background.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    statsRow
                    verifiedBanner
                    filterChipsRow
                    menuList
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 110)
            }
            .scrollIndicators(.hidden)

            if app.cartCount > 0 {
                stickyCartBar
            }
        }
        .navigationTitle(vendor.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isFavorite.toggle()
                    if isFavorite {
                        app.favoriteVendorIDs.insert(vendor.id)
                    } else {
                        app.favoriteVendorIDs.remove(vendor.id)
                    }
                } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(isFavorite ? Theme.danger : Color(hex: 0x0F172A))
                        .frame(width: 36, height: 36)
                        .background(Color.white)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
                }
            }
        }
    }

    private var statsRow: some View {
        HStack(spacing: 0) {
            stat(icon: "star.fill", text: "\(String(format: "%.1f", vendor.rating))(\(vendor.ratingCount)+)")
            stat(icon: "clock.fill", text: "15 mnt")
            stat(icon: "shippingbox.fill", text: "Moving")
        }
    }

    private func stat(icon: String, text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.primary)
            Text(text)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color(hex: 0x0F172A))
        }
        .frame(maxWidth: .infinity)
    }

    private var verifiedBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Theme.success)
            Text("Produk di jajan ini sudah diverifikasi oleh tim LaperBang")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color(hex: 0x166534))
        }
        .padding(12)
        .background(Theme.successBg)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var filterChipsRow: some View {
        HStack(spacing: 10) {
            ForEach(filterChips, id: \.self) { chip in
                let label = chip ?? "Semua"
                let isActive = selectedFilter == chip
                Button {
                    withAnimation(.easeOut(duration: 0.15)) {
                        selectedFilter = chip
                    }
                } label: {
                    Text(label)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(isActive ? .white : Theme.textMuted)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 9)
                        .background(isActive ? Theme.primary : Color(hex: 0xE2E8F0))
                        .clipShape(Capsule())
                }
            }
        }
    }

    private var menuList: some View {
        VStack(spacing: 12) {
            ForEach(menuItems) { item in
                MenuRow(item: item) {
                    app.addToCart(item, vendor: vendor)
                }
            }
        }
        .padding(16)
        .background(Color(hex: 0xEAF1FB))
        .clipShape(RoundedCorners(radius: 20))
    }

    private var stickyCartBar: some View {
        Button {
            app.router.push(.pesananKamu(vendor), on: app.selectedTab)
        } label: {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(.white)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: "shippingbox")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(Theme.primary)
                    )
                VStack(alignment: .leading, spacing: 2) {
                    Text("Lihat Pesananku")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                    Text("\(app.cartCount) Item")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.85))
                }
                Spacer()
                Text("Total: \(Fmt.rupiah(app.cartSubtotal))")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Theme.primary)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.18), radius: 10, x: 0, y: 4)
        }
        .padding(.horizontal, 18)
        .padding(.bottom, 12)
    }
}

// MARK: - Menu row

private struct MenuRow: View {
    let item: MenuItem
    let onAdd: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            IconTile(
                systemImage: "cup.and.saucer.fill",
                color: Theme.iconContainer,
                iconColor: Color(hex: 0xC2703D),
                size: 56
            )
            .opacity(item.inStock ? 1 : 0.55)

            VStack(alignment: .leading, spacing: 3) {
                Text(item.name)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(item.inStock ? Color(hex: 0x0F172A) : Theme.textMuted)
                Text(item.detail)
                    .font(.system(size: 12))
                    .foregroundStyle(item.inStock ? Color(hex: 0x475569) : Theme.textMuted)
                Text("\(Fmt.rupiah(item.price))/\(item.unit)")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(item.inStock ? Theme.success : Theme.textMuted)
            }
            Spacer(minLength: 0)

            if item.inStock {
                AddButton(action: onAdd)
            } else {
                StatusPill(style: .dark("Habis"))
            }
        }
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .opacity(item.inStock ? 1 : 0.6)
    }
}

// MARK: - Pesanan Kamu (C0.9)

struct PesananKamuView: View {
    @Environment(AppEnvironment.self) private var app
    let vendor: Vendor

    @State private var showPaymentMethods = false
    @State private var isFavorite = false

    private let jastipper = MockData.shadowMilk

    var body: some View {
        ZStack(alignment: .bottom) {
            Theme.background.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    jastipperSection
                    itemsSection
                    summarySection
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)
                .padding(.bottom, 110)
            }
            .scrollIndicators(.hidden)

            PrimaryButton(title: "Bayar") {
                showPaymentMethods = true
            }
            .disabled(app.cartItems.isEmpty)
            .opacity(app.cartItems.isEmpty ? 0.5 : 1)
            .padding(.horizontal, 18)
            .padding(.bottom, 14)
        }
        .navigationTitle("Pesanan Kamu")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isFavorite.toggle()
                } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(isFavorite ? Theme.danger : Color(hex: 0x0F172A))
                        .frame(width: 36, height: 36)
                        .background(Color.white)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
                }
            }
        }
        .sheet(isPresented: $showPaymentMethods) {
            PaymentMethodSheet(vendor: vendor)
        }
    }

    private var jastipperSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Jastipper")
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(Color(hex: 0x0F172A))

            HStack(spacing: 12) {
                ZStack(alignment: .topTrailing) {
                    AvatarCircle(size: 48)
                    Circle()
                        .fill(Theme.primary)
                        .frame(width: 10, height: 10)
                        .offset(x: 2, y: -2)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(jastipper.name)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    Text(jastipper.deliveries)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textMuted)
                }
                Spacer()
                Button {
                    // Chat with the Jastipper (same room component).
                } label: {
                    Image(systemName: "bubble.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Theme.primary)
                        .frame(width: 38, height: 38)
                        .overlay(Circle().strokeBorder(Theme.cardBorder, lineWidth: 1))
                }
            }
            .padding(12)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: .black.opacity(0.06), radius: 5, x: 0, y: 2)
        }
    }

    private var itemsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pesanan Kamu (\(app.cartItems.count) Items)")
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(Color(hex: 0x0F172A))

            VStack(spacing: 12) {
                ForEach(app.cartItems) { item in
                    HStack(spacing: 12) {
                        IconTile(
                            systemImage: "cup.and.saucer.fill",
                            color: Theme.iconContainer,
                            iconColor: Color(hex: 0xC2703D),
                            size: 56
                        )
                        VStack(alignment: .leading, spacing: 3) {
                            Text(item.name)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(Color(hex: 0x0F172A))
                            Text(item.detail)
                                .font(.system(size: 12))
                                .foregroundStyle(Theme.textMuted)
                            Text(Fmt.rupiah(item.lineTotal))
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(Theme.success)
                        }
                        Spacer()
                        QuantityStepper(
                            quantity: item.quantity,
                            onIncrement: { app.increment(itemID: item.itemID) },
                            onDecrement: { app.decrement(itemID: item.itemID) }
                        )
                    }
                    .padding(12)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .shadow(color: .black.opacity(0.06), radius: 5, x: 0, y: 2)
                }

                if app.cartItems.isEmpty {
                    Text("Belum ada item. Kembali ke menu untuk memilih jajanmu.")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textMuted)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                }
            }
        }
    }

    private var summarySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Rincian")
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(Color(hex: 0x0F172A))

            VStack(alignment: .leading, spacing: 10) {
                ForEach(app.cartItems) { item in
                    HStack {
                        Text("\(item.name) (\(item.quantity)\(item.unit.lowercased()))")
                            .font(.system(size: 13))
                            .foregroundStyle(Color(hex: 0x334155))
                        Spacer()
                        Text(Fmt.rupiah(item.lineTotal))
                            .font(.system(size: 13))
                            .foregroundStyle(Color(hex: 0x334155))
                    }
                }

                Rectangle().fill(Color(hex: 0xE2E8F0)).frame(height: 1)

                feeRow(label: "Jastipper Fee", amount: Fee.jastipper)
                feeRow(label: "Admin Fee", amount: Fee.admin)

                Rectangle().fill(Color(hex: 0xE2E8F0)).frame(height: 1)

                HStack {
                    Text("Total")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    Spacer()
                    Text(Fmt.rupiah(app.cartTotal))
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                }
            }
        }
    }

    private func feeRow(label: String, amount: Int) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13))
                .foregroundStyle(Color(hex: 0x334155))
            Spacer()
            Text(Fmt.rupiah(amount))
                .font(.system(size: 13))
                .foregroundStyle(Color(hex: 0x334155))
        }
    }
}
