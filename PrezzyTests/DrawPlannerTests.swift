//
//  DrawPlannerTests.swift
//  PrezzyTests
//
//  Verifies the constrained-draw feasibility logic that gates the Run Draw button.
//

import Testing
@testable import Prezzy

struct DrawPlannerTests {

	@Test func tooFewParticipantsIsRejected() {
		#expect(DrawPlanner.feasibility(participantCount: 2, forbidden: []) == .tooFewParticipants(minimum: 3))
	}

	@Test func simpleGroupIsFeasible() {
		#expect(DrawPlanner.feasibility(participantCount: 4, forbidden: []) == .ok)
	}

	@Test func oneExcludedPairStillWorks() {
		// A couple who can't draw each other in a group of 4 is fine.
		let forbidden: DrawPlanner.ForbiddenPairs = [DrawPlanner.Pair(0, 1)]
		#expect(DrawPlanner.feasibility(participantCount: 4, forbidden: forbidden) == .ok)
	}

	@Test func participantExcludedFromEveryoneIsDetected() {
		// Person 0 excludes 1, 2, 3 — they can give to no one.
		let forbidden: DrawPlanner.ForbiddenPairs = [
			DrawPlanner.Pair(0, 1), DrawPlanner.Pair(0, 2), DrawPlanner.Pair(0, 3),
		]
		#expect(DrawPlanner.feasibility(participantCount: 4, forbidden: forbidden) == .participantHasNoValidGiftee(index: 0))
	}

	@Test func overConstrainedThreeWayIsImpossible() {
		// In a group of 3, if everyone excludes one other person, no derangement
		// avoiding all exclusions exists.
		let forbidden: DrawPlanner.ForbiddenPairs = [
			DrawPlanner.Pair(0, 1), DrawPlanner.Pair(1, 2), DrawPlanner.Pair(0, 2),
		]
		// Each person now has exactly one allowed giftee, and they collide.
		let result = DrawPlanner.feasibility(participantCount: 3, forbidden: forbidden)
		#expect(result == .participantHasNoValidGiftee(index: 0) || result == .noCompleteAssignment)
	}

	@Test func pairIsSymmetric() {
		#expect(DrawPlanner.Pair(2, 5) == DrawPlanner.Pair(5, 2))
	}
}
