//
//  SupabaseService.swift
//  Prezzy
//
//  Thin URLSession client for the two Edge Functions. Deliberately dependency-free
//  (no Supabase SDK) — the calls are simple HTTPS POSTs/GETs. The draw is computed
//  server-side; this client only ever receives the share links back, never the
//  giver→giftee mapping.
//

import Foundation

// MARK: - Wire types

struct DrawLink: Decodable, Identifiable {
	let recipientName: String
	let token: String
	let url: URL
	var id: String { token }
}

struct DrawOutcome: Decodable {
	let groupId: UUID
	let links: [DrawLink]
}

struct WishItemPayload: Encodable {
	let title: String
	let note: String?
	let url: String?
}

struct RevealResult: Decodable {
	struct Wish: Decodable, Identifiable {
		let title: String
		let note: String?
		let url: String?
		var id: String { title + (note ?? "") }
	}
	let recipientName: String
	let gifteeName: String
	let gifteeWishlist: [Wish]
	let budget: Double?
	let currency: String
	let firstView: Bool
}

enum SupabaseError: LocalizedError {
	case notConfigured
	case capExceeded(cap: Int)
	case drawInfeasible(reason: String?)
	case notFound
	case server(String)
	case transport(Error)

	var errorDescription: String? {
		switch self {
		case .notConfigured:
			return "The backend isn't configured yet. Add your Supabase URL and key in AppConfig."
		case .capExceeded(let cap):
			return "Free events are limited to \(cap) participants. Upgrade to Prezzy Pro for unlimited."
		case .drawInfeasible:
			return "These exclusions make a draw impossible. Try removing some."
		case .notFound:
			return "We couldn't find that match."
		case .server(let message):
			return message
		case .transport(let error):
			return error.localizedDescription
		}
	}
}

// MARK: - Service

struct SupabaseService {
	var session: URLSession = .shared

	/// Sends the event setup to `create_draw`. Returns one share link per
	/// participant. Does NOT learn who drew whom.
	func createDraw(
		name: String,
		budget: Double?,
		currency: String,
		exchangeDate: Date?,
		participantNames: [String],
		wishlists: [[WishItemPayload]],
		exclusions: [[Int]],
		isPro: Bool
	) async throws -> DrawOutcome {
		guard AppConfig.isBackendConfigured else { throw SupabaseError.notConfigured }

		struct Body: Encodable {
			let organiserId: String
			let name: String
			let budget: Double?
			let currency: String
			let exchangeDate: String?
			let participants: [P]
			let exclusions: [[Int]]
			let isPro: Bool
			struct P: Encodable { let name: String; let wishlist: [WishItemPayload] }
		}

		let isoDay = exchangeDate.map { ISO8601DateFormatter.day.string(from: $0) }
		let participants = zip(participantNames, wishlists).map { Body.P(name: $0, wishlist: $1) }
		let body = Body(
			organiserId: AppConfig.organiserID, name: name, budget: budget,
			currency: currency, exchangeDate: isoDay, participants: participants,
			exclusions: exclusions, isPro: isPro
		)

		let request = makeRequest(path: "create_draw", method: "POST", body: body)
		return try await send(request)
	}

	/// Looks up a single match by token (used by the in-app reveal screen).
	func reveal(token: String) async throws -> RevealResult {
		guard AppConfig.isBackendConfigured else { throw SupabaseError.notConfigured }
		var components = URLComponents(url: AppConfig.functionsBaseURL.appending(path: "reveal"), resolvingAgainstBaseURL: false)!
		components.queryItems = [URLQueryItem(name: "token", value: token)]
		var request = URLRequest(url: components.url!)
		request.setValue(AppConfig.supabaseAnonKey, forHTTPHeaderField: "apikey")
		request.setValue("Bearer \(AppConfig.supabaseAnonKey)", forHTTPHeaderField: "Authorization")
		return try await send(request)
	}

	// MARK: - Plumbing

	private func makeRequest(path: String, method: String, body: some Encodable) -> URLRequest {
		var request = URLRequest(url: AppConfig.functionsBaseURL.appending(path: path))
		request.httpMethod = method
		request.setValue("application/json", forHTTPHeaderField: "Content-Type")
		request.setValue(AppConfig.supabaseAnonKey, forHTTPHeaderField: "apikey")
		request.setValue("Bearer \(AppConfig.supabaseAnonKey)", forHTTPHeaderField: "Authorization")
		request.httpBody = try? JSONEncoder().encode(body)
		return request
	}

	private func send<T: Decodable>(_ request: URLRequest) async throws -> T {
		let data: Data
		let response: URLResponse
		do {
			(data, response) = try await session.data(for: request)
		} catch {
			throw SupabaseError.transport(error)
		}
		guard let http = response as? HTTPURLResponse else {
			throw SupabaseError.server("Unexpected response.")
		}

		guard (200..<300).contains(http.statusCode) else {
			throw mapError(status: http.statusCode, data: data)
		}
		do {
			return try JSONDecoder().decode(T.self, from: data)
		} catch {
			throw SupabaseError.server("Couldn't read the server response.")
		}
	}

	private func mapError(status: Int, data: Data) -> SupabaseError {
		struct APIError: Decodable { let error: String?; let cap: Int?; let reason: String? }
		let api = try? JSONDecoder().decode(APIError.self, from: data)
		switch api?.error {
		case "cap_exceeded": return .capExceeded(cap: api?.cap ?? AppConfig.freeParticipantCap)
		case "draw_infeasible": return .drawInfeasible(reason: api?.reason)
		case "not_found": return .notFound
		default: return .server(api?.error ?? "Something went wrong (\(status)).")
		}
	}
}

private extension ISO8601DateFormatter {
	static let day: ISO8601DateFormatter = {
		let f = ISO8601DateFormatter()
		f.formatOptions = [.withFullDate]
		return f
	}()
}
