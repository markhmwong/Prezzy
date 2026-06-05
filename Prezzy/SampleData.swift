//
//  SampleData.swift
//  Prezzy
//
//  Seeds the in-memory preview store so SwiftUI previews have something to show.
//

import CoreData

enum SampleData {
	@MainActor
	static func populate(into context: NSManagedObjectContext) {
		let event = Event(context: context)
		event.id = UUID()
		event.name = "Family Christmas 2026"
		event.budget = 50
		event.currencyCode = "AUD"
		event.createdAt = .now
		event.exchangeDate = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 25))

		let names = ["Mark", "Sarah", "Dad", "Mum", "Jess", "Tom"]
		var people: [Participant] = []
		for name in names {
			let p = Participant(context: context)
			p.id = UUID()
			p.name = name
			p.event = event
			people.append(p)
		}

		// A couple who shouldn't draw each other.
		people[2].toggleExclusion(with: people[3])

		let wish = WishlistItem(context: context)
		wish.id = UUID()
		wish.title = "A good book"
		wish.sortOrder = 0
		wish.participant = people[0]

		try? context.save()
	}
}
