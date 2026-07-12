import SwiftUI
import Charts

struct DashboardView: View {
    @State private var viewModel: DashboardViewModel

    init(viewModel: DashboardViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.m) {
                    monthSwitcher
                    statTiles

                    if viewModel.byCategory.isEmpty {
                        ContentUnavailableView(
                            "No spending yet",
                            systemImage: "chart.pie",
                            description: Text("Add a transaction to see your breakdown.")
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.top, 32)
                    } else {
                        spendingChart
                    }

                    if !viewModel.budgetProgress.isEmpty {
                        card("Budgets") {
                            ForEach(viewModel.budgetProgress) { BudgetProgressRow(progress: $0) }
                        }
                    }

                    if !viewModel.recent.isEmpty {
                        card("Recent") {
                            ForEach(viewModel.recent) { recentRow($0) }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .task { viewModel.load() }
        }
    }

    private var monthSwitcher: some View {
        HStack {
            Button { viewModel.changeMonth(by: -1) } label: {
                Image(systemName: "chevron.left")
            }
            .accessibilityLabel("Previous month")
            Spacer()
            Text(viewModel.monthTitle).font(.headline)
            Spacer()
            Button { viewModel.changeMonth(by: 1) } label: {
                Image(systemName: "chevron.right")
            }
            .accessibilityLabel("Next month")
        }
        .buttonStyle(.bordered)
    }

    private var statTiles: some View {
        HStack(spacing: Theme.Spacing.s) {
            StatTile(title: "Income", value: viewModel.totalIncome, accent: Theme.Palette.positive)
            StatTile(title: "Expenses", value: viewModel.totalSpent, accent: Theme.Palette.negative)
            StatTile(
                title: "Net",
                value: viewModel.net,
                accent: viewModel.net >= 0 ? Theme.Palette.positive : Theme.Palette.negative
            )
        }
    }

    private var spendingChart: some View {
        card("By category") {
            Chart(viewModel.byCategory) { item in
                SectorMark(
                    angle: .value("Amount", item.doubleValue),
                    innerRadius: .ratio(0.6),
                    angularInset: 1.5
                )
                .cornerRadius(4)
                .foregroundStyle(by: .value("Category", item.category))
            }
            .frame(height: 220)
        }
    }

    private func recentRow(_ transaction: Transaction) -> some View {
        HStack {
            Label(
                transaction.note.isEmpty ? (transaction.category?.name ?? transaction.kind.rawValue.capitalized) : transaction.note,
                systemImage: transaction.category?.symbol ?? "circle"
            )
            .font(.subheadline)
            Spacer()
            Text(Money.string(transaction.amount))
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(transaction.kind == .expense ? Theme.Palette.negative : Theme.Palette.positive)
        }
    }

    private func card<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            Text(title).font(.headline)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.background, in: .rect(cornerRadius: Theme.Radius.card))
    }
}

#Preview {
    RootView().modelContainer(.previewSeeded())
}
