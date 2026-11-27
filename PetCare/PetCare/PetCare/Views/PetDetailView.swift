//
//  PetDetailView.swift
//  Shows one pet and links to its vaccination and grooming records.
//  Syllabus: optional binding (if let), computed property, NavigationLink,
//            passing an @ObservedObject to child views, .sheet.
//

import SwiftUI

struct PetDetailView: View {
    @EnvironmentObject var petViewModel: PetViewModel
    @EnvironmentObject var vaccinationViewModel: VaccinationViewModel
    @EnvironmentObject var groomingViewModel: GroomingViewModel
    @Environment(\.dismiss) private var dismiss

    let petID: String
    @State private var showEditForm = false
    @State private var showDeleteAlert = false

    // Always read the latest version of the pet from the view model,
    // so the screen updates after editing.
    var pet: Pet? {
        petViewModel.pets.first { $0.id == petID }
    }

    var body: some View {
        if let pet = pet {
            List {
                Section {
                    HStack {
                        Spacer()
                        PetPhotoView(pet: pet, size: 120)
                        Spacer()
                    }
                }

                Section("Information") {
                    LabeledContent("Name", value: pet.name)
                    LabeledContent("Breed", value: pet.breed)
                    LabeledContent("Age", value: pet.ageText)
                    LabeledContent("Type", value: pet.petType.rawValue)
                }

                Section("Health & Care") {
                    NavigationLink {
                        // Pass the view model as an @ObservedObject
                        VaccinationView(pet: pet, viewModel: vaccinationViewModel)
                    } label: {
                        Label("Vaccinations (\(vaccinationViewModel.records(for: petID).count))",
                              systemImage: "syringe")
                    }

                    NavigationLink {
                        GroomingView(pet: pet, viewModel: groomingViewModel)
                    } label: {
                        Label("Grooming (\(groomingViewModel.records(for: petID).count))",
                              systemImage: "scissors")
                    }
                }

                Section {
                    Button(role: .destructive) {
                        showDeleteAlert = true
                    } label: {
                        Label("Delete Pet", systemImage: "trash")
                    }
                }
            }
            .navigationTitle(pet.name)
            .toolbar {
                Button("Edit") { showEditForm = true }
            }
            .sheet(isPresented: $showEditForm) {
                PetFormView(petToEdit: pet)
                    .environmentObject(petViewModel)
            }
            .alert("Delete Pet?", isPresented: $showDeleteAlert) {
                Button("Delete", role: .destructive) {
                    petViewModel.deletePet(pet)
                    dismiss()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This will permanently delete \(pet.name) and all of their vaccination and grooming records.")
            }
        } else {
            Text("This pet was deleted.")
                .foregroundStyle(.secondary)
        }
    }
}
