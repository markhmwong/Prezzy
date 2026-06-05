//
//  EventsListView.swift
//  Prezzy
//
//  Root screen: the organiser's list of Kris Kringle events.
//

import SwiftUI
import CoreData

struct EventsListView: View {
	@Environment(\.managedObjectContext) private var context

	@FetchRequest(
		sortDescriptors: [NSSortDescriptor(keyPath: \Event.createdAt, ascending: false)],
		animation: .default
	)
	private var events: FetchedResults<Event>

	@State private var newEvent: Event?

	var body: some View {
		NavigationStack {
			Group {
				if events.isEmpty {
					ContentUnavailableView {
						Label("No Events Yet", systemImage: "gift")
					} description: {
						Text("Create an event to start organising your Kris Kringle.")
					} actions: {
						Button("New Event", action: addEvent)
							.buttonStyle(.borderedProminent)
					}
				} else {
					List {
						ForEach(events) { event in
							NavigationLink(value: event) {
								EventRow(event: event)
							}
						}
						.onDelete(perform: deleteEvents)
					}
				}
			}
			.navigationTitle("Prezzy")
			.toolbar {
				ToolbarItem(placement: .primaryAction) {
					Button("New Event", systemImage: "plus", action: addEvent)
				}
			}
			.navigationDestination(for: Event.self) { event in
				EventDetailView(event: event)
			}
			.sheet(item: $newEvent) { event in
				EventEditView(event: event, isNew: true)
			}
		}
	}

	private func addEvent() {
		let event = Event(context: context)
		event.id = UUID()
		event.createdAt = .now
		event.currencyCode = Locale.current.currency?.identifier ?? "AUD"
		newEvent = event
	}

	private func deleteEvents(at offsets: IndexSet) {
		for index in offsets {
			context.delete(events[index])
		}
		PersistenceController.shared.save()
	}
}

private struct EventRow: View {
	@ObservedObject var event: Event

	var body: some View {
		VStack(alignment: .leading, spacing: 4) {
			Text(event.wrappedName.isEmpty ? "Untitled Event" : event.wrappedName)
				.font(.headline)
			HStack(spacing: 8) {
				Label("\(event.participantCount)", systemImage: "person.2")
				if event.isDrawn {
					Label("Drawn", systemImage: "checkmark.seal.fill")
						.foregroundStyle(.green)
				} else {
					Text("Not drawn")
				}
			}
			.font(.caption)
			.foregroundStyle(.secondary)
		}
	}
}

#Preview {
	EventsListView()
		.environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
