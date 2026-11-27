//
//  Pet.swift
//  Model for one pet stored in Firestore: users/{userID}/pets/{petID}
//  Syllabus: struct, enum, Codable, Identifiable, @DocumentID,
//            stored & computed properties, switch on enum.
//

import Foundation
import FirebaseFirestore

// Enum with String raw values. Codable lets Firestore save it as "Dog", "Cat"...
// CaseIterable gives us PetType.allCases for the Picker.
enum PetType: String, Codable, CaseIterable {
    case dog = "Dog"
    case cat = "Cat"
    case bird = "Bird"
    case rabbit = "Rabbit"
    case fish = "Fish"
    case other = "Other"

    // Computed property using an exhaustive switch (every case handled, no default needed).
    var iconName: String {
        switch self {
        case .dog: return "dog.fill"
        case .cat: return "cat.fill"
        case .bird: return "bird.fill"
        case .rabbit: return "hare.fill"
        case .fish: return "fish.fill"
        case .other: return "pawprint.fill"
        }
    }
}

struct Pet: Codable, Identifiable {
    // @DocumentID: Firestore automatically fills this with the document's ID
    // when we read the document. It is NOT saved as a field.
    @DocumentID var id: String?

    // Stored properties (saved in Firestore)
    var name: String
    var breed: String
    var age: Int
    var petType: PetType
    var photoData: Data? = nil      // optional small JPEG photo

    // Computed property (NOT saved, calculated every time it is read)
    var ageText: String {
        age == 1 ? "1 year" : "\(age) years"   // ternary operator
    }
}
