import SwiftUI

struct TransactionDraft {
    var amount: Decimal
    var note: String
    var date: Date
    var kind: TransactionKind
    var categoryID: UUID?
}

struct AddTransactionView: View {
    @Environment(\.dismiss) private var dismiss

    let categories: [Category]
    let onSave: (TransactionDraft) -> Void

    @State private var amount: Decimal = 0
    @State private var note: String = ""
    @State private var date: Date = .now
    @State private var kind: TransactionKind = .expense
    @State private var categoryID: UUID?

    var body: some View {
        NavigationStack {
            Form {
                Picker("Type", selection: $kind) {
                    ForEach(TransactionKind.allCases, id: \.self) { kind in
                        Text(kind.rawValue.capitalized).tag(kind)
                    }
                }
                .pickerStyle(.segmented)

                TextField("Amount", value: $amount, format: .number)
                    .keyboardType(.decimalPad)

                TextField("Note", text: $note)

                DatePicker("Date", selection: $date, displayedComponents: .date)

                if kind == .expense {
                    Picker("Category", selection: $categoryID) {
                        Text("None").tag(UUID?.none)
                        ForEach(categories) { category in
                            Label(category.name, systemImage: category.symbol)
                                .tag(Optional(category.id))
                        }
                    }
                }
            }
            .navigationTitle("New Transaction")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(
                            TransactionDraft(
                                amount: amount,
                                note: note,
                                date: date,
                                kind: kind,
                                categoryID: kind == .expense ? categoryID : nil
                            )
                        )
                        dismiss()
                    }
                    .disabled(amount == 0)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
