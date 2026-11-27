//
//  Vaccination.swift
//  Model for users/{userID}/vaccinations/{vaccinationID}
//

import Foundation
import FirebaseFirestore

struct Vaccination: Codable, Identifiable, CareRecord {
    @DocumentID var id: String?

    var petID: String            // which pet this record belongs to
    var vaccineName: String
    var vaccinationDate: Date    // Firestore saves Date as a Timestamp
    var nextDueDate: Date

    // CareRecord protocol requirements (computed, so they are not saved)
    var careTitle: String { vaccineName }
    var dueDate: Date { nextDueDate }
}
