//
//  SettingsViewModel.swift
//  Prezzy
//
//  Created by Mark Wong on 27/12/2025.
//

import Foundation

class SettingsViewModel {
    weak var coordinator: AppCoordinator?
    private(set) var session: KrisKringleSession

    var onBudgetUpdated: (() -> Void)?

    init(session: KrisKringleSession) {
        self.session = session
    }

    var currentBudget: Double {
        return session.budget
    }

    func updateBudget(_ budget: Double) {
        session.budget = budget
        onBudgetUpdated?()
    }
}
