import SwiftUI

struct StatTile: View {
    let title: String
    let value: Decimal
    var accent: Color = Theme.Palette.accent

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(Money.string(value))
                .font(.headline.monospacedDigit())
                .foregroundStyle(accent)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.m)
        .background(.background, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
