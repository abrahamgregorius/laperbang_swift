import CoreLocation
import Foundation

// MARK: - Vendor

enum PinCategory: String, Hashable {
    case makanan
    case minuman
    case lokasimu
}

struct Vendor: Identifiable, Hashable {
    let id: String
    let name: String
    let categories: [String]
    let address: String
    let distanceMeters: Int
    let rating: Double
    let ratingCount: Int
    let likes: Int
    let startPrice: Int
    let isOpen: Bool
    let coordinate: CLLocationCoordinate2D
    let vendorDescription: String
    let pin: PinCategory

    static func == (lhs: Vendor, rhs: Vendor) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

// MARK: - Menu

struct MenuItem: Identifiable, Hashable {
    let id: String
    let vendorID: String
    let name: String
    let detail: String
    let price: Int
    let unit: String
    let inStock: Bool
    let category: String
}

struct Review: Identifiable, Hashable {
    let id: String
    let author: String
    let text: String
    let date: Date
}

// MARK: - Jastipper

struct Jastipper: Identifiable, Hashable {
    let id: String
    let name: String
    let deliveries: String
}

// MARK: - Cart

struct CartItem: Identifiable, Hashable {
    let itemID: String
    let name: String
    let detail: String
    let price: Int
    let unit: String
    var quantity: Int

    var id: String { itemID }
    var lineTotal: Int { price * quantity }
}

// MARK: - Order

enum OrderStatus: String, CaseIterable, Hashable {
    case terkirimKePenjual
    case disiapkanPenjual
    case jastipperMenujuPenjual
    case diantarKeKamu
    case selesai
    case dibatalkan

    var displayName: String {
        switch self {
        case .terkirimKePenjual: return "Terkirim ke penjual"
        case .disiapkanPenjual: return "Disiapkan penjual"
        case .jastipperMenujuPenjual: return "Jastipper menuju penjual"
        case .diantarKeKamu: return "Diantar ke kamu"
        case .selesai: return "Selesai"
        case .dibatalkan: return "Dibatalkan"
        }
    }

    /// Order in the tracking stepper (Selesai / Dibatalkan are terminal).
    var stepperIndex: Int {
        switch self {
        case .terkirimKePenjual: return 0
        case .disiapkanPenjual: return 1
        case .jastipperMenujuPenjual: return 2
        case .diantarKeKamu: return 3
        case .selesai: return 4
        case .dibatalkan: return 0
        }
    }

    var pillStyle: PillStyle {
        switch self {
        case .selesai: return .success("Selesai")
        case .dibatalkan: return .danger("Dibatalkan")
        default: return .warning("Diproses")
        }
    }
}

struct Order: Identifiable, Hashable {
    let id: String              // e.g. "LB-9021"
    let number: Int
    let vendorID: String
    let vendorName: String
    var items: [CartItem]
    var status: OrderStatus
    let placedAt: Date
    let jastipper: Jastipper
    /// Historical orders carry a fixed total matching the receipt; live orders compute from cart math.
    var totalOverride: Int? = nil

    var subtotal: Int { items.reduce(0) { $0 + $1.lineTotal } }
    var total: Int { totalOverride ?? (subtotal + Fee.jastipper + Fee.admin) }
    var itemCount: Int { items.reduce(0) { $0 + $1.quantity } }

    var displayID: String { "#\(id)" }
}

enum Fee {
    static let jastipper = 10_000
    static let admin = 6_000
}

// MARK: - Chat

enum ChatRole: Hashable {
    case penjual(vendorID: String)
    case jastipper
    case lainnya
}

struct ChatMessage: Identifiable, Hashable {
    let id: String
    let text: String
    let isFromCustomer: Bool
    let time: Date
    var isRead: Bool
}

struct ChatThread: Identifiable, Hashable {
    let id: String
    let name: String
    let role: ChatRole
    var messages: [ChatMessage]
    var unreadCount: Int
    var orderRef: String?

    var lastMessage: ChatMessage? { messages.last }
}

// MARK: - Notifications

struct AppNotification: Identifiable, Hashable {
    let id: String
    let title: String
    let body: String
    let date: Date
    var isRead: Bool
}

// MARK: - Session

struct UserProfile: Codable, Equatable {
    var name: String
    var email: String
}

// MARK: - Payment

enum PaymentMethod: String, CaseIterable, Identifiable, Hashable {
    case card
    case bankTransfer
    case gopay
    case klikBCA
    case bcaKlikPay
    case shopeePay
    case octoClicks
    case danamon
    case epayBRI
    case indomaret
    case alfaGroup

    var id: String { rawValue }

    var name: String {
        switch self {
        case .card: return "Credit/Debit Card"
        case .bankTransfer: return "ATM/Bank Transfer"
        case .gopay: return "GoPay/other e-Wallets"
        case .klikBCA: return "KlikBCA"
        case .bcaKlikPay: return "BCA KlikPay"
        case .shopeePay: return "ShopeePay/other e-Wallets"
        case .octoClicks: return "OCTO Clicks"
        case .danamon: return "Danamon Online Banking"
        case .epayBRI: return "e-Pay BRI"
        case .indomaret: return "Indomaret"
        case .alfaGroup: return "Alfa Group"
        }
    }

    var caption: String {
        switch self {
        case .card: return "Pay with Visa, MasterCard, JCB, or Amex"
        case .bankTransfer: return "Pay from ATM Bersama, Prima or Alto"
        case .gopay: return "Scan QR code using GoPay or other e-wallets"
        case .klikBCA: return "Pay with your KlikBCA account"
        case .bcaKlikPay: return "Pay with BCA KlikPay"
        case .shopeePay: return "Scan QR code using ShopeePay or other e-wallets"
        case .octoClicks: return "Pay using OCTO Clicks account"
        case .danamon: return "Pay with your Danamon Online Banking account"
        case .epayBRI: return "Pay using e-Pay BRI account"
        case .indomaret: return "Pay from Indomaret"
        case .alfaGroup: return "Pay from an Alfamart, Alfamidi or Dan+Dan outlet"
        }
    }

    /// Short brand mark shown in the logo tile.
    var logoText: String {
        switch self {
        case .card: return "VISA"
        case .bankTransfer: return "ATM"
        case .gopay: return "gopay"
        case .klikBCA: return "KlikBCA"
        case .bcaKlikPay: return "BCA"
        case .shopeePay: return "ShopeePay"
        case .octoClicks: return "OCTO"
        case .danamon: return "Danamon"
        case .epayBRI: return "BRI"
        case .indomaret: return "Indomaret"
        case .alfaGroup: return "Alfamart"
        }
    }
}

struct CardDetails: Equatable {
    var email: String = ""
    var phone: String = ""
    var number: String = ""
    var expiry: String = ""
    var cvv: String = ""

    static let emailRegex = #"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#

    var isEmailValid: Bool { email.range(of: Self.emailRegex, options: .regularExpression) != nil }
    var isPhoneValid: Bool { phone.filter(\.isNumber).count >= 9 }

    var digitsOnlyNumber: String { number.filter(\.isNumber) }
    var isCardNumberValid: Bool {
        let digits = digitsOnlyNumber
        guard (13...19).contains(digits.count) else { return false }
        return Self.luhnCheck(digits)
    }
    var isExpiryValid: Bool {
        let parts = expiry.split(separator: "/").map { $0.trimmingCharacters(in: .whitespaces) }
        guard parts.count == 2,
              let month = Int(parts[0]), (1...12).contains(month),
              let year = Int(parts[1]) else { return false }
        let fullYear = year < 100 ? 2000 + year : year
        var comps = DateComponents(); comps.year = fullYear; comps.month = month + 1; comps.day = 1
        guard let expiryDate = Calendar.current.date(from: comps) else { return false }
        return expiryDate > Date()
    }
    var isCVVValid: Bool { (3...4).contains(cvv.filter(\.isNumber).count) }

    var isComplete: Bool {
        isEmailValid && isPhoneValid && isCardNumberValid && isExpiryValid && isCVVValid
    }

    static func luhnCheck(_ number: String) -> Bool {
        var sum = 0
        var alternate = false
        for char in number.reversed() {
            guard let digit = char.wholeNumberValue else { return false }
            if alternate {
                let doubled = digit * 2
                sum += doubled > 9 ? doubled - 9 : doubled
            } else {
                sum += digit
            }
            alternate.toggle()
        }
        return sum % 10 == 0
    }
}
