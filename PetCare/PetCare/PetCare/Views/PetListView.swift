//
//  PetListView.swift
//  Shows all pets. Swipe a row to Edit or Delete. Tap + to add.
//  Syllabus: List, ForEach, NavigationLink, .sheet, list swipe actions,
//            HStack, VStack, Image.
//

import SwiftUI

struct PetListView: View {
    @EnvironmentObject var petViewModel: PetViewModel

    @State private var showAddForm = false
    @State private var petToEdit: Pet? = nil   // when not nil, the edit sheet opens

    var body: some View {
        List {
            if !petViewModel.errorMessage.isEmpty {
                Text(petViewModel.errorMessage)
                    .foregroundStyle(.red)
            }

            if petViewModel.pets.isEmpty {
                Text("No pets yet. Tap + to add your first pet.")
                    .foregroundStyle(.secondary)
            }

            ForEach(petViewModel.pets) { pet in
                NavigationLink {
                    PetDetailView(petID: pet.id ?? "")
                } label: {
                    PetRowView(pet: pet)
                }
                .swipeActions {
                    Button(role: .destructive) {
                        petViewModel.deletePet(pet)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }

                    Button {
                        petToEdit = pet
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                    .tint(.orange)
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle("My Pets")
        .toolbar {
            Button {
                showAddForm = true
            } label: {
                Image(systemName: "plus")
            }
        }
        // Add form
        .sheet(isPresented: $showAddForm) {
            PetFormView(petToEdit: nil)
                .environmentObject(petViewModel)
        }
        // Edit form (opens when petToEdit gets a value)
        .sheet(item: $petToEdit) { pet in
            PetFormView(petToEdit: pet)
                .environmentObject(petViewModel)
        }
    }
}

// One row in the list.
struct PetRowView: View {
    let pet: Pet

    var body: some View {
        HStack(spacing: 12) {
            PetPhotoView(pet: pet, size: 50)

            VStack(alignment: .leading, spacing: 2) {
                Text(pet.name)
                    .font(.headline)
                Text("\(pet.breed) • \(pet.petType.rawValue)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(pet.ageText)
                .font(.subheadline)
        }
        .padding(.vertical, 4)
    }
}

// Shows the pet photo, or an SF Symbol if there is no photo.
struct PetPhotoView: View {
    let pet: Pet
    var size: CGFloat = 50

    var body: some View {
        // Optional binding (if let) to safely use the optional photo data.
        if let data = pet.photoData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(Circle())
        } else {
            Image(systemName: pet.petType.iconName)
                .font(.system(size: size * 0.45))
                .foregroundStyle(Color.appGreen)
                .frame(width: size, height: size)
                .background(Color.lightGreen)
                .clipShape(Circle())
        }
    }
}
