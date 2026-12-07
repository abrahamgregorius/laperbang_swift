import Foundation

enum VendorServiceError: Error {
    case vendorNotSelling
    case network
}

/// Vendor catalog + "Panggil Vendor" calls. Swap `MockVendorService` for a real API client.
protocol VendorService {
    func allVendors() -> [Vendor]
    func vendor(withID id: String) -> Vendor?
    func menu(forVendorID vendorID: String) -> [MenuItem]
    func reviews(forVendorID vendorID: String) -> [Review]
    func similarOpenVendors(to vendor: Vendor) -> [Vendor]
    /// Asks a vendor to start selling / head to the customer's area.
    func callVendor(_ vendor: Vendor) async throws
}

final class MockVendorService: VendorService {

    func allVendors() -> [Vendor] { MockData.allVendors }

    func vendor(withID id: String) -> Vendor? {
        MockData.allVendors.first { $0.id == id }
    }

    func menu(forVendorID vendorID: String) -> [MenuItem] {
        MockData.menu(for: vendorID)
    }

    func reviews(forVendorID vendorID: String) -> [Review] {
        MockData.reviews(for: vendorID)
    }

    func similarOpenVendors(to vendor: Vendor) -> [Vendor] {
        MockData.allVendors.filter {
            $0.isOpen && $0.id != vendor.id
        }
        .sorted {
            ($0.categories.contains { vendor.categories.contains($0) } ? 0 : 1)
                < ($1.categories.contains { vendor.categories.contains($0) } ? 0 : 1)
        }
    }

    /// Simulates sending the call over the network. ~20% of sends fail with
    /// `.network` so the "Permintaan Gagal" (C6) state is reachable from real conditions.
    func callVendor(_ vendor: Vendor) async throws {
        try await Task.sleep(nanoseconds: 900_000_000)
        guard vendor.isOpen else { throw VendorServiceError.vendorNotSelling }
        if Double.random(in: 0...1) < 0.2 {
            throw VendorServiceError.network
        }
    }
}
