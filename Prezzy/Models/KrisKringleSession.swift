//
//  KrisKringleSession.swift
//  Prezzy
//
//  Created by Mark Wong on 27/12/2025.
//

import Foundation

class KrisKringleSession: Codable {
    var participants: [Participant]
    var budget: Double
    var assignments: [UUID: UUID] // Map of giver ID to receiver ID
    var isShuffled: Bool

    init(participants: [Participant] = [], budget: Double = 0.0) {
        self.participants = participants
        self.budget = budget
        self.assignments = [:]
        self.isShuffled = false
    }

    func shuffle() -> Bool {
        guard participants.count >= 3 else { return false }

        var givers = participants
        var receivers = participants
        var newAssignments: [UUID: UUID] = [:]

        // Shuffle receivers
        receivers.shuffle()

        // Ensure no one gets themselves
        for (index, giver) in givers.enumerated() {
            var receiverIndex = index
            var attempts = 0

            // Find a valid receiver (not themselves)
            while receivers[receiverIndex].id == giver.id && attempts < receivers.count {
                receiverIndex = (receiverIndex + 1) % receivers.count
                attempts += 1
            }

            // If we couldn't find a valid assignment, reshuffle
            if receivers[receiverIndex].id == giver.id {
                return shuffle() // Recursive retry
            }

            newAssignments[giver.id] = receivers[receiverIndex].id
            receivers.remove(at: receiverIndex)
        }

        self.assignments = newAssignments
        self.isShuffled = true
        return true
    }

    func getRecipient(for giverId: UUID) -> Participant? {
        guard let recipientId = assignments[giverId] else { return nil }
        return participants.first(where: { $0.id == recipientId })
    }
}
