//
//  Grooming.swift
//  Model for users/{userID}/grooming/{groomingID}
//

import Foundation
import FirebaseFirestore

struct Grooming: Codable, Identifiable, CareRecord {
    @DocumentID var id: String?

    var petID: String
    var groomingType: String
    var groomingDate: Date
    var nextGroomingDate: Date

    // Type property (static): shared list used by the grooming form Picker.
    static let groomingTypes = ["Bath", "Haircut", "Nail Trim", "Ear Cleaning", "Teeth Brushing", "Full Grooming"]

    // CareRecord protocol requirements
    var careTitle: String { groomingType }
    var dueDate: Date { nextGroomingDate }
}
