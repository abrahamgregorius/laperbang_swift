import Foundation
import Observation

/// Order placement + live tracking. Swap `MockOrderService` for a real API client.
protocol OrderService {
    var orders: [Order] { get }
    func order(withID id: String) -> Order?
    @discardableResult
    func placeOrder(vendor: Vendor, items: [CartItem], jastipper: Jastipper) -> Order
    func cancelOrder(_ id: String)
}

/// Mock implementation: seeds the mockup orders and advances a running order's
/// status through the 5 tracking steps, emitting notifications along the way.
@Observable
final class MockOrderService: OrderService {

    var orders: [Order] = MockData.seedOrders()

    /// Set by AppEnvironment so status changes produce notifications.
    var onStatusChange: ((Order, OrderStatus) -> Void)?

    private var nextNumber = 9022
    private var trackingTasks: [String: Task<Void, Never>] = [:]

    func order(withID id: String) -> Order? {
        orders.first { $0.id == id }
    }

    func placeOrder(vendor: Vendor, items: [CartItem], jastipper: Jastipper) -> Order {
        let number = nextNumber
        nextNumber += 1
        let order = Order(
            id: "LB-\(number)",
            number: number,
            vendorID: vendor.id,
            vendorName: vendor.name,
            items: items,
            status: .terkirimKePenjual,
            placedAt: Date(),
            jastipper: jastipper
        )
        orders.insert(order, at: 0)
        startTracking(order.id)
        return order
    }

    func cancelOrder(_ id: String) {
        trackingTasks[id]?.cancel()
        trackingTasks[id] = nil
        guard let index = orders.firstIndex(where: { $0.id == id }) else { return }
        orders[index].status = .dibatalkan
        onStatusChange?(orders[index], .dibatalkan)
    }

    /// Advances the order one step every few seconds while it runs —
    /// simulating a live subscription / poll against the backend.
    func startTracking(_ id: String) {
        trackingTasks[id]?.cancel()
        let task = Task { [weak self] in
            let progression: [OrderStatus] = [
                .disiapkanPenjual, .jastipperMenujuPenjual, .diantarKeKamu, .selesai
            ]
            for step in progression {
                try? await Task.sleep(nanoseconds: 7_000_000_000)
                guard let self, !Task.isCancelled,
                      let index = self.orders.firstIndex(where: { $0.id == id }) else { return }
                let previous = self.orders[index].status
                self.orders[index].status = step
                if previous != step {
                    self.onStatusChange?(self.orders[index], step)
                }
                if step == .selesai { break }
            }
            self?.trackingTasks[id] = nil
        }
        trackingTasks[id] = task
    }

    deinit {
        trackingTasks.values.forEach { $0.cancel() }
    }
}
