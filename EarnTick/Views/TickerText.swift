import SwiftUI

struct TickerText: View {
    let value: Double
    let currency: Currency
    var font: Font = .title

    var body: some View {
        Text(CurrencyFormatter.format(value, currency: currency))
            .font(font)
            .monospacedDigit()
            .contentTransition(.numericText())
            .animation(.linear(duration: 0.3), value: value)
    }
}
