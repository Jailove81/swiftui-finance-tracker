import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var context

    var body: some View {
        TabView {
            DashboardView(viewModel: makeDashboardViewModel())
                .tabItem { Label("Dashboard", systemImage: "chart.pie.fill") }

            TransactionListView(viewModel: makeTransactionsViewModel())
                .tabItem { Label("Transactions", systemImage: "list.bullet") }

            BudgetsView(viewModel: makeBudgetsViewModel())
                .tabItem { Label("Budgets", systemImage: "target") }
        }
        .task {
            try? SwiftDataCategoryRepository(context: context).seedDefaultsIfEmpty()
        }
    }

    private func makeDashboardViewModel() -> DashboardViewModel {
        DashboardViewModel(
            transactions: SwiftDataTransactionRepository(context: context),
            budgets: SwiftDataBudgetRepository(context: context)
        )
    }

    private func makeTransactionsViewModel() -> TransactionListViewModel {
        TransactionListViewModel(
            transactions: SwiftDataTransactionRepository(context: context),
            categories: SwiftDataCategoryRepository(context: context)
        )
    }

    private func makeBudgetsViewModel() -> BudgetsViewModel {
        BudgetsViewModel(
            budgets: SwiftDataBudgetRepository(context: context),
            transactions: SwiftDataTransactionRepository(context: context),
            categories: SwiftDataCategoryRepository(context: context)
        )
    }
}

#Preview {
    RootView()
        .modelContainer(.previewSeeded())
}
