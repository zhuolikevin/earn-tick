import SwiftUI

struct SalaryInputView: View {
    @Environment(EarningsViewModel.self) private var viewModel

    var body: some View {
        @Bindable var vm = viewModel

        VStack(alignment: .leading, spacing: 12) {
            Text("Settings")
                .font(.headline)

            HStack {
                Text("Annual Salary")
                    .foregroundStyle(.secondary)
                Spacer()
                TextField("0", value: $vm.annualSalary, format: .number)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 140)
                    .multilineTextAlignment(.trailing)
            }

            HStack {
                Text("Currency")
                    .foregroundStyle(.secondary)
                Spacer()
                Picker("", selection: $vm.selectedCurrency) {
                    ForEach(Currency.allCases) { currency in
                        Text("\(currency.symbol) \(currency.rawValue)")
                            .tag(currency)
                    }
                }
                .frame(width: 140)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
    }
}
