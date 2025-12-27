//
//  ParticipantListViewController.swift
//  Prezzy
//
//  Created by Mark Wong on 27/12/2025.
//

import UIKit

class ParticipantListViewController: UIViewController {
    private let viewModel: ParticipantListViewModel

    private lazy var tableView: UITableView = {
        let table = UITableView()
        table.translatesAutoresizingMaskIntoConstraints = false
        table.register(UITableViewCell.self, forCellReuseIdentifier: "ParticipantCell")
        table.delegate = self
        table.dataSource = self
        return table
    }()

    private lazy var addButton: UIBarButtonItem = {
        return UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(addParticipantTapped))
    }()

    private lazy var settingsButton: UIBarButtonItem = {
        return UIBarButtonItem(image: UIImage(systemName: "gear"), style: .plain, target: self, action: #selector(settingsTapped))
    }()

    private lazy var shuffleButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Shuffle & Assign", for: .normal)
        button.backgroundColor = .systemGreen
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        button.addTarget(self, action: #selector(shuffleTapped), for: .touchUpInside)
        return button
    }()

    init(viewModel: ParticipantListViewModel) {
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
    }

    private func setupUI() {
        title = "Kris Kringle"
        view.backgroundColor = .systemBackground

        navigationItem.rightBarButtonItems = [addButton, settingsButton]

        view.addSubview(tableView)
        view.addSubview(shuffleButton)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: shuffleButton.topAnchor, constant: -16),

            shuffleButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            shuffleButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            shuffleButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            shuffleButton.heightAnchor.constraint(equalToConstant: 50)
        ])

        updateShuffleButtonState()
    }

    private func bindViewModel() {
        viewModel.onParticipantsUpdated = { [weak self] in
            self?.tableView.reloadData()
            self?.updateShuffleButtonState()
        }
    }

    private func updateShuffleButtonState() {
        shuffleButton.isEnabled = viewModel.canShuffle
        shuffleButton.alpha = viewModel.canShuffle ? 1.0 : 0.5
    }

    @objc private func addParticipantTapped() {
        showAddParticipantAlert()
    }

    @objc private func settingsTapped() {
        viewModel.navigateToSettings()
    }

    @objc private func shuffleTapped() {
        viewModel.navigateToShuffle()
    }

    private func showAddParticipantAlert(editIndex: Int? = nil) {
        let isEditing = editIndex != nil
        let title = isEditing ? "Edit Participant" : "Add Participant"

        let alert = UIAlertController(title: title, message: nil, preferredStyle: .alert)

        alert.addTextField { textField in
            textField.placeholder = "Name"
            if let index = editIndex {
                textField.text = self.viewModel.participants[index].name
            }
        }

        alert.addTextField { textField in
            textField.placeholder = "Email"
            textField.keyboardType = .emailAddress
            if let index = editIndex {
                textField.text = self.viewModel.participants[index].email
            }
        }

        let saveAction = UIAlertAction(title: "Save", style: .default) { [weak self] _ in
            guard let name = alert.textFields?[0].text, !name.isEmpty,
                  let email = alert.textFields?[1].text, !email.isEmpty else {
                return
            }

            if let index = editIndex {
                self?.viewModel.updateParticipant(at: index, name: name, email: email)
            } else {
                self?.viewModel.addParticipant(name: name, email: email)
            }
        }

        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)

        alert.addAction(saveAction)
        alert.addAction(cancelAction)

        present(alert, animated: true)
    }
}

extension ParticipantListViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.participants.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ParticipantCell", for: indexPath)
        let participant = viewModel.participants[indexPath.row]

        var content = cell.defaultContentConfiguration()
        content.text = participant.name
        content.secondaryText = participant.email
        cell.contentConfiguration = content

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        showAddParticipantAlert(editIndex: indexPath.row)
    }

    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            viewModel.removeParticipant(at: indexPath.row)
        }
    }
}
