import SwiftUI

/// Central navigation destinations. Each tab stack registers these via `withRoutes()`.
enum Route: Hashable {
    case vendorSummary(Vendor)
    case vendorDetail(vendor: Vendor, navigationActive: Bool)
    case vendorInactive(Vendor)
    case vendorMenu(Vendor)
    case pesananKamu(Vendor)
    case panggilTerkirim(Vendor)
    case navigasiVendor(Vendor)
    case orderStatus(String)
    case riwayat
    case chat(String)
    case inbox
    case notifikasi
    case gagal(FailureContext)
}

/// Context for the "Permintaan Gagal" (C6) screen — what failed and how to retry.
struct FailureContext: Hashable {
    enum Kind: Hashable {
        case callVendor(Vendor)
        case payment(amount: Int, vendor: Vendor)
    }

    var kind: Kind
    var orderID: String?

    var headerTitle: String {
        switch kind {
        case .callVendor, .payment:
            return "Status Pesanan"
        }
    }

    var subtitle: String? {
        switch kind {
        case .callVendor(let vendor):
            return "#LB-9021 · \(vendor.name)"
        case .payment(let amount, let vendor):
            return orderID.map { "#\($0) · \(vendor.name)" } ?? vendor.name
        }
    }
}

enum Tab: String, Hashable {
    case beranda
    case jajan
    case pesanan
    case akun
}

/// Per-tab navigation paths so any screen can push/reset routes programmatically.
@Observable
final class Router {
    var beranda = NavigationPath()
    var jajan = NavigationPath()
    var pesanan = NavigationPath()
    var akun = NavigationPath()

    func push(_ route: Route, on tab: Tab) {
        switch tab {
        case .beranda: beranda.append(route)
        case .jajan: jajan.append(route)
        case .pesanan: pesanan.append(route)
        case .akun: akun.append(route)
        }
    }

    /// Pops every stack back to its root (used by "Kembali ke Beranda").
    func resetToBeranda() {
        beranda = NavigationPath()
        jajan = NavigationPath()
        pesanan = NavigationPath()
        akun = NavigationPath()
    }
}
