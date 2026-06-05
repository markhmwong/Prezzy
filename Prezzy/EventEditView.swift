//
//  EventEditView.swift
//  Prezzy
//
//  Create or edit an event's metadata: name, budget, currency, exchange date.
//

import SwiftUI
import CoreData

struct EventEditView: View {
	@Environment(\.managedObjectContext) private var context
	@Environment(\.dismiss) private var dismiss

	@ObservedObject var event: Event
	let isNew: Bool

	@State private var name: String = ""
	@State private var budget: Decimal = 0
	@State private var currencyCode: String = "AUD"
	@State private var hasExchangeDate: Bool = false
	@State private var exchangeDate: Date = .now

	private static let commonCurrencies = ["AUD", "USD", "GBP", "EUR", "NZD", "CAD"]

	var body: some View {
		NavigationStack {
			Form {
				Section("Event") {
					TextField("Name", text: $name)
						.textInputAutocapitalization(.words)
				}

				Section("Budget") {
					TextField("Amount", value: $budget, format: .currency(code: currencyCode))
						.keyboardType(.decimalPad)
					Picker("Currency", selection: $currencyCode) {
						ForEach(Self.commonCurrencies, id: \.self) { code in
							Text(code).tag(code)
						}
					}
				}

				Section("Gift Exchange") {
					Toggle("Set a date", isOn: $hasExchangeDate.animation())
					if hasExchangeDate {
						DatePicker("Date", selection: $exchangeDate, displayedComponents: .date)
					}
				}
			}
			.navigationTitle(isNew ? "New Event" : "Edit Event")
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .cancellationAction) {
					Button("Cancel", role: .cancel, action: cancel)
				}
				ToolbarItem(placement: .confirmationAction) {
					Button("Save", action: save)
						.disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
				}
			}
			.onAppear(perform: load)
		}
		.interactiveDismissDisabled(isNew)
	}

	private func load() {
		name = event.wrappedName
		budget = (event.budget ?? 0) as Decimal
		currencyCode = event.wrappedCurrencyCode
		if let date = event.exchangeDate {
			hasExchangeDate = true
			exchangeDate = date
		}
	}

	private func save() {
		event.name = name.trimmingCharacters(in: .whitespaces)
		event.budget = budget as NSDecimalNumber
		event.currencyCode = currencyCode
		event.exchangeDate = hasExchangeDate ? exchangeDate : nil
		PersistenceController.shared.save()
		NotificationScheduler.scheduleReminder(for: event)
		dismiss()
	}

	private func cancel() {
		if isNew {
			context.delete(event)
			PersistenceController.shared.save()
		} else {
			context.rollback()
		}
		dismiss()
	}
}
