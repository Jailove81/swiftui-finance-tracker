import SwiftUI

struct BudgetsView: View {
    @State private var viewModel: BudgetsViewModel
    @State private var isPresentingAdd = false

    init(viewModel: BudgetsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.progress.isEmpty {
                    ContentUnavailableView(
                        "No budgets",
                        systemImage: "target",
                        description: Text("Set a monthly limit for a category to track spending.")
                    )
                } else {
                    List {
                        ForEach(viewModel.progress) { item in
                            BudgetProgressRow(progress: item)
                                .swipeActions {
                                    Button(role: .destructive) {
                                        viewModel.delete(item)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    }
                }
            }
            .navigationTitle("Budgets")
            .toolbar {
                Button { isPresentingAdd = true } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Add budget")
                .disabled(viewModel.availableCategories.isEmpty)
            }
            .sheet(isPresented: $isPresentingAdd) {
                AddBudgetView(categories: viewModel.availableCategories) { limit, categoryID in
                    viewModel.add(limit: limit, categoryID: categoryID)
                }
            }
            .task { viewModel.load() }
        }
    }
}
