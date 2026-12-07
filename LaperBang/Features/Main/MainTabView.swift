import SwiftUI

/// Tab bar shell: Beranda / Jajan / Pesanan / Akun — each with its own navigation stack
/// sharing the same `Route` destinations.
struct MainTabView: View {
    @Environment(AppEnvironment.self) private var app

    var body: some View {
        TabView(selection: Binding(
            get: { app.selectedTab },
            set: { app.selectedTab = $0 }
        )) {
            NavigationStack(path: Binding(
                get: { app.router.beranda },
                set: { app.router.beranda = $0 }
            )) {
                BerandaView()
            }
            .tabItem { Label("Beranda", systemImage: "storefront") }
            .tag(Tab.beranda)

            NavigationStack(path: Binding(
                get: { app.router.jajan },
                set: { app.router.jajan = $0 }
            )) {
                JajanView()
            }
            .tabItem { Label("Jajan", systemImage: "fork.knife") }
            .tag(Tab.jajan)

            NavigationStack(path: Binding(
                get: { app.router.pesanan },
                set: { app.router.pesanan = $0 }
            )) {
                PesananTabView()
            }
            .tabItem { Label("Pesanan", systemImage: "shippingbox") }
            .tag(Tab.pesanan)

            NavigationStack(path: Binding(
                get: { app.router.akun },
                set: { app.router.akun = $0 }
            )) {
                AkunView()
            }
            .tabItem { Label("Akun", systemImage: "person") }
            .tag(Tab.akun)
        }
        .tint(Theme.primary)
        .withRoutes()
    }
}

// MARK: - Shared route destinations

private struct RoutesModifier: ViewModifier {
    @Environment(AppEnvironment.self) private var app

    func body(content: Content) -> some View {
        content.navigationDestination(for: Route.self) { route in
            switch route {
            case .vendorSummary(let vendor):
                VendorSummaryView(vendor: vendor)
            case .vendorDetail(let vendor, let navigationActive):
                VendorDetailView(vendor: vendor, navigationActive: navigationActive)
            case .vendorInactive(let vendor):
                VendorInactiveView(vendor: vendor)
            case .vendorMenu(let vendor):
                PilihMakananView(vendor: vendor)
            case .pesananKamu(let vendor):
                PesananKamuView(vendor: vendor)
            case .panggilTerkirim(let vendor):
                PanggilanTerkirimRouteView(vendor: vendor)
            case .navigasiVendor(let vendor):
                NavigasiVendorView(vendor: vendor)
            case .orderStatus(let orderID):
                StatusPesananView(orderID: orderID)
            case .riwayat:
                RiwayatPesananView()
            case .chat(let threadID):
                ChatRoomView(threadID: threadID)
            case .inbox:
                DaftarChatView()
            case .notifikasi:
                NotifikasiView()
            case .gagal(let context):
                PermintaanGagalView(context: context)
            }
        }
    }
}

extension View {
    func withRoutes() -> some View {
        modifier(RoutesModifier())
    }
}
