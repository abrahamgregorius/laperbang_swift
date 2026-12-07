import Foundation
import Observation
import SwiftUI

/// Shared app-wide state: services, cart, notifications, call session, and the active tab.
@Observable
final class AppEnvironment {

    let session = SessionStore()
    let vendorService: VendorService = MockVendorService()
    let orderService = MockOrderService()
    let chatService = MockChatService()
    let paymentService: PaymentService = MidtransPaymentService()
    let location = LocationManager()
    let router = Router()

    var notifications: [AppNotification] = []
    var selectedTab: Tab = .beranda

    // MARK: Cart

    var cartVendor: Vendor?
    var cartItems: [CartItem] = []

    // MARK: Panggil Vendor

    /// Vendor with a successfully-sent call (drives the "Panggilan Terkirim" sheet).
    var activeCallVendor: Vendor?

    var favoriteVendorIDs: Set<String> = []

    init() {
        orderService.onStatusChange = { [weak self] order, status in
            guard let self else { return }
            switch status {
            case .terkirimKePenjual:
                self.addNotification(title: "Pesanan terkirim",
                                     body: "Penjual akan segera mengonfirmasi pesananmu.")
            case .dibatalkan:
                self.addNotification(title: "Pesanan dibatalkan",
                                     body: "\(order.vendorName) — \(order.displayID) dibatalkan.")
            default:
                self.addNotification(title: status.displayName,
                                     body: "\(order.displayID) · \(order.vendorName)")
            }
        }
        chatService.onIncomingMessage = { [weak self] thread in
            self?.addNotification(title: thread.name,
                                  body: thread.lastMessage?.text ?? "Pesan baru")
        }
    }

    // MARK: - Notifications

    var unreadNotifications: Int {
        notifications.filter { !$0.isRead }.count
    }

    var unreadChatCount: Int { chatService.totalUnread }

    func addNotification(title: String, body: String) {
        notifications.insert(
            AppNotification(id: UUID().uuidString, title: title, body: body, date: Date(), isRead: false),
            at: 0
        )
        if notifications.count > 30 {
            notifications.removeLast(notifications.count - 30)
        }
    }

    func markAllNotificationsRead() {
        for index in notifications.indices {
            notifications[index].isRead = true
        }
    }

    // MARK: - Cart math (live, not hardcoded)

    var cartCount: Int {
        cartItems.reduce(0) { $0 + $1.quantity }
    }

    var cartSubtotal: Int {
        cartItems.reduce(0) { $0 + $1.lineTotal }
    }

    var cartTotal: Int {
        cartSubtotal + Fee.jastipper + Fee.admin
    }

    func addToCart(_ item: MenuItem, vendor: Vendor) {
        if cartVendor?.id != vendor.id {
            cartVendor = vendor
            cartItems = []
        }
        if let index = cartItems.firstIndex(where: { $0.itemID == item.id }) {
            cartItems[index].quantity += 1
        } else {
            cartItems.append(CartItem(itemID: item.id, name: item.name, detail: item.detail,
                                      price: item.price, unit: item.unit, quantity: 1))
        }
    }

    func increment(itemID: String) {
        guard let index = cartItems.firstIndex(where: { $0.itemID == itemID }) else { return }
        cartItems[index].quantity += 1
    }

    func decrement(itemID: String) {
        guard let index = cartItems.firstIndex(where: { $0.itemID == itemID }) else { return }
        cartItems[index].quantity -= 1
        if cartItems[index].quantity <= 0 {
            cartItems.remove(at: index)
        }
        if cartItems.isEmpty {
            cartVendor = nil
        }
    }

    func clearCart() {
        cartItems = []
        cartVendor = nil
    }
}
