//
//  RevealModeViewModel.swift
//  Prezzy
//
//  Created by Mark Wong on 27/12/2025.
//

import Foundation

class RevealModeViewModel {
    weak var coordinator: AppCoordinator?
    private(set) var session: KrisKringleSession
    private var shuffledParticipants: [Participant] = []
    private var currentIndex: Int = 0

    var onStateChanged: (() -> Void)?

    init(session: KrisKringleSession) {
        self.session = session
        self.shuffledParticipants = session.participants.shuffled()
    }

    var hasStarted: Bool = false
    var isRevealed: Bool = false

    var currentParticipant: Participant? {
        guard hasStarted, currentIndex < shuffledParticipants.count else { return nil }
        return shuffledParticipants[currentIndex]
    }

    var currentRecipient: Participant? {
        guard let participant = currentParticipant else { return nil }
        return session.getRecipient(for: participant.id)
    }

    var progress: String {
        guard hasStarted else { return "" }
        return "\(currentIndex + 1) of \(shuffledParticipants.count)"
    }

    var canProceedToNext: Bool {
        return currentIndex < shuffledParticipants.count - 1
    }

    func start() {
        hasStarted = true
        currentIndex = 0
        isRevealed = false
        onStateChanged?()
    }

    func reveal() {
        isRevealed = true
        onStateChanged?()
    }

    func next() {
        guard canProceedToNext else { return }
        currentIndex += 1
        isRevealed = false
        onStateChanged?()
    }

    func reset() {
        hasStarted = false
        currentIndex = 0
        isRevealed = false
        shuffledParticipants = session.participants.shuffled()
        onStateChanged?()
    }
}
