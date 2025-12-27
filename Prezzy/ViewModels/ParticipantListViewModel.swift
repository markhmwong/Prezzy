//
//  ParticipantListViewModel.swift
//  Prezzy
//
//  Created by Mark Wong on 27/12/2025.
//

import Foundation

class ParticipantListViewModel {
    weak var coordinator: AppCoordinator?
    private(set) var session: KrisKringleSession

    var onParticipantsUpdated: (() -> Void)?

    init(session: KrisKringleSession) {
        self.session = session
    }

    var participants: [Participant] {
        return session.participants
    }

    var canShuffle: Bool {
        return session.participants.count >= 3
    }

    func addParticipant(name: String, email: String) {
        let participant = Participant(name: name, email: email)
        session.participants.append(participant)
        onParticipantsUpdated?()
    }

    func removeParticipant(at index: Int) {
        guard index < session.participants.count else { return }
        session.participants.remove(at: index)
        onParticipantsUpdated?()
    }

    func updateParticipant(at index: Int, name: String, email: String) {
        guard index < session.participants.count else { return }
        var participant = session.participants[index]
        participant.name = name
        participant.email = email
        session.participants[index] = participant
        onParticipantsUpdated?()
    }

    func navigateToSettings() {
        coordinator?.showSettings()
    }

    func navigateToShuffle() {
        coordinator?.showShuffle()
    }
}
