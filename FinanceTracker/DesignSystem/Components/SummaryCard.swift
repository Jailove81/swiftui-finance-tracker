import SwiftUI

struct SummaryCard: View {
    let title: String
    let value: Decimal
    var accent: Color = Theme.Palette.accent

    private var currencyCode: String {
        Locale.current.currency?.identifier ?? "USD"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(value, format: .currency(code: currencyCode))
                .font(.largeTitle.bold())
                .foregroundStyle(accent)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.m)
        .background(.background, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
