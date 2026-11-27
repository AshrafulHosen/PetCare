//
//  PetFormView.swift
//  One form used for BOTH adding and editing a pet.
//  Syllabus: Form, @State, @Binding (PetTypePicker), Stepper, Picker,
//            PhotosPicker, optional binding, guard, ternary operator.
//

import SwiftUI
import PhotosUI

struct PetFormView: View {
    @EnvironmentObject var petViewModel: PetViewModel
    @Environment(\.dismiss) private var dismiss

    // nil = Add mode, not nil = Edit mode
    let petToEdit: Pet?

    @State private var name = ""
    @State private var breed = ""
    @State private var age = 1
    @State private var petType: PetType = .dog
    @State private var photoData: Data? = nil
    @State private var selectedPhoto: PhotosPickerItem? = nil
    @State private var errorMessage = ""

    var isEditing: Bool {
        petToEdit != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Pet Details") {
                    TextField("Pet Name", text: $name)
                    TextField("Breed", text: $breed)
                    Stepper("Age: \(age) year(s)", value: $age, in: 0...40)
                    PetTypePicker(selection: $petType)   // pass a Binding
                }

                Section("Photo (optional)") {
                    HStack {
                        if let data = photoData, let uiImage = UIImage(data: data) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 60, height: 60)
                                .clipShape(Circle())
                        } else {
                            Image(systemName: "photo.circle")
                                .font(.system(size: 50))
                                .foregroundStyle(.gray)
                        }

                        PhotosPicker(selection: $selectedPhoto, matching: .images) {
                            Text("Choose Photo")
                        }
                    }

                    if photoData != nil {
                        Button("Remove Photo", role: .destructive) {
                            photoData = nil
                            selectedPhoto = nil
                        }
                    }
                }

                if !errorMessage.isEmpty {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(isEditing ? "Edit Pet" : "Add Pet")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { savePet() }
                }
            }
            .onAppear(perform: loadExistingPet)
            .onChange(of: selectedPhoto) {
                loadSelectedPhoto()
            }
        }
    }

    // Fill the form when editing.
    private func loadExistingPet() {
        guard let pet = petToEdit else { return }
        name = pet.name
        breed = pet.breed
        age = pet.age
        petType = pet.petType
        photoData = pet.photoData
    }

    // Read the picked photo and make it small.
    private func loadSelectedPhoto() {
        guard let item = selectedPhoto else { return }
        Task {
            if let data = try? await item.loadTransferable(type: Data.self) {
                photoData = ImageHelper.compressedJPEG(from: data)
            } else {
                errorMessage = "Could not load the selected photo."
            }
        }
    }

    private func savePet() {
        let cleanName = name.trimmingCharacters(in: .whitespaces)
        let cleanBreed = breed.trimmingCharacters(in: .whitespaces)

        guard !cleanName.isEmpty else {
            errorMessage = "Please enter the pet's name."
            return
        }
        guard !cleanBreed.isEmpty else {
            errorMessage = "Please enter the breed."
            return
        }

        if var pet = petToEdit {
            // EDIT: change the existing pet (keeps its Firestore id)
            pet.name = cleanName
            pet.breed = cleanBreed
            pet.age = age
            pet.petType = petType
            pet.photoData = photoData
            petViewModel.updatePet(pet)
        } else {
            // ADD: create a new pet (Firestore creates the id)
            let newPet = Pet(name: cleanName,
                             breed: cleanBreed,
                             age: age,
                             petType: petType,
                             photoData: photoData)
            petViewModel.addPet(newPet)
        }
        dismiss()
    }
}

// Small reusable component that demonstrates @Binding.
// It changes the parent's petType value directly.
struct PetTypePicker: View {
    @Binding var selection: PetType

    var body: some View {
        Picker("Pet Type", selection: $selection) {
            ForEach(PetType.allCases, id: \.self) { type in
                Text(type.rawValue)
                    .tag(type)
            }
        }
    }
}
