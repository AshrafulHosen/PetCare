//
//  FirebaseService.swift
//  One place that knows the Firestore paths.
//  Every user's data lives under users/{userID}/...
//  Syllabus: class, type properties (static), lazy stored property,
//            computed property, guard let.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

class FirebaseService {

    // Type property: one shared instance for the whole app (singleton).
    static let shared = FirebaseService()

    // Type properties: collection names, so we never misspell them.
    static let usersCollection = "users"
    static let petsCollection = "pets"
    static let vaccinationsCollection = "vaccinations"
    static let groomingCollection = "grooming"

    // Lazy stored property: Firestore.firestore() is only called the first
    // time `db` is used (after FirebaseApp.configure() has run).
    lazy var db: Firestore = Firestore.firestore()

    private init() {}

    // Computed property: the logged-in user's ID (nil when logged out).
    var currentUserID: String? {
        Auth.auth().currentUser?.uid
    }

    // Returns users/{userID}/{name}, or nil if nobody is logged in.
    func collection(_ name: String) -> CollectionReference? {
        guard let userID = currentUserID else {
            return nil
        }
        return db.collection(FirebaseService.usersCollection)
            .document(userID)
            .collection(name)
    }
}
