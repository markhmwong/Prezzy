//
//  Model+Extensions.swift
//  Prezzy
//
//  Convenience accessors over the Core Data generated classes. Core Data emits
//  optional Swift properties even for non-optional attributes, so these wrap the
//  awkward optionals/NSSets into the shapes the SwiftUI views actually want.
//

import Foundation
import CoreData

extension Event {
	var wrappedName: String { name ?? "" }
	var wrappedCurrencyCode: String { currencyCode ?? "AUD" }
	var isDrawn: Bool { drawnAt != nil }

	/// Participants sorted by name for stable display.
	var sortedParticipants: [Participant] {
		let set = participants as? Set<Participant> ?? []
		return set.sorted { $0.wrappedName.localizedCaseInsensitiveCompare($1.wrappedName) == .orderedAscending }
	}

	var participantCount: Int { participants?.count ?? 0 }

	var formattedBudget: String {
		let amount = (budget ?? 0) as Decimal
		return amount.formatted(.currency(code: wrappedCurrencyCode))
	}
}

extension Participant {
	var wrappedName: String { name ?? "" }

	var sortedWishlist: [WishlistItem] {
		let set = wishlistItems as? Set<WishlistItem> ?? []
		return set.sorted { $0.sortOrder < $1.sortOrder }
	}

	/// The other participants this person can never draw (symmetric relationship).
	var excludedParticipants: [Participant] {
		let set = exclusions as? Set<Participant> ?? []
		return set.sorted { $0.wrappedName.localizedCaseInsensitiveCompare($1.wrappedName) == .orderedAscending }
	}

	func excludes(_ other: Participant) -> Bool {
		(exclusions as? Set<Participant>)?.contains(other) ?? false
	}

	/// Toggles a symmetric exclusion with `other`. Core Data keeps the inverse in
	/// sync automatically because the relationship is its own inverse.
	func toggleExclusion(with other: Participant) {
		guard other != self else { return }
		if excludes(other) {
			removeFromExclusions(other)
		} else {
			addToExclusions(other)
		}
	}
}

extension WishlistItem {
	var wrappedTitle: String { title ?? "" }
}
