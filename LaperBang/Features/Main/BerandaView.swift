import CoreLocation
import SwiftUI

// MARK: - Beranda (C0.4)

struct BerandaView: View {
    @Environment(AppEnvironment.self) private var app
    @State private var searchText = ""
    @State private var promoPage = 0

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    SearchBar(text: $searchText)
                    promoBanner
                    categoryGrid
                    nearbySection
                    recommendationSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle("")
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: Sections

    private var header: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 10)
                .fill(Theme.primary)
                .frame(width: 38, height: 38)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                )
            Text("Hi \(app.session.user?.name ?? "Axel Sanjiro")")
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(Color(hex: 0x0F172A))
            Spacer()
            Button {
                app.router.push(.inbox, on: .beranda)
            } label: {
                bellOrMessageIcon(systemName: "ellipsis.message", badge: app.unreadChatCount > 0)
            }
            Button {
                app.router.push(.notifikasi, on: .beranda)
            } label: {
                bellOrMessageIcon(systemName: "bell", badge: app.unreadNotifications > 0)
            }
        }
    }

    private func bellOrMessageIcon(systemName: String, badge: Bool) -> some View {
        Image(systemName: systemName)
            .font(.system(size: 18, weight: .medium))
            .foregroundStyle(Theme.primary)
            .overlay(alignment: .topTrailing) {
                if badge {
                    Circle()
                        .fill(Theme.danger)
                        .frame(width: 8, height: 8)
                        .offset(x: 3, y: -2)
                }
            }
            .padding(.trailing, 6)
            .padding(.top, 2)
    }

    private var promoBanner: some View {
        VStack(spacing: 8) {
            TabView(selection: $promoPage) {
                promoCard(
                    title: "Pengen Batagor?",
                    caption: "Banyak pilihan jajan tradisional.\nTinggal di map, langsung sikat!",
                    colors: [Color(hex: 0x1D4ED8), Color(hex: 0x3B82F6)]
                )
                .tag(0)
                promoCard(
                    title: "Pengen Es Doger?",
                    caption: "Es doger segar, ngeri ngeri sedap!\nSirup di map, langsung pesan!",
                    colors: [Color(hex: 0x15803D), Color(hex: 0x22C55E)]
                )
                .tag(1)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 108)
            .clipShape(RoundedRectangle(cornerRadius: 14))

            HStack(spacing: 6) {
                ForEach(0..<2, id: \.self) { index in
                    Circle()
                        .fill(index == promoPage ? Theme.primary : Color(hex: 0xCBD5E1))
                        .frame(width: 7, height: 7)
                        .onTapGesture { withAnimation { promoPage = index } }
                }
            }
        }
    }

    private func promoCard(title: String, caption: String, colors: [Color]) -> some View {
        ZStack(alignment: .leading) {
            LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                    Text(caption)
                        .font(.system(size: 10))
                        .foregroundStyle(.white.opacity(0.9))
                        .lineSpacing(3)
                }
                Spacer()
                Image(systemName: "fork.knife.circle.fill")
                    .font(.system(size: 54))
                    .foregroundStyle(.white.opacity(0.25))
                    .padding(.trailing, -14)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
        }
    }

    private let categories: [(label: String, icon: String)] = [
        ("Makanan Berat", "fork.knife"),
        ("Minuman", "cup.and.saucer.fill"),
        ("Cemilan", "cookie.fill"),
        ("Makanan Manis", "birthday.cake")
    ]

    private var categoryGrid: some View {
        HStack(spacing: 14) {
            ForEach(categories, id: \.label) { category in
                VStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Theme.tintBlue)
                        .frame(width: 62, height: 56)
                        .overlay(
                            Image(systemName: category.icon)
                                .font(.system(size: 21, weight: .semibold))
                                .foregroundStyle(Theme.primary)
                        )
                    Text(category.label)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color(hex: 0x0F172A))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.top, 4)
    }

    private var nearbySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Jajanan di Sekitar")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color(hex: 0x0F172A))

            ZStack(alignment: .topLeading) {
                VendorMapView(
                    config: .discovery(vendors: app.vendorService.allVendors()) { vendor in
                        app.router.push(vendor.isOpen ? Route.vendorSummary(vendor) : Route.vendorInactive(vendor), on: .beranda)
                    }
                )
                .frame(height: 170)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .allowsHitTesting(true)

                LegendChips()
                    .padding(10)
            }
        }
    }

    private var recommendationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Rekomendasi Jajan")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color(hex: 0x0F172A))

            ForEach(app.vendorService.allVendors()) { vendor in
                RecommendationRow(vendor: vendor) {
                    app.router.push(vendor.isOpen ? Route.vendorSummary(vendor) : Route.vendorInactive(vendor), on: .beranda)
                }
            }
        }
    }
}

private struct RecommendationRow: View {
    let vendor: Vendor
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                IconTile(
                    systemImage: vendor.pin == .minuman ? "cup.and.saucer.fill" : "fork.knife",
                    color: vendor.pin == .minuman ? Theme.tileAmber : Theme.tileRed,
                    size: 52
                )
                VStack(alignment: .leading, spacing: 5) {
                    Text(vendor.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    HStack(spacing: 8) {
                        HStack(spacing: 3) {
                            Image(systemName: "mappin")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(Theme.primary)
                            Text("\(vendor.distanceMeters) m")
                                .font(.system(size: 12))
                                .foregroundStyle(Color(hex: 0x475569))
                        }
                        if vendor.isOpen {
                            StatusPill(style: .success("Buka"))
                        } else {
                            StatusPill(style: .neutral("Sedang tutup"))
                        }
                    }
                    Text(Fmt.rupiah(vendor.startPrice))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color(hex: 0x94A3B8))
            }
            .padding(12)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }
}
