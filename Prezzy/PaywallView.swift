//
//  PaywallView.swift
//  Prezzy
//
//  Shown when a free organiser tries to draw more than the free participant cap.
//  The purchase buttons currently call the stubbed EntitlementStore; wire them to
//  RevenueCat's paywall/packages when the SDK is added.
//

import SwiftUI

struct PaywallView: View {
	@Environment(\.dismiss) private var dismiss
	@State private var entitlements = EntitlementStore.shared
	@State private var working = false

	var body: some View {
		NavigationStack {
			VStack(spacing: 24) {
				Spacer()
				Image(systemName: "gift.fill")
					.font(.system(size: 64))
					.foregroundStyle(.tint)
				Text("Prezzy Pro")
					.font(.largeTitle.bold())
				VStack(alignment: .leading, spacing: 12) {
					FeatureRow(icon: "infinity", text: "Unlimited participants per event")
					FeatureRow(icon: "calendar", text: "Unlimited events")
					FeatureRow(icon: "heart.fill", text: "Support an indie developer")
				}
				.padding(.horizontal)
				Spacer()

				Button {
					Task { working = true; await entitlements.purchasePro(); working = false; dismiss() }
				} label: {
					Text("Upgrade to Pro").frame(maxWidth: .infinity)
				}
				.buttonStyle(.borderedProminent)
				.controlSize(.large)
				.disabled(working)

				Button("Restore Purchases") {
					Task { await entitlements.restorePurchases() }
				}
				.font(.footnote)
			}
			.padding()
			.toolbar {
				ToolbarItem(placement: .cancellationAction) {
					Button("Not Now") { dismiss() }
				}
			}
		}
	}
}

private struct FeatureRow: View {
	let icon: String
	let text: String
	var body: some View {
		Label(text, systemImage: icon)
			.font(.headline)
	}
}

#Preview { PaywallView() }
