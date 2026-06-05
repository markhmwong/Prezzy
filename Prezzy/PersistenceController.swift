//
//  PersistenceController.swift
//  Prezzy
//
//  Core Data stack for the on-device event-setup store.
//

import CoreData

struct PersistenceController {
	static let shared = PersistenceController()

	/// In-memory stack for SwiftUI previews and tests, pre-seeded with sample data.
	@MainActor
	static let preview: PersistenceController = {
		let controller = PersistenceController(inMemory: true)
		let context = controller.container.viewContext
		SampleData.populate(into: context)
		return controller
	}()

	let container: NSPersistentContainer

	init(inMemory: Bool = false) {
		container = NSPersistentContainer(name: "Prezzy")
		if inMemory {
			container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
		}
		container.loadPersistentStores { _, error in
			if let error = error as NSError? {
				fatalError("Unresolved Core Data error \(error), \(error.userInfo)")
			}
		}
		container.viewContext.automaticallyMergesChangesFromParent = true
		container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
	}

	func save() {
		let context = container.viewContext
		guard context.hasChanges else { return }
		do {
			try context.save()
		} catch {
			let nserror = error as NSError
			assertionFailure("Failed to save context: \(nserror), \(nserror.userInfo)")
		}
	}
}
