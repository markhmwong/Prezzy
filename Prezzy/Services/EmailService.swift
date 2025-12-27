//
//  EmailService.swift
//  Prezzy
//
//  Created by Mark Wong on 27/12/2025.
//

import MessageUI
import UIKit

protocol EmailServiceDelegate: AnyObject {
    func emailServiceDidFinish(result: EmailService.EmailResult)
}

class EmailService: NSObject {
    enum EmailResult {
        case sent
        case saved
        case cancelled
        case failed(Error)
    }

    weak var delegate: EmailServiceDelegate?
    private var presentingViewController: UIViewController?

    func sendAssignmentEmails(session: KrisKringleSession, from viewController: UIViewController) {
        guard MFMailComposeViewController.canSendMail() else {
            showCannotSendMailAlert(from: viewController)
            return
        }

        presentingViewController = viewController

        // Send emails one by one
        sendNextEmail(session: session, participantIndex: 0)
    }

    private func sendNextEmail(session: KrisKringleSession, participantIndex: Int) {
        guard participantIndex < session.participants.count else {
            delegate?.emailServiceDidFinish(result: .sent)
            return
        }

        let participant = session.participants[participantIndex]
        guard let recipient = session.getRecipient(for: participant.id) else {
            sendNextEmail(session: session, participantIndex: participantIndex + 1)
            return
        }

        let mailComposer = MFMailComposeViewController()
        mailComposer.mailComposeDelegate = self
        mailComposer.setToRecipients([participant.email])
        mailComposer.setSubject("🎅 Your Kris Kringle Assignment!")

        let budgetText = session.budget > 0 ? "Budget: $\(String(format: "%.2f", session.budget))" : "No budget set"

        let body = """
        Hi \(participant.name)! 🎄

        You've been assigned to give a gift to:

        🎁 \(recipient.name)

        \(budgetText)

        Happy gifting!

        ---
        This email was sent from the Prezzy Kris Kringle app
        """

        mailComposer.setMessageBody(body, isHTML: false)

        presentingViewController?.present(mailComposer, animated: true)
    }

    private func showCannotSendMailAlert(from viewController: UIViewController) {
        let alert = UIAlertController(
            title: "Cannot Send Email",
            message: "Your device is not configured to send emails. Please set up an email account in Settings.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        viewController.present(alert, animated: true)
        delegate?.emailServiceDidFinish(result: .failed(NSError(domain: "EmailService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Mail not configured"])))
    }
}

extension EmailService: MFMailComposeViewControllerDelegate {
    func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
        controller.dismiss(animated: true)

        switch result {
        case .sent:
            delegate?.emailServiceDidFinish(result: .sent)
        case .saved:
            delegate?.emailServiceDidFinish(result: .saved)
        case .cancelled:
            delegate?.emailServiceDidFinish(result: .cancelled)
        case .failed:
            if let error = error {
                delegate?.emailServiceDidFinish(result: .failed(error))
            }
        @unknown default:
            break
        }
    }
}
