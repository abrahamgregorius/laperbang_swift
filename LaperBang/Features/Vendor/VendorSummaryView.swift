import SwiftUI

// MARK: - Shared pieces

/// Back button in a bordered circle, used on map & order screens.
struct CircleBackButton: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "arrow.left")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color(hex: 0x0F172A))
                .frame(width: 40, height: 40)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
        }
    }
}

/// Vendor identity card (photo tile, status, address, distance, likes).
struct VendorCard: View {
    let vendor: Vendor

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            IconTile(systemImage: "fork.knife", color: Theme.tileRed, size: 82, iconSize: 30, cornerRadius: 16)

            VStack(alignment: .leading, spacing: 10) {
                StatusPill(style: vendor.isOpen ? .success("Buka") : .neutral("Sedang tutup"))

                infoRow(icon: "mappin.circle.fill", text: vendor.address)
                infoRow(icon: "point.topleft.down.curvedto.point.bottomright.up.fill", text: ": \(vendor.distanceMeters)m")
                infoRow(icon: "hand.thumbsup.circle.fill", text: ": \(vendor.likes) Orang Suka ini")
            }
            Spacer(minLength: 0)
        }
    }

    private func infoRow(icon: String, text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.primary)
                .frame(width: 20)
            Text(text)
                .font(.system(size: 13))
                .foregroundStyle(Color(hex: 0x334155))
                .lineLimit(1)
            Spacer(minLength: 0)
        }
    }
}

/// "Mulai Dari … / Review" split card.
struct StartPriceCard: View {
    let vendor: Vendor

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Mulai Dari:")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(hex: 0x0F172A))
                Text("\(Fmt.rupiah(vendor.startPrice))/porsi")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color(hex: 0x0F172A))
            }
            Rectangle()
                .fill(Color(hex: 0xCBD5E1))
                .frame(width: 1, height: 40)
                .padding(.horizontal, 18)
            VStack(alignment: .leading, spacing: 6) {
                Text("Review")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textMuted)
                ReviewDots()
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(Theme.tintBlue)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Ringkasan Vendor (C0.5)

struct VendorSummaryView: View {
    @Environment(AppEnvironment.self) private var app
    let vendor: Vendor

    @State private var searchText = ""
    @State private var showCallSheet = false
    @State private var callInProgress = false

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                VendorMapView(config: .discovery(vendors: app.vendorService.allVendors()) { _ in })
                    .ignoresSafeArea()

                mapOverlay
                    .frame(maxHeight: .infinity, alignment: .top)

                sheet
                    .frame(height: geo.size.height * 0.68)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .ignoresSafeArea(edges: .bottom)
        .sheet(isPresented: $showCallSheet) {
            PanggilanTerkirimSheet(vendor: vendor)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }

    private var mapOverlay: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                CircleBackButton()
                SearchBar(text: $searchText)
            }
            LegendChips()
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }

    private var sheet: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                DragIndicator()
                    .padding(.bottom, 2)

                HStack(alignment: .center) {
                    Text(vendor.name)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    Spacer()
                    Button {
                        app.router.push(.navigasiVendor(vendor), on: .beranda)
                    } label: {
                        Text("Navigasi")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 9)
                            .background(Theme.primary)
                            .clipShape(Capsule())
                    }
                    Button {
                        if vendor.isOpen {
                            app.router.push(.vendorMenu(vendor), on: .beranda)
                        } else {
                            app.router.push(.vendorInactive(vendor), on: .beranda)
                        }
                    } label: {
                        Text("Order")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 9)
                            .background(Color(hex: 0xF59E0B))
                            .clipShape(Capsule())
                    }
                }

                VendorCard(vendor: vendor)
                StartPriceCard(vendor: vendor)

                HStack(spacing: 12) {
                    OutlinePrimaryButton(title: "Panggil Vendor", systemImage: "megaphone.fill") {
                        callVendor()
                    }
                    .disabled(callInProgress)
                    Button {
                        app.router.push(.chat("chat-\(vendor.id.replacingOccurrences(of: "vendor-", with: ""))"), on: .beranda)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "bubble.left.fill")
                                .font(.system(size: 14, weight: .semibold))
                            Text("Chat Vendor")
                        }
                    }
                    .buttonStyle(FilledButtonStyle())
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Deskripsi")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    Text(vendor.vendorDescription)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textMuted)
                        .lineLimit(3)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 6)
            .padding(.bottom, 28)
        }
        .frame(maxHeight: .infinity)
        .background(Color.white)
        .clipShape(RoundedCorners(radius: 24))
        .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: -4)
    }

    private func callVendor() {
        callInProgress = true
        Task {
            defer { callInProgress = false }
            do {
                try await app.vendorService.callVendor(vendor)
                app.activeCallVendor = vendor
                showCallSheet = true
            } catch {
                app.router.push(.gagal(FailureContext(kind: .callVendor(vendor))), on: .beranda)
            }
        }
    }
}

// MARK: - Rounded top corners helper

struct RoundedCorners: Shape {
    var radius: CGFloat = 20

    func path(in rect: CGRect) -> Path {
        Path(roundedRect: rect, cornerRadii: RectangleCornerRadii(topLeading: radius, topTrailing: radius))
    }
}

// MARK: - Panggilan Terkirim sheet (C0.5a)

struct PanggilanTerkirimSheet: View {
    @Environment(AppEnvironment.self) private var app
    @Environment(\.dismiss) private var dismiss
    let vendor: Vendor

    var body: some View {
        VStack(spacing: 16) {
            DragIndicator()

            ZStack {
                Circle()
                    .fill(Theme.tintBlue)
                    .frame(width: 76, height: 76)
                Image(systemName: "megaphone.fill")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(Theme.primary)
            }
            .padding(.top, 18)

            Text("Panggilan Terkirim")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color(hex: 0x0F172A))

            Text("\(vendor.name) sudah kami beri tahu dan akan menuju lokasimu. Kami kabari saat vendor mulai berjalan.")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textMuted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)

            StatusPill(style: .amberChip("Menunggu konfirmasi vendor"))
                .padding(.top, 4)

            VStack(spacing: 12) {
                Button {
                    dismiss()
                    app.activeCallVendor = nil
                    app.router.push(.navigasiVendor(vendor), on: .beranda)
                } label: {
                    Text("Lihat Posisi Vendor")
                }
                .buttonStyle(FilledButtonStyle())

                Button {
                    dismiss()
                    app.activeCallVendor = nil
                } label: {
                    Text("Batalkan Panggilan")
                }
                .buttonStyle(OutlineButtonStyle())
            }
            .padding(.top, 10)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 32)
    }
}

/// Full-route variant (used when retrying a failed vendor call succeeds).
struct PanggilanTerkirimRouteView: View {
    let vendor: Vendor

    var body: some View {
        PanggilanTerkirimSheet(vendor: vendor)
    }
}

// MARK: - Navigasi ke Vendor (C0.6)

struct NavigasiVendorView: View {
    @Environment(AppEnvironment.self) private var app
    let vendor: Vendor

    @State private var expandedDescription = false

    var body: some View {
        ZStack(alignment: .bottom) {
            VendorMapView(config: .navigation(vendor: vendor))
                .ignoresSafeArea(edges: .top)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    DragIndicator()

                    HStack {
                        Text(vendor.name)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(Color(hex: 0x0F172A))
                        Spacer()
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

                    VendorCard(vendor: vendor)
                    StartPriceCard(vendor: vendor)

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
                        Text("Serupa")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(Color(hex: 0x0F172A))
                        ForEach(app.vendorService.similarOpenVendors(to: vendor).prefix(2)) { similar in
                            SimilarVendorRow(vendor: similar)
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 6)
                .padding(.bottom, 24)
            }
            .frame(maxHeight: 470)
            .background(Color.white)
            .clipShape(RoundedCorners(radius: 24))
            .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: -4)
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationTitle("")
    }
}

struct SimilarVendorRow: View {
    @Environment(AppEnvironment.self) private var app
    let vendor: Vendor

    var body: some View {
        Button {
            app.router.push(.vendorSummary(vendor), on: app.selectedTab)
        } label: {
            HStack(spacing: 12) {
                IconTile(
                    systemImage: vendor.pin == .minuman ? "cup.and.saucer.fill" : "fork.knife",
                    color: Theme.tileAmber,
                    size: 46
                )
                VStack(alignment: .leading, spacing: 3) {
                    Text(vendor.name)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    Text("\(vendor.distanceMeters) m · \(vendor.categories.joined(separator: ", "))")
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
