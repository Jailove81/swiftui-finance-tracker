import SwiftUI

struct TransactionListView: View {
    @State private var viewModel: TransactionListViewModel
    @State private var isPresentingAdd = false

    init(viewModel: TransactionListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.transactions.isEmpty {
                    ContentUnavailableView(
                        "No transactions",
                        systemImage: "tray",
                        description: Text("Tap + to add your first one.")
                    )
                } else {
                    list
                }
            }
            .navigationTitle("Transactions")
            .toolbar {
                Button { isPresentingAdd = true } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Add transaction")
            }
            .sheet(isPresented: $isPresentingAdd) {
                AddTransactionView(categories: viewModel.categories) { draft in
                    viewModel.add(
                        amount: draft.amount,
                        note: draft.note,
                        date: draft.date,
                        kind: draft.kind,
                        categoryID: draft.categoryID
                    )
                }
            }
            .task { viewModel.load() }
        }
    }

    private var list: some View {
        List {
            ForEach(viewModel.sections) { section in
                Section(section.day.formatted(date: .abbreviated, time: .omitted)) {
                    ForEach(section.items) { transaction in
                        row(transaction)
                            .swipeActions {
                                Button(role: .destructive) {
                                    viewModel.delete(transaction)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
            }
        }
    }

    private func row(_ transaction: Transaction) -> some View {
        HStack {
            Image(systemName: transaction.category?.symbol ?? "circle")
                .foregroundStyle(Color(hex: transaction.category?.colorHex ?? "#4E8CFF"))
                .frame(width: 28)
            VStack(alignment: .leading) {
                Text(transaction.note.isEmpty ? (transaction.category?.name ?? transaction.kind.rawValue.capitalized) : transaction.note)
                if let name = transaction.category?.name, !transaction.note.isEmpty {
                    Text(name).font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer()
            Text(Money.string(transaction.amount))
                .monospacedDigit()
                .foregroundStyle(transaction.kind == .expense ? Theme.Palette.negative : Theme.Palette.positive)
        }
    }
}
