//
//  RevealView.swift
//  Prezzy
//
//  In-app destination for a reveal link (Universal Link or prezzy:// scheme).
//  Calls the reveal Edge Function with the token and shows the single giftee.
//

import SwiftUI

struct RevealView: View {
	let token: String

	@State private var phase: Phase = .loading
	private let service = SupabaseService()

	enum Phase {
		case loading
		case loaded(RevealResult)
		case failed(String)
	}

	var body: some View {
		NavigationStack {
			Group {
				switch phase {
				case .loading:
					ProgressView("Finding your match…")
				case .loaded(let result):
					loaded(result)
				case .failed(let message):
					ContentUnavailableView("Can't Show Match", systemImage: "gift", description: Text(message))
				}
			}
			.navigationTitle("Secret Santa")
			.navigationBarTitleDisplayMode(.inline)
		}
		.task { await load() }
	}

	private func loaded(_ result: RevealResult) -> some View {
		List {
			Section {
				VStack(spacing: 8) {
					Image(systemName: "gift.fill").font(.system(size: 52)).foregroundStyle(.tint)
					Text("You're buying for").font(.subheadline).foregroundStyle(.secondary)
					Text(result.gifteeName).font(.largeTitle.bold())
					if let budget = result.budget {
						Text("Budget: " + budget.formatted(.currency(code: result.currency)))
							.foregroundStyle(.secondary)
					}
				}
				.frame(maxWidth: .infinity)
				.padding(.vertical, 8)
			}
			if !result.gifteeWishlist.isEmpty {
				Section("Their Wishlist") {
					ForEach(result.gifteeWishlist) { item in
						VStack(alignment: .leading, spacing: 2) {
							Text(item.title)
							if let note = item.note, !note.isEmpty {
								Text(note).font(.caption).foregroundStyle(.secondary)
							}
							if let urlString = item.url, let url = URL(string: urlString) {
								Link("View link", destination: url).font(.caption)
							}
						}
					}
				}
			}
		}
	}

	private func load() async {
		do {
			let result = try await service.reveal(token: token)
			phase = .loaded(result)
		} catch {
			phase = .failed((error as? SupabaseError)?.errorDescription ?? error.localizedDescription)
		}
	}
}
