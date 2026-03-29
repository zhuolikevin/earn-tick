import SwiftUI

struct MenuBarView: View {
    @Environment(EarningsViewModel.self) private var viewModel
    @Environment(\.openWindow) private var openWindow
    @State private var showSettings = false

    var body: some View {
        @Bindable var vm = viewModel

        VStack(spacing: 0) {
            if viewModel.privateMode {
                VStack(spacing: 8) {
                    Image(systemName: "eye.slash")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                    Text("Private Mode")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                    Text("Earnings are hidden")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 16)
            } else if viewModel.isWeekend {
                VStack(spacing: 8) {
                    Text("Enjoy your weekend!")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                    Text("Earnings paused until Monday")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if viewModel.totalAnnualCompensation > 0 {
                        Text("This month: \(CurrencyFormatter.format(viewModel.earnings(for: .thisMonth), currency: viewModel.selectedCurrency))")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
                .padding(.vertical, 16)
            } else {
                // Earnings display
                VStack(spacing: 8) {
                    Text(viewModel.selectedTimeView.rawValue)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    TickerText(
                        value: viewModel.currentEarnings,
                        currency: viewModel.selectedCurrency,
                        font: .system(size: 28, weight: .semibold, design: .rounded)
                    )
                }
                .padding(.top, 16)
                .padding(.bottom, 12)

                // Time view picker
                Picker("", selection: $vm.selectedTimeView) {
                    ForEach(TimeViewMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)

                // All three views
                VStack(spacing: 6) {
                    ForEach(TimeViewMode.allCases) { mode in
                        HStack {
                            Text(mode.rawValue)
                                .foregroundStyle(.secondary)
                                .font(.caption)
                            Spacer()
                            Text(CurrencyFormatter.format(viewModel.earnings(for: mode), currency: viewModel.selectedCurrency))
                                .font(.caption)
                                .monospacedDigit()
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
            }

            Divider()
                .padding(.vertical, 8)

            // Private mode toggle
            Toggle(isOn: $vm.privateMode) {
                HStack(spacing: 4) {
                    Image(systemName: viewModel.privateMode ? "eye.slash" : "eye")
                    Text("Private Mode")
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 4)

            Divider()
                .padding(.vertical, 4)

            // Settings (collapsed by default)
            DisclosureGroup(isExpanded: $showSettings) {
                SalaryInputView()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "gearshape")
                    Text("Settings")
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 4)

            Divider()
                .padding(.vertical, 4)

            // Actions
            HStack {
                Button("Open Window") {
                    NSApp.setActivationPolicy(.regular)
                    openWindow(id: "main")
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        NSApp.activate(ignoringOtherApps: true)
                        NSApp.windows.first { $0.title == "EarnTick" }?.makeKeyAndOrderFront(nil)
                    }
                }

                Spacer()

                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
        }
        .frame(width: 300)
    }
}
