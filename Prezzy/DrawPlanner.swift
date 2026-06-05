//
//  DrawPlanner.swift
//  Prezzy
//
//  Pure, dependency-free logic for reasoning about whether a Kris Kringle draw is
//  even possible given a set of "cannot draw each other" constraints. The *real*
//  draw runs server-side (so the organiser never sees the result), but the app
//  uses this to validate the setup before sending it up and to give clear
//  feedback when exclusions make a draw impossible.
//

import Foundation

enum DrawPlanner {
	/// A pairing constraint expressed as indices into the participant array.
	/// Symmetric: `[a, b]` means a cannot draw b *and* b cannot draw a.
	typealias ForbiddenPairs = Set<Pair>

	struct Pair: Hashable {
		let low: Int
		let high: Int
		init(_ a: Int, _ b: Int) {
			low = min(a, b)
			high = max(a, b)
		}
	}

	enum Feasibility: Equatable {
		case ok
		case tooFewParticipants(minimum: Int)
		/// Someone is excluded from everyone else, so they can never give a gift.
		case participantHasNoValidGiftee(index: Int)
		/// Constraints are individually satisfiable but no complete assignment exists.
		case noCompleteAssignment
	}

	static let minimumParticipants = 3

	/// Determines whether a valid assignment exists where nobody draws themselves
	/// or an excluded partner. Returns `.ok` when at least one assignment is
	/// possible. Does not reveal the assignment — feasibility only.
	static func feasibility(participantCount n: Int, forbidden: ForbiddenPairs) -> Feasibility {
		guard n >= minimumParticipants else {
			return .tooFewParticipants(minimum: minimumParticipants)
		}

		let allowed = allowedReceivers(count: n, forbidden: forbidden)
		for giver in 0..<n where allowed[giver].isEmpty {
			return .participantHasNoValidGiftee(index: giver)
		}

		return findAssignment(count: n, allowed: allowed) != nil ? .ok : .noCompleteAssignment
	}

	// MARK: - Internals

	/// For each giver, the set of receivers they're allowed to draw (everyone
	/// except themselves and their excluded partners).
	private static func allowedReceivers(count n: Int, forbidden: ForbiddenPairs) -> [Set<Int>] {
		var allowed = (0..<n).map { giver in
			Set(0..<n).subtracting([giver])
		}
		for pair in forbidden {
			allowed[pair.low].remove(pair.high)
			allowed[pair.high].remove(pair.low)
		}
		return allowed
	}

	/// Backtracking search for a perfect matching (a bijection giver→receiver) that
	/// respects the allowed sets. Tries the most-constrained giver first to prune
	/// quickly. Returns one valid assignment or nil if none exists.
	private static func findAssignment(count n: Int, allowed: [Set<Int>]) -> [Int]? {
		var assignment = [Int](repeating: -1, count: n)
		var taken = [Bool](repeating: false, count: n)
		var assigned = [Bool](repeating: false, count: n)

		func nextGiver() -> Int? {
			var best: Int?
			var bestOptions = Int.max
			for giver in 0..<n where !assigned[giver] {
				let options = allowed[giver].reduce(into: 0) { count, r in
					if !taken[r] { count += 1 }
				}
				if options < bestOptions {
					bestOptions = options
					best = giver
				}
			}
			return best
		}

		func backtrack(remaining: Int) -> Bool {
			guard remaining > 0 else { return true }
			guard let giver = nextGiver() else { return false }
			assigned[giver] = true
			for receiver in allowed[giver] where !taken[receiver] {
				assignment[giver] = receiver
				taken[receiver] = true
				if backtrack(remaining: remaining - 1) { return true }
				taken[receiver] = false
				assignment[giver] = -1
			}
			assigned[giver] = false
			return false
		}

		return backtrack(remaining: n) ? assignment : nil
	}
}
