//
//  DrawValidation.swift
//  Prezzy
//
//  Bridges an Event's participants/exclusions into DrawPlanner and turns the
//  result into something the UI can act on.
//

import Foundation
import CoreData

struct DrawValidation {
	let isReady: Bool
	/// User-facing explanation when the draw can't run yet (nil when ready).
	let message: String?

	static func evaluate(_ event: Event) -> DrawValidation {
		let people = event.sortedParticipants
		let forbidden = forbiddenPairs(for: people)

		switch DrawPlanner.feasibility(participantCount: people.count, forbidden: forbidden) {
		case .ok:
			return DrawValidation(isReady: true, message: nil)
		case .tooFewParticipants(let minimum):
			return DrawValidation(isReady: false, message: "Add at least \(minimum) participants to run a draw.")
		case .participantHasNoValidGiftee(let i):
			let name = people[i].wrappedName
			return DrawValidation(isReady: false, message: "\(name) is excluded from everyone else, so they can't be assigned a gift. Remove some exclusions.")
		case .noCompleteAssignment:
			return DrawValidation(isReady: false, message: "These exclusions make a draw impossible. Try removing some.")
		}
	}

	/// Forbidden index pairs over a fixed participant ordering. The same ordering
	/// must be used when sending names/wishlists to the backend so the returned
	/// links line up by index.
	static func forbiddenPairs(for people: [Participant]) -> DrawPlanner.ForbiddenPairs {
		let index = Dictionary(uniqueKeysWithValues: people.enumerated().map { ($1.objectID, $0) })
		var forbidden: DrawPlanner.ForbiddenPairs = []
		for (i, person) in people.enumerated() {
			for other in person.excludedParticipants {
				if let j = index[other.objectID] {
					forbidden.insert(DrawPlanner.Pair(i, j))
				}
			}
		}
		return forbidden
	}
}
