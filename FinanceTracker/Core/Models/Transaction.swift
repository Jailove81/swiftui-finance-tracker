import Foundation
import SwiftData

/// A single money movement. Persisted with SwiftData.
@Model
final class Transaction {
    @Attribute(.unique) var id: UUID
    var amount: Decimal
    var note: String
    var date: Date
    var kind: TransactionKind
    @Relationship(deleteRule: .nullify) var category: Category?

    init(
        id: UUID = UUID(),
        amount: Decimal,
        note: String = "",
        date: Date = .now,
        kind: TransactionKind = .expense,
        category: Category? = nil
    ) {
        self.id = id
        self.amount = amount
        self.note = note
        self.date = date
        self.kind = kind
        self.category = category
    }
}

enum TransactionKind: String, Codable, CaseIterable {
    case income
    case expense
}
