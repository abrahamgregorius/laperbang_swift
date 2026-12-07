import SwiftUI

// MARK: - Detail Vendor (C0.7)

struct VendorDetailView: View {
    @Environment(AppEnvironment.self) private var app
    let vendor: Vendor
    let navigationActive: Bool

    @State private var expandedDescription = false

    var body: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                VendorMapView(config: .discovery(vendors: [vendor]))
                    .frame(height: 120)
                    .ignoresSafeArea(edges: .top)

                sheet
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationTitle("")
    }

    private var sheet: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                DragIndicator()

                HStack(alignment: .center, spacing: 10) {
                    Text(vendor.name)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    StatusPill(style: vendor.isOpen ? .success("Buka") : .neutral("Sedang tutup"))
                    Spacer()
                    if navigationActive {
                        Button {
                            app.router.resetToBeranda()
                            app.selectedTab = .beranda
                        } label: {
                            Text("Berhenti")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 9)
                                .background(Theme.danger)
                                .clipShape(Capsule())
                        }
                    }
                }

                VendorCard(vendor: vendor)
                StartPriceCard(vendor: vendor)

                Button {
                    app.router.push(.chat("chat-\(vendor.id.replacingOccurrences(of: "vendor-", with: ""))"), on: app.selectedTab)
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "bubble.left.fill")
                            .font(.system(size: 14, weight: .semibold))
                        Text("Chat Vendor")
                    }
                }
                .buttonStyle(FilledButtonStyle())

                VStack(alignment: .leading, spacing: 8) {
                    Text("Deskripsi")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    Text(vendor.vendorDescription)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textMuted)
                        .lineLimit(expandedDescription ? nil : 2)
                    Button {
                        expandedDescription.toggle()
                    } label: {
                        Text(expandedDescription ? "Tutup" : "Baca selengkapnya…")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Theme.primary)
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Bisa dipesan")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            ForEach(app.vendorService.menu(forVendorID: vendor.id).prefix(4)) { item in
                                MenuPreviewCard(item: item, vendor: vendor)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Review Pembeli")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(Color(hex: 0x0F172A))
                        Spacer()
                        Button {
                            // Full review list lands here once the backend exposes it.
                        } label: {
                            Text("Lihat Semua")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(Theme.primary)
                        }
                    }

                    ForEach(app.vendorService.reviews(forVendorID: vendor.id)) { review in
                        ReviewCard(review: review)
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 4)
            .padding(.bottom, 28)
        }
        .background(Color.white)
        .clipShape(RoundedCorners(radius: 24))
        .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: -4)
        .ignoresSafeArea(edges: .bottom)
    }
}

/// Horizontal "Bisa dipesan" card with Habis state.
private struct MenuPreviewCard: View {
    @Environment(AppEnvironment.self) private var app
    let item: MenuItem
    let vendor: Vendor

    var body: some View {
        Button {
            guard item.inStock else { return }
            app.router.push(.vendorMenu(vendor), on: app.selectedTab)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                IconTile(systemImage: "fork.knife", color: Theme.tileRed, size: 96, iconSize: 32, cornerRadius: 14)
                    .opacity(item.inStock ? 1 : 0.55)
                    .overlay(alignment: .center) {
                        if !item.inStock {
                            StatusPill(style: .dark("Habis"))
                        }
                    }
                Text(item.name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(item.inStock ? Color(hex: 0x0F172A) : Theme.textMuted)
                Text("\(Fmt.rupiah(item.price))/\(item.unit.lowercased())")
                    .font(.system(size: 13))
                    .foregroundStyle(item.inStock ? Color(hex: 0x0F172A) : Theme.textMuted)
            }
            .frame(width: 110)
        }
        .buttonStyle(.plain)
    }
}

private struct ReviewCard: View {
    let review: Review

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(Theme.primary)
                Text(review.author)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color(hex: 0x0F172A))
            }
            Text("“\(review.text)”")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color(hex: 0x0F172A))
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.tintBlue)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Vendor Tidak Aktif (C4)

struct VendorInactiveView: View {
    @Environment(AppEnvironment.self) private var app
    let vendor: Vendor

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                card
                similarSection
            }
            .padding(20)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle(vendor.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 0) {
                    Text(vendor.name)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    Text("Vendor")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.textMuted)
                }
            }
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                IconTile(systemImage: "shippingbox.fill", color: Theme.tileRed, size: 56)
                VStack(alignment: .leading, spacing: 5) {
                    Text(vendor.name)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    Text("\(vendor.address) · \(vendor.distanceMeters) m")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textMuted)
                        .lineLimit(1)
                }
                Spacer()
                StatusPill(style: .neutral("Sedang tutup"))
            }

            HStack(spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.warning)
                Text("\(vendor.name) belum berjualan hari ini, jadi belum bisa dipesan.")
                    .font(.system(size: 13))
                    .foregroundStyle(Color(hex: 0x92400E))
            }
            .padding(12)
            .background(Theme.amberBg)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Button {
                // disabled by design
            } label: {
                Text("Pesan Tidak Tersedia")
            }
            .buttonStyle(FilledButtonStyle(color: Color(hex: 0xE2E8F0), textColor: Theme.textMuted))
            .disabled(true)
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.07), radius: 7, x: 0, y: 3)
    }

    private var similarSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Vendor serupa yang sedang buka")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color(hex: 0x0F172A))

            ForEach(app.vendorService.similarOpenVendors(to: vendor).prefix(3)) { similar in
                Button {
                    app.router.push(.vendorSummary(similar), on: app.selectedTab)
                } label: {
                    HStack(spacing: 12) {
                        IconTile(systemImage: "shippingbox.fill", color: Theme.tileAmber, size: 46)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(similar.name)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Color(hex: 0x0F172A))
                            Text("\(similar.distanceMeters) m · \(similar.categories.joined(separator: ", "))")
                                .font(.system(size: 12))
                                .foregroundStyle(Theme.textMuted)
                        }
                        Spacer()
                        StatusPill(style: .success("Buka"))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color(hex: 0x94A3B8))
                    }
                    .padding(12)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Theme.cardBorder, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
    }
}
