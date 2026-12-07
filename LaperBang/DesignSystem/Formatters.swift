import Foundation

/// Central formatting helpers: IDR currency + Indonesian dates/times.
enum Fmt {

    // MARK: Currency

    private static let rupiahFormatter: NumberFormatter = {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "id_ID")
        f.numberStyle = .decimal
        f.maximumFractionDigits = 0
        f.groupingSeparator = "."
        f.usesGroupingSeparator = true
        return f
    }()

    /// `66_000` -> `"Rp66.000"` (dot as thousands separator).
    static func rupiah(_ amount: Int) -> String {
        let grouped = rupiahFormatter.string(from: NSNumber(value: amount)) ?? "\(amount)"
        return "Rp" + grouped
    }

    /// `10_000` -> `"10,000"` (Midtrans card sheet uses comma grouping).
    static func midtransAmount(_ amount: Int) -> String {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.numberStyle = .decimal
        f.maximumFractionDigits = 0
        return f.string(from: NSNumber(value: amount)) ?? "\(amount)"
    }

    // MARK: Dates & times

    private static let clockFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "id_ID")
        f.dateFormat = "HH.mm"
        return f
    }()

    private static let shortDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "id_ID")
        f.dateFormat = "d MMM"
        return f
    }()

    private static let calendar = Calendar.current

    /// `10.30` style clock time.
    static func clock(_ date: Date) -> String {
        clockFormatter.string(from: date)
    }

    /// `"Hari ini, 12.40"` for today, `"28 Sep"` otherwise.
    static func chatTimestamp(_ date: Date, reference: Date = Date()) -> String {
        if calendar.isDate(date, inSameDayAs: reference) {
            return "Hari ini, " + clock(date)
        }
        return shortDateFormatter.string(from: date)
    }

    /// Just the `"28 Sep"` short date.
    static func shortDate(_ date: Date) -> String {
        shortDateFormatter.string(from: date)
    }
}
