//
//  Participant.swift
//  Prezzy
//
//  Created by Mark Wong on 27/12/2025.
//

import Foundation

struct Participant: Codable, Equatable {
    let id: UUID
    var name: String
    var email: String
    var assignedRecipient: Participant?

    init(id: UUID = UUID(), name: String, email: String) {
        self.id = id
        self.name = name
        self.email = email
        self.assignedRecipient = nil
    }

    static func == (lhs: Participant, rhs: Participant) -> Bool {
        return lhs.id == rhs.id
    }

    enum CodingKeys: String, CodingKey {
        case id, name, email
    }
}
