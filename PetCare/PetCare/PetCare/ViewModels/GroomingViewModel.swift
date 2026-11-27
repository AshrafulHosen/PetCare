//
//  GroomingViewModel.swift
//  CRUD for grooming records: users/{userID}/grooming
//  Same pattern as PetViewModel.
//

import Foundation
import Combine
import FirebaseFirestore

class GroomingViewModel: ObservableObject {

    @Published var groomings: [Grooming] = []
    @Published var errorMessage = ""

    private var listener: ListenerRegistration?
    private let service = FirebaseService.shared

    // MARK: - READ (real-time, sorted by next grooming date)
    func startListening() {
        guard listener == nil else { return }
        guard let ref = service.collection(FirebaseService.groomingCollection) else { return }

        listener = ref.order(by: "nextGroomingDate").addSnapshotListener { [weak self] snapshot, error in
            if let error = error {
                self?.errorMessage = error.localizedDescription
                return
            }
            guard let documents = snapshot?.documents else { return }
            self?.groomings = documents.compactMap { try? $0.data(as: Grooming.self) }
        }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
        groomings = []
    }

    func records(for petID: String) -> [Grooming] {
        groomings.filter { $0.petID == petID }
    }

    // MARK: - CREATE
    func addGrooming(_ record: Grooming) {
        guard let ref = service.collection(FirebaseService.groomingCollection) else { return }
        do {
            _ = try ref.addDocument(from: record) { [weak self] error in
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - UPDATE
    func updateGrooming(_ record: Grooming) {
        guard let recordID = record.id,
              let ref = service.collection(FirebaseService.groomingCollection) else { return }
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
    func deleteGrooming(_ record: Grooming) {
        guard let recordID = record.id,
              let ref = service.collection(FirebaseService.groomingCollection) else { return }
        ref.document(recordID).delete { [weak self] error in
            if let error = error {
                self?.errorMessage = error.localizedDescription
            }
        }
    }
}
