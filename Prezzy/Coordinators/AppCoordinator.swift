//
//  AppCoordinator.swift
//  Prezzy
//
//  Created by Mark Wong on 27/12/2025.
//

import UIKit

class AppCoordinator: Coordinator {
    var navigationController: UINavigationController
    var childCoordinators: [Coordinator] = []
    var session: KrisKringleSession

    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
        self.session = KrisKringleSession()
    }

    func start() {
        showParticipantList()
    }

    func showParticipantList() {
        let viewModel = ParticipantListViewModel(session: session)
        viewModel.coordinator = self
        let viewController = ParticipantListViewController(viewModel: viewModel)
        navigationController.pushViewController(viewController, animated: true)
    }

    func showSettings() {
        let viewModel = SettingsViewModel(session: session)
        viewModel.coordinator = self
        let viewController = SettingsViewController(viewModel: viewModel)
        navigationController.pushViewController(viewController, animated: true)
    }

    func showShuffle() {
        let viewModel = ShuffleViewModel(session: session)
        viewModel.coordinator = self
        let viewController = ShuffleViewController(viewModel: viewModel)
        navigationController.pushViewController(viewController, animated: true)
    }

    func showRevealMode() {
        let viewModel = RevealModeViewModel(session: session)
        viewModel.coordinator = self
        let viewController = RevealModeViewController(viewModel: viewModel)
        navigationController.pushViewController(viewController, animated: true)
    }
}
