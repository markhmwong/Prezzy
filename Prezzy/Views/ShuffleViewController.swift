//
//  ShuffleViewController.swift
//  Prezzy
//
//  Created by Mark Wong on 27/12/2025.
//

import UIKit
import MessageUI

class ShuffleViewController: UIViewController {
    private let viewModel: ShuffleViewModel
    private let emailService = EmailService()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Ready to Shuffle?"
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.textAlignment = .center
        return label
    }()

    private lazy var infoStackView: UIStackView = {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .center
        return stack
    }()

    private lazy var participantCountLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18)
        label.textAlignment = .center
        return label
    }()

    private lazy var budgetLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18)
        label.textAlignment = .center
        return label
    }()

    private lazy var statusLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.textColor = .secondaryLabel
        return label
    }()

    private lazy var shuffleButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Shuffle Now!", for: .normal)
        button.backgroundColor = .systemGreen
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.titleLabel?.font = .systemFont(ofSize: 20, weight: .bold)
        button.addTarget(self, action: #selector(shuffleTapped), for: .touchUpInside)
        return button
    }()

    private lazy var sendEmailsButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Send Emails to All", for: .normal)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        button.addTarget(self, action: #selector(sendEmailsTapped), for: .touchUpInside)
        button.isHidden = true
        return button
    }()

    private lazy var revealModeButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Enter Reveal Mode", for: .normal)
        button.backgroundColor = .systemPurple
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        button.addTarget(self, action: #selector(revealModeTapped), for: .touchUpInside)
        button.isHidden = true
        return button
    }()

    init(viewModel: ShuffleViewModel) {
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
        emailService.delegate = self
    }

    private func setupUI() {
        title = "Shuffle"
        view.backgroundColor = .systemBackground

        infoStackView.addArrangedSubview(participantCountLabel)
        infoStackView.addArrangedSubview(budgetLabel)

        view.addSubview(titleLabel)
        view.addSubview(infoStackView)
        view.addSubview(statusLabel)
        view.addSubview(shuffleButton)
        view.addSubview(sendEmailsButton)
        view.addSubview(revealModeButton)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 60),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            infoStackView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 40),
            infoStackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            statusLabel.topAnchor.constraint(equalTo: infoStackView.bottomAnchor, constant: 20),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            shuffleButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            shuffleButton.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            shuffleButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            shuffleButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            shuffleButton.heightAnchor.constraint(equalToConstant: 60),

            sendEmailsButton.topAnchor.constraint(equalTo: shuffleButton.bottomAnchor, constant: 20),
            sendEmailsButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            sendEmailsButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            sendEmailsButton.heightAnchor.constraint(equalToConstant: 50),

            revealModeButton.topAnchor.constraint(equalTo: sendEmailsButton.bottomAnchor, constant: 16),
            revealModeButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            revealModeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            revealModeButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    private func bindViewModel() {
        viewModel.onShuffleCompleted = { [weak self] in
            self?.updateUI()
            self?.showSuccessAlert()
        }

        viewModel.onError = { [weak self] message in
            self?.showErrorAlert(message: message)
        }
    }

    private func updateUI() {
        participantCountLabel.text = "Participants: \(viewModel.participantCount)"
        budgetLabel.text = "Budget: \(viewModel.budget)"

        if viewModel.isShuffled {
            statusLabel.text = "Assignments complete! You can now send emails or enter reveal mode."
            shuffleButton.isHidden = true
            sendEmailsButton.isHidden = false
            revealModeButton.isHidden = false
        } else {
            statusLabel.text = "Tap the button below to randomly assign gift recipients"
            shuffleButton.isHidden = false
            sendEmailsButton.isHidden = true
            revealModeButton.isHidden = true
        }
    }

    @objc private func shuffleTapped() {
        viewModel.performShuffle()
    }

    @objc private func sendEmailsTapped() {
        let alert = UIAlertController(
            title: "Send Emails",
            message: "This will send an email to each participant with their assigned recipient. Continue?",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Send", style: .default) { [weak self] _ in
            self?.sendEmails()
        })

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        present(alert, animated: true)
    }

    @objc private func revealModeTapped() {
        viewModel.navigateToRevealMode()
    }

    private func sendEmails() {
        emailService.sendAssignmentEmails(session: viewModel.session, from: self)
    }

    private func showSuccessAlert() {
        showAlert(title: "Success!", message: "Participants have been shuffled and assigned!")
    }

    private func showErrorAlert(message: String) {
        showAlert(title: "Error", message: message)
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension ShuffleViewController: EmailServiceDelegate {
    func emailServiceDidFinish(result: EmailService.EmailResult) {
        switch result {
        case .sent:
            showAlert(title: "Success", message: "Emails have been sent to all participants!")
        case .saved:
            showAlert(title: "Saved", message: "Emails have been saved as drafts.")
        case .cancelled:
            break
        case .failed(let error):
            showAlert(title: "Error", message: "Failed to send emails: \(error.localizedDescription)")
        }
    }
}
