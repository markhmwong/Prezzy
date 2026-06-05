//
//  EntitlementStore.swift
//  Prezzy
//
//  Single source of truth for whether the organiser has Prezzy Pro. Today it's a
//  local stub backed by UserDefaults so the free/Pro gating is fully wired and
//  testable. Swap the marked section for RevenueCat once the SDK is added:
//
//    import RevenueCat
//    Purchases.configure(withAPIKey: "<public key>")
//    // refresh(): Purchases.shared.customerInfo → isPro = info.entitlements["pro"]?.isActive == true
//    // purchase(): Purchases.shared.purchase(package:) then refresh()
//
//  The rest of the app only talks to this type, so that swap is isolated.
//

import Foundation
import Observation

@MainActor
@Observable
final class EntitlementStore {
	static let shared = EntitlementStore()

	private let key = "prezzy.isPro"

	private(set) var isPro: Bool {
		didSet { UserDefaults.standard.set(isPro, forKey: key) }
	}

	/// Free events are capped at this many participants.
	var participantCap: Int { isPro ? .max : AppConfig.freeParticipantCap }

	private init() {
		isPro = UserDefaults.standard.bool(forKey: key)
	}

	func canDraw(participantCount: Int) -> Bool {
		participantCount <= participantCap
	}

	// MARK: - Purchase flow (stubbed; replace with RevenueCat)

	func purchasePro() async {
		// TODO(RevenueCat): present/await real purchase. Stubbed for now.
		isPro = true
	}

	func restorePurchases() async {
		// TODO(RevenueCat): Purchases.shared.restorePurchases()
	}
}
