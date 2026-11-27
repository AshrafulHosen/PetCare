//
//  VaccinationViewModel.swift
//  CRUD for vaccination records: users/{userID}/vaccinations
//  Same pattern as PetViewModel.
//

import Foundation
import Combine
import FirebaseFirestore

class VaccinationViewModel: ObservableObject {

    @Published var vaccinations: [Vaccination] = []
    @Published var errorMessage = ""

    private var listener: ListenerRegistration?
    private let service = FirebaseService.shared

    // MARK: - READ (real-time, sorted by next due date)
    func startListening() {
        guard listener == nil else { return }
        guard let ref = service.collection(FirebaseService.vaccinationsCollection) else { return }

        listener = ref.order(by: "nextDueDate").addSnapshotListener { [weak self] snapshot, error in
            if let error = error {
                self?.errorMessage = error.localizedDescription
                return
            }
            guard let documents = snapshot?.documents else { return }
            self?.vaccinations = documents.compactMap { try? $0.data(as: Vaccination.self) }
        }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
        vaccinations = []
    }

    // Only the records of one pet (closure with $0 shorthand)
    func records(for petID: String) -> [Vaccination] {
        vaccinations.filter { $0.petID == petID }
    }

    // MARK: - CREATE
    func addVaccination(_ record: Vaccination) {
        errorMessage = ""
        guard let ref = service.collection(FirebaseService.vaccinationsCollection) else {
            errorMessage = "You are not logged in."
            print("VaccinationViewModel: cannot save, no logged-in user.")
            return
        }
        do {
            let docRef = try ref.addDocument(from: record) { [weak self] error in
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    print("VaccinationViewModel Firestore write error:", error.localizedDescription)
                } else {
                    print("VaccinationViewModel saved to Firestore at:", ref.path)
                }
            }
            print("VaccinationViewModel queued write at:", docRef.path)
        } catch {
            errorMessage = error.localizedDescription
            print("VaccinationViewModel encode error:", error.localizedDescription)
        }
    }

    // MARK: - UPDATE
    func updateVaccination(_ record: Vaccination) {
        guard let recordID = record.id,
              let ref = service.collection(FirebaseService.vaccinationsCollection) else { return }
        do {
            try ref.document(recordID).setData(from: record) { [weak self] error in
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - DELETE
    func deleteVaccination(_ record: Vaccination) {
        guard let recordID = record.id,
              let ref = service.collection(FirebaseService.vaccinationsCollection) else { return }
        ref.document(recordID).delete { [weak self] error in
            if let error = error {
                self?.errorMessage = error.localizedDescription
            }
        }
    }
}
