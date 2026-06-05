//
//  EventDetailView.swift
//  Prezzy
//
//  An event's hub: edit details, manage participants & exclusions, run the draw,
//  and share each participant's secret reveal link.
//

import SwiftUI
import CoreData

struct EventDetailView: View {
	@Environment(\.managedObjectContext) private var context
	@ObservedObject var event: Event
	@State private var entitlements = EntitlementStore.shared

	@State private var editingDetails = false
	@State private var addingParticipant: Participant?
	@State private var showPaywall = false
	@State private var isDrawing = false
	@State private var errorMessage: String?

	private let service = SupabaseService()
	private var validation: DrawValidation { DrawValidation.evaluate(event) }

	var body: some View {
		List {
			detailsSection
			participantsSection
			if event.isDrawn {
				linksSection
			} else {
				drawSection
			}
		}
		.navigationTitle(event.wrappedName.isEmpty ? "Event" : event.wrappedName)
		.navigationBarTitleDisplayMode(.inline)
		.toolbar {
			ToolbarItem(placement: .primaryAction) {
				Button("Edit", systemImage: "pencil") { editingDetails = true }
					.disabled(event.isDrawn)
			}
		}
		.sheet(isPresented: $editingDetails) {
			EventEditView(event: event, isNew: false)
		}
		.sheet(item: $addingParticipant) { participant in
			ParticipantEditView(participant: participant, isNew: true)
		}
		.sheet(isPresented: $showPaywall) {
			PaywallView()
		}
		.alert("Couldn't Run Draw", isPresented: .constant(errorMessage != nil)) {
			Button("OK") { errorMessage = nil }
		} message: {
			Text(errorMessage ?? "")
		}
	}

	private var detailsSection: some View {
		Section("Details") {
			LabeledContent("Budget", value: event.formattedBudget)
			if let date = event.exchangeDate {
				LabeledContent("Exchange", value: date.formatted(date: .abbreviated, time: .omitted))
			}
			if event.isDrawn, let drawnAt = event.drawnAt {
				LabeledContent("Drawn", value: drawnAt.formatted(date: .abbreviated, time: .shortened))
			}
		}
	}

	@ViewBuilder
	private var participantsSection: some View {
		Section {
			if event.isDrawn {
				ForEach(event.sortedParticipants) { participant in
					ParticipantRow(participant: participant)
				}
			} else {
				ForEach(event.sortedParticipants) { participant in
					NavigationLink {
						ParticipantEditView(participant: participant, isNew: false)
					} label: {
						ParticipantRow(participant: participant)
					}
				}
				.onDelete(perform: deleteParticipants)

				Button("Add Participant", systemImage: "person.badge.plus", action: addParticipant)
			}
		} header: {
			Text("Participants (\(event.participantCount))")
		} footer: {
			if !event.isDrawn {
				Text("Tap a participant to add their wishlist or set who they can't draw.")
			}
		}
	}

	@ViewBuilder
	private var drawSection: some View {
		Section {
			if let message = validation.message {
				Label(message, systemImage: "exclamationmark.triangle")
					.font(.callout)
					.foregroundStyle(.secondary)
			}
			Button(action: runDraw) {
				HStack {
					Spacer()
					if isDrawing { ProgressView() } else { Text("Run Draw") }
					Spacer()
				}
			}
			.buttonStyle(.borderedProminent)
			.disabled(!validation.isReady || isDrawing)
		} footer: {
			Text("The draw is made privately on our server, so even you won't see who drew whom. Each person gets their own secret link.")
		}
	}

	private var linksSection: some View {
		Section {
			ForEach(event.sortedParticipants) { participant in
				if let link = participant.revealURL.flatMap(URL.init(string:)) {
					ShareLink(item: link, message: Text(shareMessage(for: participant))) {
						HStack {
							Text(participant.wrappedName.isEmpty ? "Unnamed" : participant.wrappedName)
							Spacer()
							Image(systemName: "square.and.arrow.up")
						}
					}
				} else {
					Text(participant.wrappedName)
						.foregroundStyle(.secondary)
				}
			}
		} header: {
			Label("Share Secret Links", systemImage: "link")
		} footer: {
			Text("Send each person their own link. Opening it reveals only who they're buying for.")
		}
	}

	private func shareMessage(for participant: Participant) -> String {
		"\(participant.wrappedName), here's your Secret Santa link for \(event.wrappedName). Tap to see who you're buying for — keep it secret!"
	}

	private func addParticipant() {
		let participant = Participant(context: context)
		participant.id = UUID()
		participant.event = event
		addingParticipant = participant
	}

	private func deleteParticipants(at offsets: IndexSet) {
		let people = event.sortedParticipants
		for index in offsets {
			context.delete(people[index])
		}
		PersistenceController.shared.save()
	}

	private func runDraw() {
		let people = event.sortedParticipants
		guard entitlements.canDraw(participantCount: people.count) else {
			showPaywall = true
			return
		}

		let names = people.map(\.wrappedName)
		let wishlists = people.map { person in
			person.sortedWishlist.map { WishItemPayload(title: $0.wrappedTitle, note: $0.note, url: $0.url) }
		}
		let exclusions = DrawValidation.forbiddenPairs(for: people).map { [$0.low, $0.high] }
		let budget = (event.budget as NSDecimalNumber?)?.doubleValue

		isDrawing = true
		Task {
			defer { isDrawing = false }
			do {
				let outcome = try await service.createDraw(
					name: event.wrappedName,
					budget: budget,
					currency: event.wrappedCurrencyCode,
					exchangeDate: event.exchangeDate,
					participantNames: names,
					wishlists: wishlists,
					exclusions: exclusions,
					isPro: entitlements.isPro
				)
				apply(outcome, to: people)
			} catch SupabaseError.capExceeded {
				showPaywall = true
			} catch {
				errorMessage = (error as? SupabaseError)?.errorDescription ?? error.localizedDescription
			}
		}
	}

	private func apply(_ outcome: DrawOutcome, to people: [Participant]) {
		// Links are returned in the same order the participants were sent.
		for (participant, link) in zip(people, outcome.links) {
			participant.revealURL = link.url.absoluteString
		}
		event.serverGroupId = outcome.groupId
		event.drawnAt = .now
		PersistenceController.shared.save()
		NotificationScheduler.scheduleReminder(for: event)
	}
}

private struct ParticipantRow: View {
	@ObservedObject var participant: Participant

	var body: some View {
		VStack(alignment: .leading, spacing: 2) {
			Text(participant.wrappedName.isEmpty ? "Unnamed" : participant.wrappedName)
			let wishCount = participant.sortedWishlist.count
			let exclusionCount = participant.excludedParticipants.count
			if wishCount > 0 || exclusionCount > 0 {
				HStack(spacing: 10) {
					if wishCount > 0 {
						Label("\(wishCount)", systemImage: "list.bullet")
					}
					if exclusionCount > 0 {
						Label("\(exclusionCount)", systemImage: "person.slash")
					}
				}
				.font(.caption2)
				.foregroundStyle(.secondary)
			}
		}
	}
}
