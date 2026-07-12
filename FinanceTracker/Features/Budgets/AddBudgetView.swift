import SwiftUI

struct AddBudgetView: View {
    @Environment(\.dismiss) private var dismiss

    let categories: [Category]
    let onSave: (Decimal, UUID?) -> Void

    @State private var limit: Decimal = 0
    @State private var categoryID: UUID?

    var body: some View {
        NavigationStack {
            Form {
                Picker("Category", selection: $categoryID) {
                    Text("Select…").tag(UUID?.none)
                    ForEach(categories) { category in
                        Label(category.name, systemImage: category.symbol)
                            .tag(Optional(category.id))
                    }
                }
                TextField("Monthly limit", value: $limit, format: .number)
                    .keyboardType(.decimalPad)
            }
            .navigationTitle("New Budget")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(limit, categoryID)
                        dismiss()
                    }
                    .disabled(limit <= 0 || categoryID == nil)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
