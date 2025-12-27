//
//  ShuffleViewModel.swift
//  Prezzy
//
//  Created by Mark Wong on 27/12/2025.
//

import Foundation

class ShuffleViewModel {
    weak var coordinator: AppCoordinator?
    var session: KrisKringleSession

    var onShuffleCompleted: (() -> Void)?
    var onError: ((String) -> Void)?

    init(session: KrisKringleSession) {
        self.session = session
    }

    var isShuffled: Bool {
        return session.isShuffled
    }

    var budget: String {
        return session.budget > 0 ? "$\(String(format: "%.2f", session.budget))" : "Not set"
    }

    var participantCount: Int {
        return session.participants.count
    }

    func performShuffle() {
        if session.shuffle() {
            onShuffleCompleted?()
        } else {
            onError?("Failed to shuffle. Please ensure you have at least 3 participants.")
        }
    }

    func navigateToRevealMode() {
        coordinator?.showRevealMode()
    }

    func sendEmails() {
        // This will be handled by the email service
    }
}
