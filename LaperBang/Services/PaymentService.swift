import Foundation

enum PaymentError: Error {
    case declined
    case network
}

/// Payment processing. In production this is backed by the Midtrans iOS SDK
/// (Snap / Core, or a WebView presenting the Snap URL); the UI layer only ever
/// talks to this protocol, so swapping the mock for the real SDK touches no screens.
protocol PaymentService {
    /// Charges `amount` for the given method. Card payments require validated `CardDetails`;
    /// every other method opens the Midtrans sheet / redirect flow.
    func charge(amount: Int, method: PaymentMethod, card: CardDetails?) async throws
}

/// Mock Midtrans implementation: simulates the Snap round-trip with a short delay
/// and a small chance of network failure so the "Permintaan Gagal" (C6) state is reachable.
final class MidtransPaymentService: PaymentService {

    func charge(amount: Int, method: PaymentMethod, card: CardDetails?) async throws {
        guard amount > 0 else { throw PaymentError.declined }
        if method == .card, let card, !card.isComplete {
            throw PaymentError.declined
        }
        // Production: Midtrans Snap checkout / card tokenization happens here.
        try await Task.sleep(nanoseconds: 1_400_000_000)
        if Double.random(in: 0...1) < 0.15 {
            throw PaymentError.network
        }
    }
}
