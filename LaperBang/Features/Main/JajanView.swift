import CoreLocation
import SwiftUI

// MARK: - Jajan tab (C5 Lokasi Tidak Terdeteksi + discovery)

struct JajanView: View {
    @Environment(AppEnvironment.self) private var app
    @State private var searchText = ""
    @State private var showManualPicker = false

    var body: some View {
        ZStack(alignment: .bottom) {
            VendorMapView(
                config: .discovery(vendors: app.vendorService.allVendors()) { vendor in
                    app.router.push(vendor.isOpen ? Route.vendorSummary(vendor) : Route.vendorInactive(vendor), on: .jajan)
                },
                userCoordinate: app.location.displayCoordinate ?? MockData.userCoordinate
            )
            .ignoresSafeArea(edges: .top)

            VStack(alignment: .leading, spacing: 10) {
                SearchBar(text: $searchText)
                LegendChips()
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)

            if app.location.hasUsableLocation {
                nearbyList
            } else {
                locationSheet
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationTitle("")
        .sheet(isPresented: $showManualPicker) {
            ManualLocationPicker { coordinate in
                app.location.setManualLocation(coordinate)
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }

    // MARK: Discovery list (once location resolves)

    private var nearbyList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Jajanan di Sekitar")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color(hex: 0x0F172A))

                ForEach(app.vendorService.allVendors()) { vendor in
                    Button {
                        app.router.push(vendor.isOpen ? Route.vendorSummary(vendor) : Route.vendorInactive(vendor), on: .jajan)
                    } label: {
                        HStack(spacing: 12) {
                            IconTile(
                                systemImage: vendor.pin == .minuman ? "cup.and.saucer.fill" : "fork.knife",
                                color: vendor.pin == .minuman ? Theme.tileAmber : Theme.tileRed,
                                size: 48
                            )
                            VStack(alignment: .leading, spacing: 3) {
                                Text(vendor.name)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(Color(hex: 0x0F172A))
                                Text("\(vendor.distanceMeters) m · \(vendor.categories.joined(separator: ", "))")
                                    .font(.system(size: 12))
                                    .foregroundStyle(Theme.textMuted)
                            }
                            Spacer()
                            if vendor.isOpen {
                                StatusPill(style: .success("Buka"))
                            } else {
                                StatusPill(style: .neutral("Sedang tutup"))
                            }
                        }
                        .padding(14)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: .black.opacity(0.06), radius: 5, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(18)
            .padding(.bottom, 90)
        }
        .frame(maxHeight: .infinity)
        .background(Color.white)
        .clipShape(RoundedCorners(radius: 24))
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: -4)
    }

    // MARK: Lokasi Tidak Terdeteksi (C5)

    private var locationSheet: some View {
        VStack(spacing: 16) {
            DragIndicator()

            ZStack {
                Circle()
                    .fill(Theme.amberBg)
                    .frame(width: 84, height: 84)
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(Theme.warning)
            }
            .padding(.top, 8)

            Text("Lokasi tidak terdeteksi")
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(Color(hex: 0x0F172A))

            Text("Aktifkan lokasi agar kami bisa menampilkan jajanan di sekitarmu.")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textMuted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)

            VStack(spacing: 12) {
                Button {
                    app.location.activate()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 14, weight: .semibold))
                        Text("Aktifkan Lokasi")
                    }
                }
                .buttonStyle(FilledButtonStyle())

                Button {
                    showManualPicker = true
                } label: {
                    Text("Pilih Lokasi Manual")
                }
                .buttonStyle(OutlineButtonStyle(color: Color(hex: 0x334155)))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 28)
        .background(Color.white)
        .clipShape(RoundedCorners(radius: 24))
        .shadow(color: .black.opacity(0.12), radius: 10, x: 0, y: -4)
    }
}

// MARK: - Manual location picker

private struct ManualLocationPicker: View {
    @Environment(\.dismiss) private var dismiss

    var onPick: (CLLocationCoordinate2D) -> Void

    private let areas: [(name: String, subtitle: String, coordinate: CLLocationCoordinate2D)] = [
        ("Stasiun Citayam", "Depok, Jawa Barat", CLLocationCoordinate2D(latitude: -6.2460, longitude: 106.7990)),
        ("Kebayoran Lama", "Jakarta Selatan", CLLocationCoordinate2D(latitude: -6.2473, longitude: 106.7987)),
        ("Pasar Baru", "Jakarta Pusat", CLLocationCoordinate2D(latitude: -6.2438, longitude: 106.8015))
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Pilih Lokasi Manual")
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(Color(hex: 0x0F172A))
                .padding(.top, 8)

            ForEach(areas, id: \.name) { area in
                Button {
                    onPick(area.coordinate)
                    dismiss()
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(Theme.primary)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(area.name)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(Color(hex: 0x0F172A))
                            Text(area.subtitle)
                                .font(.system(size: 12))
                                .foregroundStyle(Theme.textMuted)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color(hex: 0x94A3B8))
                    }
                    .padding(14)
                    .background(Theme.background)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Theme.cardBorder, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .padding(20)
    }
}

// MARK: - Akun tab (C0.12)

struct AkunView: View {
    @Environment(AppEnvironment.self) private var app

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    profile
                    menuList
                    logout
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle("Akun")
        .toolbar(.hidden, for: .navigationBar)
    }

    private var profile: some View {
        HStack(spacing: 14) {
            Circle()
                .fill(Theme.tintBlue)
                .frame(width: 64, height: 64)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundStyle(Theme.primary)
                )
            VStack(alignment: .leading, spacing: 4) {
                Text(app.session.user?.name ?? "Axel Sanjiro")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color(hex: 0x0F172A))
                Text(app.session.user?.email ?? "axel@binus.ac.id")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textMuted)
            }
            Spacer()
        }
        .padding(.top, 8)
    }

    private var menuList: some View {
        VStack(spacing: 0) {
            menuRow(icon: "receipts", label: "Riwayat Pesanan") {
                app.router.push(.riwayat, on: .akun)
            }
            menuRow(icon: "person", label: "Data Diri", action: {})
            menuRow(icon: "mappin.circle", label: "Alamat Antar", action: {})
            menuRow(icon: "creditcard", label: "Metode Pembayaran", action: {})
            menuRow(icon: "bell", label: "Notifikasi") {
                app.router.push(.notifikasi, on: .akun)
            }
            menuRow(icon: "questionmark.circle", label: "Bantuan", action: {})
            menuRow(icon: "info.circle", label: "Tentang LaperBang", action: {})
        }
    }

    private func menuRow(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(Color(hex: 0x0F172A))
                    .frame(width: 26)
                Text(label)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color(hex: 0x0F172A))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color(hex: 0x94A3B8))
            }
            .padding(.vertical, 14)
            .overlay(alignment: .bottom) {
                Rectangle().fill(Color(hex: 0xE2E8F0)).frame(height: 1)
            }
        }
    }

    private var logout: some View {
        Button {
            app.session.signOut()
            app.router.resetToBeranda()
            app.selectedTab = .beranda
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 15, weight: .semibold))
                Text("Log Out")
            }
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(Theme.danger)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Color(hex: 0xF1F5F9))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .padding(.top, 24)
    }
}
