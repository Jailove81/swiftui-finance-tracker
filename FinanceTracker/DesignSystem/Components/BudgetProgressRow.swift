import SwiftUI

struct BudgetProgressRow: View {
    let progress: BudgetProgress

    private var tint: Color {
        progress.isOverBudget ? Theme.Palette.negative : Color(hex: progress.colorHex)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label(progress.categoryName, systemImage: progress.symbol)
                    .font(.subheadline)
                Spacer()
                Text("\(Money.string(progress.spent)) / \(Money.string(progress.limit))")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(progress.isOverBudget ? Theme.Palette.negative : .secondary)
            }
            ProgressBar(fraction: progress.fraction, tint: tint)
            if progress.isOverBudget {
                Text("Over budget")
                    .font(.caption2)
                    .foregroundStyle(Theme.Palette.negative)
            }
        }
        .padding(.vertical, 4)
    }
}
