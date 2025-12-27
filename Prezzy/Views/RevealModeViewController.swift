//
//  RevealModeViewController.swift
//  Prezzy
//
//  Created by Mark Wong on 27/12/2025.
//

import UIKit

class RevealModeViewController: UIViewController {
    private let viewModel: RevealModeViewModel

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Reveal Mode"
        label.font = .systemFont(ofSize: 32, weight: .bold)
        label.textAlignment = .center
        return label
    }()

    private lazy var progressLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        return label
    }()

    private lazy var instructionLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Tap Start to begin revealing assignments"
        label.font = .systemFont(ofSize: 18)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.textColor = .secondaryLabel
        return label
    }()

    private lazy var participantNameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private lazy var recipientContainerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .systemGreen.withAlphaComponent(0.1)
        view.layer.cornerRadius = 16
        view.layer.borderWidth = 2
        view.layer.borderColor = UIColor.systemGreen.cgColor
        view.isHidden = true
        return view
    }()

    private lazy var recipientLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Will give a gift to:"
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        return label
    }()

    private lazy var recipientNameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 36, weight: .bold)
        label.textAlignment = .center
        label.textColor = .systemGreen
        label.numberOfLines = 0
        return label
    }()

    private lazy var startButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Start", for: .normal)
        button.backgroundColor = .systemGreen
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.titleLabel?.font = .systemFont(ofSize: 24, weight: .bold)
        button.addTarget(self, action: #selector(startTapped), for: .touchUpInside)
        return button
    }()

    private lazy var showButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Show", for: .normal)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.titleLabel?.font = .systemFont(ofSize: 24, weight: .bold)
        button.addTarget(self, action: #selector(showTapped), for: .touchUpInside)
        button.isHidden = true
        return button
    }()

    private lazy var nextButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Next Person", for: .normal)
        button.backgroundColor = .systemPurple
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.titleLabel?.font = .systemFont(ofSize: 20, weight: .semibold)
        button.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)
        button.isHidden = true
        return button
    }()

    private lazy var resetButton: UIBarButtonItem = {
        return UIBarButtonItem(title: "Reset", style: .plain, target: self, action: #selector(resetTapped))
    }()

    init(viewModel: RevealModeViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindViewModel()
        updateUI()
    }

    private func setupUI() {
        title = "Reveal Mode"
        view.backgroundColor = .systemBackground
        navigationItem.rightBarButtonItem = resetButton

        recipientContainerView.addSubview(recipientLabel)
        recipientContainerView.addSubview(recipientNameLabel)

        view.addSubview(titleLabel)
        view.addSubview(progressLabel)
        view.addSubview(instructionLabel)
        view.addSubview(participantNameLabel)
        view.addSubview(recipientContainerView)
        view.addSubview(startButton)
        view.addSubview(showButton)
        view.addSubview(nextButton)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            progressLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            progressLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            progressLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            instructionLabel.topAnchor.constraint(equalTo: progressLabel.bottomAnchor, constant: 40),
            instructionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            instructionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),

            participantNameLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -60),
            participantNameLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            participantNameLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),

            recipientContainerView.topAnchor.constraint(equalTo: participantNameLabel.bottomAnchor, constant: 40),
            recipientContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            recipientContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            recipientContainerView.heightAnchor.constraint(greaterThanOrEqualToConstant: 120),

            recipientLabel.topAnchor.constraint(equalTo: recipientContainerView.topAnchor, constant: 16),
            recipientLabel.leadingAnchor.constraint(equalTo: recipientContainerView.leadingAnchor, constant: 16),
            recipientLabel.trailingAnchor.constraint(equalTo: recipientContainerView.trailingAnchor, constant: -16),

            recipientNameLabel.topAnchor.constraint(equalTo: recipientLabel.bottomAnchor, constant: 8),
            recipientNameLabel.leadingAnchor.constraint(equalTo: recipientContainerView.leadingAnchor, constant: 16),
            recipientNameLabel.trailingAnchor.constraint(equalTo: recipientContainerView.trailingAnchor, constant: -16),
            recipientNameLabel.bottomAnchor.constraint(equalTo: recipientContainerView.bottomAnchor, constant: -16),

            startButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            startButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            startButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            startButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            startButton.heightAnchor.constraint(equalToConstant: 60),

            showButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            showButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            showButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            showButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            showButton.heightAnchor.constraint(equalToConstant: 60),

            nextButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            nextButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            nextButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            nextButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            nextButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }

    private func bindViewModel() {
        viewModel.onStateChanged = { [weak self] in
            self?.updateUI()
        }
    }

    private func updateUI() {
        if !viewModel.hasStarted {
            // Initial state
            instructionLabel.isHidden = false
            participantNameLabel.isHidden = true
            recipientContainerView.isHidden = true
            startButton.isHidden = false
            showButton.isHidden = true
            nextButton.isHidden = true
            progressLabel.text = ""
        } else if !viewModel.isRevealed {
            // Show participant, hide recipient
            instructionLabel.isHidden = true
            participantNameLabel.isHidden = false
            participantNameLabel.text = viewModel.currentParticipant?.name ?? ""
            recipientContainerView.isHidden = true
            startButton.isHidden = true
            showButton.isHidden = false
            nextButton.isHidden = true
            progressLabel.text = viewModel.progress
        } else {
            // Show both participant and recipient
            instructionLabel.isHidden = true
            participantNameLabel.isHidden = false
            participantNameLabel.text = viewModel.currentParticipant?.name ?? ""
            recipientNameLabel.text = viewModel.currentRecipient?.name ?? "Unknown"
            recipientContainerView.isHidden = false
            startButton.isHidden = true
            showButton.isHidden = true
            nextButton.isHidden = false
            nextButton.isEnabled = viewModel.canProceedToNext

            if !viewModel.canProceedToNext {
                nextButton.setTitle("Done", for: .normal)
                nextButton.backgroundColor = .systemGreen
            } else {
                nextButton.setTitle("Next Person", for: .normal)
                nextButton.backgroundColor = .systemPurple
            }

            progressLabel.text = viewModel.progress
        }
    }

    @objc private func startTapped() {
        viewModel.start()
    }

    @objc private func showTapped() {
        viewModel.reveal()
    }

    @objc private func nextTapped() {
        if viewModel.canProceedToNext {
            viewModel.next()
        } else {
            navigationController?.popViewController(animated: true)
        }
    }

    @objc private func resetTapped() {
        let alert = UIAlertController(
            title: "Reset Reveal Mode",
            message: "This will restart the reveal process. Continue?",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Reset", style: .destructive) { [weak self] _ in
            self?.viewModel.reset()
        })

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        present(alert, animated: true)
    }
}
