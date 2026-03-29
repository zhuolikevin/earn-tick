import SwiftUI

struct AdvancedCompensationView: View {
    @Environment(EarningsViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var vm = viewModel

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Compensation")
                    .font(.title2.bold())

                // Base salary
                GroupBox("Base Salary") {
                    HStack {
                        Text("Annual")
                            .foregroundStyle(.secondary)
                        Spacer()
                        TextField("0", value: $vm.annualSalary, format: .number)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 160)
                            .multilineTextAlignment(.trailing)
                    }
                    .padding(.vertical, 4)
                }

                // Bonus
                GroupBox("Annual Bonus") {
                    HStack {
                        Text("Target Bonus")
                            .foregroundStyle(.secondary)
                        Spacer()
                        TextField("0", value: $vm.annualBonus, format: .number)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 160)
                            .multilineTextAlignment(.trailing)
                    }
                    .padding(.vertical, 4)
                }

                // RSU Grants
                GroupBox {
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(Array(viewModel.rsuGrants.enumerated()), id: \.element.id) { index, grant in
                            RSUGrantRow(grant: Binding(
                                get: { viewModel.rsuGrants[index] },
                                set: { viewModel.rsuGrants[index] = $0 }
                            ), currency: viewModel.selectedCurrency, onDelete: {
                                viewModel.removeRSUGrant(grant)
                            })

                            if index < viewModel.rsuGrants.count - 1 {
                                Divider()
                            }
                        }

                        if viewModel.rsuGrants.isEmpty {
                            Text("No RSU grants added yet.")
                                .foregroundStyle(.secondary)
                                .font(.callout)
                        }

                        Button(action: { viewModel.addRSUGrant() }) {
                            Label("Add RSU Grant", systemImage: "plus.circle")
                        }
                        .buttonStyle(.borderless)
                    }
                    .padding(.vertical, 4)
                } label: {
                    HStack {
                        Text("RSU Grants")
                        Spacer()
                        Text("Live RSU Value: \(CurrencyFormatter.format(viewModel.liveRSUValue, currency: viewModel.selectedCurrency))")
                            .foregroundStyle(.secondary)
                            .font(.callout)
                    }
                }

                // Summary
                GroupBox("Total Annual Compensation") {
                    HStack {
                        Spacer()
                        Text(CurrencyFormatter.format(viewModel.totalAnnualCompensation, currency: viewModel.selectedCurrency))
                            .font(.title3.bold())
                            .monospacedDigit()
                    }
                    .padding(.vertical, 4)
                }

                HStack {
                    Spacer()
                    Button("Done") { dismiss() }
                        .keyboardShortcut(.defaultAction)
                }
            }
            .padding(24)
        }
        .frame(minWidth: 520, maxWidth: 520, minHeight: 400, maxHeight: 700)
    }
}

// MARK: - RSU Grant Row

struct RSUGrantRow: View {
    @Binding var grant: RSUGrant
    var currency: Currency
    var onDelete: () -> Void

    @State private var nameText: String = ""
    @State private var priceText: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Grant header
            HStack {
                TextField("Grant name", text: $nameText)
                    .textFieldStyle(.roundedBorder)
                    .font(.callout.bold())
                    .frame(maxWidth: 200)
                    .onChange(of: nameText) { grant.name = nameText }

                Spacer()

                HStack(spacing: 4) {
                    Text("Price/Share:")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                    TextField("0", text: $priceText)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 80)
                        .multilineTextAlignment(.trailing)
                        .onChange(of: priceText) {
                            if let v = Double(priceText) { grant.pricePerShare = v }
                        }
                }

                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundStyle(.red)
                }
                .buttonStyle(.borderless)
            }

            // Vesting events table
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Vesting Date")
                        .font(.caption.bold())
                        .frame(width: 160, alignment: .leading)
                    Text("Shares")
                        .font(.caption.bold())
                        .frame(width: 80, alignment: .trailing)
                    Text("Value")
                        .font(.caption.bold())
                        .frame(width: 100, alignment: .trailing)
                    Spacer()
                        .frame(width: 30)
                }
                .padding(.vertical, 4)
                .padding(.horizontal, 8)
                .background(.quaternary.opacity(0.3))

                // Events
                ForEach(Array(grant.vestingEvents.enumerated()), id: \.element.id) { index, event in
                    VestingEventRow(
                        event: Binding(
                            get: { grant.vestingEvents[index] },
                            set: { grant.vestingEvents[index] = $0 }
                        ),
                        pricePerShare: grant.pricePerShare,
                        currency: currency,
                        onDelete: {
                            grant.vestingEvents.remove(at: index)
                        }
                    )

                    if index < grant.vestingEvents.count - 1 {
                        Divider()
                    }
                }
            }
            .background(RoundedRectangle(cornerRadius: 6).stroke(.quaternary))
            .clipShape(RoundedRectangle(cornerRadius: 6))

            // Add vesting date + summary
            HStack {
                Button(action: {
                    let nextDate: Date
                    if let last = grant.vestingEvents.last?.date {
                        nextDate = Calendar.current.date(byAdding: .month, value: 3, to: last) ?? Date()
                    } else {
                        nextDate = Date()
                    }
                    grant.vestingEvents.append(VestingEvent(date: nextDate, shares: 0))
                }) {
                    Label("Add Vesting Date", systemImage: "plus")
                        .font(.caption)
                }
                .buttonStyle(.borderless)

                Spacer()

                Text("\(Int(grant.totalShares)) shares")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("= \(CurrencyFormatter.format(grant.totalValue, currency: currency))")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear {
            nameText = grant.name
            priceText = grant.pricePerShare > 0 ? "\(grant.pricePerShare)" : ""
        }
    }
}

// MARK: - Vesting Event Row

struct VestingEventRow: View {
    @Binding var event: VestingEvent
    var pricePerShare: Double
    var currency: Currency
    var onDelete: () -> Void

    @State private var sharesText: String = ""

    private var isVested: Bool {
        event.date <= Date()
    }

    var body: some View {
        HStack {
            DatePicker("", selection: $event.date, displayedComponents: .date)
                .labelsHidden()
                .frame(width: 160, alignment: .leading)

            TextField("0", text: $sharesText)
                .textFieldStyle(.roundedBorder)
                .frame(width: 80)
                .multilineTextAlignment(.trailing)
                .onChange(of: sharesText) {
                    if let v = Double(sharesText) { event.shares = v }
                }

            Text(CurrencyFormatter.format(event.shares * pricePerShare, currency: currency))
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(isVested ? .green : .secondary)
                .frame(width: 100, alignment: .trailing)

            Button(action: onDelete) {
                Image(systemName: "xmark.circle")
                    .foregroundStyle(.secondary)
                    .font(.caption)
            }
            .buttonStyle(.borderless)
            .frame(width: 30)
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .background(isVested ? Color.green.opacity(0.05) : Color.clear)
        .onAppear {
            sharesText = event.shares > 0 ? "\(event.shares)" : ""
        }
    }
}
