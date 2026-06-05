//
//  PrezzyApp.swift
//  Prezzy
//
//  Created by Mark Wong on 27/12/2025.
//

import SwiftUI
import CoreData

@main
struct PrezzyApp: App {
	private let persistence = PersistenceController.shared
	@State private var revealToken: String?

	var body: some Scene {
		WindowGroup {
			EventsListView()
				.environment(\.managedObjectContext, persistence.container.viewContext)
				.sheet(item: $revealToken) { token in
					RevealView(token: token)
				}
				.onOpenURL { url in
					if let token = Self.revealToken(from: url) {
						revealToken = token
					}
				}
		}
	}

	/// Extracts a reveal token from either a Universal Link
	/// (https://<domain>/r/<token>) or the custom scheme (prezzy://reveal?token=…).
	static func revealToken(from url: URL) -> String? {
		if url.scheme == "prezzy" {
			let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
			return components?.queryItems?.first(where: { $0.name == "token" })?.value
		}
		// https path form: /r/<token>
		let parts = url.pathComponents.filter { $0 != "/" }
		if parts.count >= 2, parts[parts.count - 2] == "r" {
			return parts.last
		}
		return nil
	}
}

// Lets a plain String drive `.sheet(item:)`.
extension String: @retroactive Identifiable {
	public var id: String { self }
}
