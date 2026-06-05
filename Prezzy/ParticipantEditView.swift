//
//  ParticipantEditView.swift
//  Prezzy
//
//  Edit a participant: name, contact, wishlist, and who they can't draw.
//

import SwiftUI
import CoreData

struct ParticipantEditView: View {
	@Environment(\.managedObjectContext) private var context
	@Environment(\.dismiss) private var dismiss

	@ObservedObject var participant: Participant
	let isNew: Bool

	@State private var name: String = ""
	@State private var contact: String = ""
	@State private var addingWishlistItem: WishlistItem?

	private var otherParticipants: [Participant] {
		(participant.event?.sortedParticipants ?? []).filter { $0 != participant }
	}

	var body: some View {
		formContent
			.navigationTitle(isNew ? "New Participant" : name.isEmpty ? "Participant" : name)
			.navigationBarTitleDisplayMode(.inline)
			.toolbar { toolbarContent }
			.onAppear(perform: load)
			.onDisappear { if !isNew { save() } }
			.sheet(item: $addingWishlistItem) { item in
				WishlistItemEditView(item: item)
			}
	}

	@ViewBuilder
	private var formContent: some View {
		Form {
			Section("Details") {
				TextField("Name", text: $name)
					.textInputAutocapitalization(.words)
				TextField("Email or phone (optional)", text: $contact)
					.keyboardType(.emailAddress)
					.textInputAutocapitalization(.never)
					.autocorrectionDisabled()
			}

			wishlistSection

			if !isNew {
				exclusionsSection
			}
		}
	}

	private var wishlistSection: some View {
		Section {
			ForEach(participant.sortedWishlist) { item in
				VStack(alignment: .leading, spacing: 2) {
					Text(item.wrappedTitle)
					if let note = item.note, !note.isEmpty {
						Text(note).font(.caption).foregroundStyle(.secondary)
					}
				}
			}
			.onDelete(perform: deleteWishlistItems)
			Button("Add Idea", systemImage: "plus", action: addWishlistItem)
		} header: {
			Text("Wishlist")
		} footer: {
			Text("Gift ideas the person who draws them will see.")
		}
	}

	private var exclusionsSection: some View {
		Section {
			if otherParticipants.isEmpty {
				Text("Add more participants to set exclusions.")
					.foregroundStyle(.secondary)
			} else {
				ForEach(otherParticipants) { other in
					Button {
						participant.toggleExclusion(with: other)
						PersistenceController.shared.save()
					} label: {
						HStack {
							Text(other.wrappedName.isEmpty ? "Unnamed" : other.wrappedName)
								.foregroundStyle(.primary)
							Spacer()
							if participant.excludes(other) {
								Image(systemName: "checkmark")
									.foregroundStyle(.tint)
							}
						}
					}
				}
			}
		} header: {
			Text("Can't Draw")
		} footer: {
			Text("Selected people will never be assigned to \(name.isEmpty ? "this person" : name). This applies both ways.")
		}
	}

	@ToolbarContentBuilder
	private var toolbarContent: some ToolbarContent {
		if isNew {
			ToolbarItem(placement: .cancellationAction) {
				Button("Cancel", role: .cancel, action: cancel)
			}
			ToolbarItem(placement: .confirmationAction) {
				Button("Add", action: addAndDismiss)
					.disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
			}
		}
	}

	private func load() {
		name = participant.wrappedName
		contact = participant.contact ?? ""
	}

	private func save() {
		participant.name = name.trimmingCharacters(in: .whitespaces)
		let trimmedContact = contact.trimmingCharacters(in: .whitespaces)
		participant.contact = trimmedContact.isEmpty ? nil : trimmedContact
		PersistenceController.shared.save()
	}

	private func addAndDismiss() {
		save()
		dismiss()
	}

	private func cancel() {
		context.delete(participant)
		PersistenceController.shared.save()
		dismiss()
	}

	private func addWishlistItem() {
		let item = WishlistItem(context: context)
		item.id = UUID()
		item.sortOrder = Int16(participant.sortedWishlist.count)
		item.participant = participant
		addingWishlistItem = item
	}

	private func deleteWishlistItems(at offsets: IndexSet) {
		let items = participant.sortedWishlist
		for index in offsets {
			context.delete(items[index])
		}
		PersistenceController.shared.save()
	}
}

struct WishlistItemEditView: View {
	@Environment(\.managedObjectContext) private var context
	@Environment(\.dismiss) private var dismiss

	@ObservedObject var item: WishlistItem

	@State private var title: String = ""
	@State private var note: String = ""
	@State private var url: String = ""

	var body: some View {
		NavigationStack {
			Form {
				TextField("Idea", text: $title)
				TextField("Note (optional)", text: $note, axis: .vertical)
					.lineLimit(2...4)
				TextField("Link (optional)", text: $url)
					.keyboardType(.URL)
					.textInputAutocapitalization(.never)
					.autocorrectionDisabled()
			}
			.navigationTitle("Gift Idea")
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .cancellationAction) {
					Button("Cancel", role: .cancel, action: cancel)
				}
				ToolbarItem(placement: .confirmationAction) {
					Button("Save", action: save)
						.disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
				}
			}
			.onAppear {
				title = item.wrappedTitle
				note = item.note ?? ""
				url = item.url ?? ""
			}
		}
		.interactiveDismissDisabled()
	}

	private func save() {
		item.title = title.trimmingCharacters(in: .whitespaces)
		let trimmedNote = note.trimmingCharacters(in: .whitespaces)
		item.note = trimmedNote.isEmpty ? nil : trimmedNote
		let trimmedURL = url.trimmingCharacters(in: .whitespaces)
		item.url = trimmedURL.isEmpty ? nil : trimmedURL
		PersistenceController.shared.save()
		dismiss()
	}

	private func cancel() {
		context.delete(item)
		PersistenceController.shared.save()
		dismiss()
	}
}
