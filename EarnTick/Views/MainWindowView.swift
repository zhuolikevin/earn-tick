import SwiftUI

struct MainWindowView: View {
    @Environment(EarningsViewModel.self) private var viewModel
    @State private var showingAdvanced = false

    var body: some View {
        @Bindable var vm = viewModel

        VStack(spacing: 24) {
            Spacer()

            if viewModel.privateMode {
                VStack(spacing: 12) {
                    Image(systemName: "eye.slash")
                        .font(.system(size: 48))
                        .foregroundStyle(.secondary)
                    Text("Private Mode")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                    Text("Earnings are hidden while sharing your screen.")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
            } else if viewModel.isWeekend {
                // Weekend message
                VStack(spacing: 12) {
                    Text("Enjoy your weekend!")
                        .font(.system(size: 36, weight: .bold, design: .rounded))

                    Text("Earnings counter paused until Monday.")
                        .font(.title3)
                        .foregroundStyle(.secondary)

                    if viewModel.totalAnnualCompensation > 0 {
                        Text("This month so far: \(CurrencyFormatter.format(viewModel.earnings(for: .thisMonth), currency: viewModel.selectedCurrency))")
                            .font(.callout)
                            .foregroundStyle(.tertiary)
                            .padding(.top, 4)
                    }
                }
            } else {
                // Period label
                Text(viewModel.selectedTimeView.rawValue)
                    .font(.title3)
                    .foregroundStyle(.secondary)

                // Large earnings counter
                TickerText(
                    value: viewModel.currentEarnings,
                    currency: viewModel.selectedCurrency,
                    font: .system(size: 52, weight: .bold, design: .rounded)
                )
                .scaleEffect(pulseScale)
                .animation(.spring(duration: 0.2), value: viewModel.tick)

                // Per-second rate
                if viewModel.totalAnnualCompensation > 0 {
                    Text("\(CurrencyFormatter.format(viewModel.salaryPerSecondRate, currency: viewModel.selectedCurrency))/sec")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }

                // Time view picker
                Picker("", selection: $vm.selectedTimeView) {
                    ForEach(TimeViewMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 300)

                // All three values
                HStack(spacing: 32) {
                    ForEach(TimeViewMode.allCases) { mode in
                        VStack(spacing: 4) {
                            Text(mode.rawValue)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(CurrencyFormatter.format(viewModel.earnings(for: mode), currency: viewModel.selectedCurrency))
                                .font(.callout)
                                .monospacedDigit()
                        }
                    }
                }
                .padding(.top, 8)
            }

            Spacer()

            // Compensation breakdown
            if viewModel.totalAnnualCompensation > 0 {
                CompensationBreakdownView()
            }

            // Bottom controls
            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Text("Salary:")
                        .foregroundStyle(.secondary)
                    TextField("Annual salary", value: $vm.annualSalary, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 120)
                }

                Picker("", selection: $vm.selectedCurrency) {
                    ForEach(Currency.allCases) { currency in
                        Text("\(currency.symbol) \(currency.rawValue)").tag(currency)
                    }
                }
                .frame(width: 120)

                Button("Advanced") {
                    showingAdvanced.toggle()
                }
            }
            .padding(.bottom, 16)
        }
        .frame(minWidth: 520, minHeight: 420)
        .padding(.horizontal, 32)
        .padding(.vertical, 16)
        .onAppear {
            NSApp.setActivationPolicy(.regular)
            NSApp.activate(ignoringOtherApps: true)
        }
        .onDisappear {
            // Go back to accessory (menubar-only) when window closes
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                if NSApp.windows.filter({ $0.isVisible && $0.title == "EarnTick" }).isEmpty {
                    NSApp.setActivationPolicy(.accessory)
                }
            }
        }
        .sheet(isPresented: $showingAdvanced) {
            AdvancedCompensationView()
                .environment(viewModel)
        }
    }

    private var pulseScale: CGFloat {
        viewModel.tick % 2 == 0 ? 1.0 : 1.005
    }
}

// MARK: - Compensation Breakdown

struct CompensationBreakdownView: View {
    @Environment(EarningsViewModel.self) private var viewModel

    var body: some View {
        HStack(spacing: 24) {
            breakdownItem("Base Salary", value: viewModel.annualSalary)
            if viewModel.annualBonus > 0 {
                breakdownItem("Bonus", value: viewModel.annualBonus)
            }
            let rsuTotal = viewModel.rsuGrants.reduce(0.0) { $0 + $1.annualValue }
            if rsuTotal > 0 {
                breakdownItem("RSU/yr", value: rsuTotal)
            }
            breakdownItem("Total Comp", value: viewModel.totalAnnualCompensation, bold: true)
        }
        .font(.caption)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.quaternary.opacity(0.3), in: RoundedRectangle(cornerRadius: 8))
    }

    private func breakdownItem(_ label: String, value: Double, bold: Bool = false) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .foregroundStyle(.secondary)
            Text(CurrencyFormatter.formatCompact(value, currency: viewModel.selectedCurrency))
                .fontWeight(bold ? .semibold : .regular)
                .monospacedDigit()
        }
    }
}
