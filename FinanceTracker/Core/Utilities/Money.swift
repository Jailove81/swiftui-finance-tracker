import Foundation

/// Centralized currency formatting so every screen renders money the same way.
enum Money {
    static var currencyCode: String {
        Locale.current.currency?.identifier ?? "USD"
    }

    static func string(_ value: Decimal) -> String {
        value.formatted(.currency(code: currencyCode))
    }
}
