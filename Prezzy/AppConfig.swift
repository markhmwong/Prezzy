//
//  AppConfig.swift
//  Prezzy
//
//  Central place for backend configuration. Fill in the Supabase values after
//  creating the project (Settings → API). The anon key is safe to ship in the
//  client; the service-role key must NEVER appear here — it lives only in the
//  Edge Function environment.
//

import Foundation

enum AppConfig {
	/// e.g. "https://abcdefgh.supabase.co"
	static let supabaseURL = URL(string: "https://YOUR_PROJECT_REF.supabase.co")!
	/// Public anon key from Supabase → Settings → API.
	static let supabaseAnonKey = "YOUR_SUPABASE_ANON_KEY"

	/// Edge Functions base, e.g. "https://abcdefgh.functions.supabase.co"
	static var functionsBaseURL: URL {
		supabaseURL.appending(path: "functions/v1")
	}

	/// Free tier limit. Beyond this, the organiser must be Pro. Mirrored in the
	/// create_draw Edge Function (FREE_PARTICIPANT_CAP).
	static let freeParticipantCap = 8

	/// True once Supabase has actually been configured (lets the UI degrade
	/// gracefully while the backend isn't wired up yet).
	static var isBackendConfigured: Bool {
		!supabaseURL.absoluteString.contains("YOUR_PROJECT_REF") &&
		!supabaseAnonKey.hasPrefix("YOUR_")
	}

	/// Stable, anonymous per-install identifier used only to group an organiser's
	/// events server-side. Not personally identifying.
	static var organiserID: String {
		let key = "prezzy.organiserID"
		if let existing = UserDefaults.standard.string(forKey: key) { return existing }
		let id = UUID().uuidString
		UserDefaults.standard.set(id, forKey: key)
		return id
	}
}
