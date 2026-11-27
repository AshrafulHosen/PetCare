//
//  PetViewModel.swift
//  CRUD for pets in Cloud Firestore: users/{userID}/pets
//  Syllabus: addSnapshotListener (real-time read), addDocument(from:) (create),
//            setData(from:) (update), delete() (delete), closures, guard let.
//

import Foundation
import Combine
import FirebaseFirestore

class PetViewModel: ObservableObject {

    @Published var pets: [Pet] = []
    @Published var errorMessage = ""

    private var listener: ListenerRegistration?
    private let service = FirebaseService.shared

    // MARK: - READ (real-time)
    func startListening() {
        guard listener == nil else { return }
        guard let petsRef = service.collection(FirebaseService.petsCollection) else { return }

        // The closure runs now AND every time the pets collection changes.
        listener = petsRef.order(by: "name").addSnapshotListener { [weak self] snapshot, error in
            if let error = error {
                self?.errorMessage = error.localizedDescription
                return
            }
            guard let documents = snapshot?.documents else { return }

            // Convert each Firestore document into a Pet (Codable).
            self?.pets = documents.compactMap { document in
                try? document.data(as: Pet.self)
            }
        }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
        pets = []
    }

    // MARK: - CREATE
    func addPet(_ pet: Pet) {
        guard let petsRef = service.collection(FirebaseService.petsCollection) else {
            errorMessage = "You are not logged in."
            return
        }
        do {
            _ = try petsRef.addDocument(from: pet) { [weak self] error in
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - UPDATE
    func updatePet(_ pet: Pet) {
        guard let petID = pet.id,
              let petsRef = service.collection(FirebaseService.petsCollection) else { return }
        do {
            try petsRef.document(petID).setData(from: pet) { [weak self] error in
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - DELETE
    func deletePet(_ pet: Pet) {
        guard let petID = pet.id,
              let petsRef = service.collection(FirebaseService.petsCollection) else { return }

        petsRef.document(petID).delete { [weak self] error in
            if let error = error {
                self?.errorMessage = error.localizedDescription
            }
        }

        // Also remove this pet's vaccination and grooming records.
        deleteRecords(in: FirebaseService.vaccinationsCollection, forPetID: petID)
        deleteRecords(in: FirebaseService.groomingCollection, forPetID: petID)
    }

    private func deleteRecords(in collectionName: String, forPetID petID: String) {
        guard let ref = service.collection(collectionName) else { return }
        ref.whereField("petID", isEqualTo: petID).getDocuments { snapshot, _ in
            snapshot?.documents.forEach { $0.reference.delete() }
        }
    }
}
