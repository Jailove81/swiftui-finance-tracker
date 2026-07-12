import Foundation
import Observation

@Observable
@MainActor
final class TransactionListViewModel {
    private let transactionsRepo: TransactionRepository
    private let categoriesRepo: CategoryRepository

    var transactions: [Transaction] = []
    var categories: [Category] = []
    var errorMessage: String?

    init(transactions: TransactionRepository, categories: CategoryRepository) {
        self.transactionsRepo = transactions
        self.categoriesRepo = categories
    }

    /// Grouped into day sections, newest day first.
    var sections: [DaySection] {
        let calendar = Calendar.current
        let groups = Dictionary(grouping: transactions) { calendar.startOfDay(for: $0.date) }
        return groups
            .map { DaySection(day: $0.key, items: $0.value.sorted { $0.date > $1.date }) }
            .sorted { $0.day > $1.day }
    }

    func load() {
        do {
            transactions = try transactionsRepo.all()
            categories = try categoriesRepo.all()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func add(amount: Decimal, note: String, date: Date, kind: TransactionKind, categoryID: UUID?) {
        let category = categories.first { $0.id == categoryID }
        do {
            try transactionsRepo.add(
                Transaction(amount: amount, note: note, date: date, kind: kind, category: category)
            )
            load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func delete(_ transaction: Transaction) {
        do {
            try transactionsRepo.delete(transaction)
            load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct DaySection: Identifiable {
    let day: Date
    let items: [Transaction]
    var id: Date { day }
}
