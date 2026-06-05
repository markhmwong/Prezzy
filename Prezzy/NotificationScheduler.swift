//
//  NotificationScheduler.swift
//  Prezzy
//
//  Schedules a local reminder for an event's gift-exchange date. Local
//  notifications only — no server push needed. Recipients viewing on the web
//  don't get reminders in v1.
//

import Foundation
import UserNotifications

enum NotificationScheduler {
	/// Schedules (or reschedules) a 9am reminder on the event's exchange date.
	/// Cancels any existing reminder when the date is cleared. Requests
	/// authorization on first use.
	static func scheduleReminder(for event: Event) {
		guard let eventID = event.id else { return }
		let identifier = "event-reminder-\(eventID.uuidString)"
		let center = UNUserNotificationCenter.current()

		guard let exchangeDate = event.exchangeDate else {
			center.removePendingNotificationRequests(withIdentifiers: [identifier])
			return
		}

		let name = event.wrappedName
		Task {
			let granted = (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
			guard granted else { return }

			var components = Calendar.current.dateComponents([.year, .month, .day], from: exchangeDate)
			components.hour = 9

			let content = UNMutableNotificationContent()
			content.title = "🎁 \(name.isEmpty ? "Kris Kringle" : name)"
			content.body = "Today's the gift exchange! Don't forget your present."
			content.sound = .default

			let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
			let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

			center.removePendingNotificationRequests(withIdentifiers: [identifier])
			try? await center.add(request)
		}
	}

	static func cancelReminder(for event: Event) {
		guard let eventID = event.id else { return }
		UNUserNotificationCenter.current()
			.removePendingNotificationRequests(withIdentifiers: ["event-reminder-\(eventID.uuidString)"])
	}
}
