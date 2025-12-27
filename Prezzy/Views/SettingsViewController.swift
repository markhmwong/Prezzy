//
//  SettingsViewController.swift
//  Prezzy
//
//  Created by Mark Wong on 27/12/2025.
//

import UIKit

class SettingsViewController: UIViewController {
    private let viewModel: SettingsViewModel

    private lazy var budgetLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Budget ($)"
        label.font = .systemFont(ofSize: 18, weight: .medium)
        return label
    }()

    private lazy var budgetTextField: UITextField = {
        let textField = UITextField()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.borderStyle = .roundedRect
        textField.keyboardType = .decimalPad
        textField.placeholder = "Enter budget"
        textField.delegate = self
        return textField
    }()

    private lazy var currentBudgetLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 16)
        label.textColor = .secondaryLabel
        return label
    }()

    private lazy var saveButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Save Budget", for: .normal)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        button.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        return button
    }()

    init(viewModel: SettingsViewModel) {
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
        title = "Settings"
        view.backgroundColor = .systemBackground

        view.addSubview(budgetLabel)
        view.addSubview(budgetTextField)
        view.addSubview(currentBudgetLabel)
        view.addSubview(saveButton)

        NSLayoutConstraint.activate([
            budgetLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            budgetLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            budgetLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            budgetTextField.topAnchor.constraint(equalTo: budgetLabel.bottomAnchor, constant: 12),
            budgetTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            budgetTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            budgetTextField.heightAnchor.constraint(equalToConstant: 44),

            currentBudgetLabel.topAnchor.constraint(equalTo: budgetTextField.bottomAnchor, constant: 8),
            currentBudgetLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            currentBudgetLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            saveButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            saveButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            saveButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            saveButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    private func bindViewModel() {
        viewModel.onBudgetUpdated = { [weak self] in
            self?.updateUI()
        }
    }

    private func updateUI() {
        let budget = viewModel.currentBudget
        budgetTextField.text = budget > 0 ? String(format: "%.2f", budget) : ""
        currentBudgetLabel.text = budget > 0 ? "Current budget: $\(String(format: "%.2f", budget))" : "No budget set"
    }

    @objc private func saveTapped() {
        guard let text = budgetTextField.text,
              let budget = Double(text), budget > 0 else {
            showAlert(title: "Invalid Budget", message: "Please enter a valid budget amount.")
            return
        }

        viewModel.updateBudget(budget)
        navigationController?.popViewController(animated: true)
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension SettingsViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
