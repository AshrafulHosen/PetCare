//
//  VaccinationView.swift
//  List + Add/Edit form for one pet's vaccination records.
//  Syllabus: @ObservedObject (view model is passed in, not owned here),
//            List swipe actions, .sheet, Form, DatePicker.
//

import SwiftUI

struct VaccinationView: View {
    let pet: Pet

    // @ObservedObject: this view watches a view model that someone else owns.
    @ObservedObject var viewModel: VaccinationViewModel

    @State private var showAddForm = false
    @State private var recordToEdit: Vaccination? = nil
    @State private var recordToDelete: Vaccination? = nil

    var records: [Vaccination] {
        viewModel.records(for: pet.id ?? "")
    }

    var body: some View {
        List {
            if !viewModel.errorMessage.isEmpty {
                Text(viewModel.errorMessage)
                    .foregroundStyle(.red)
            }

            if records.isEmpty {
                Text("No vaccination records yet. Tap + to add one.")
                    .foregroundStyle(.secondary)
            }

            ForEach(records) { record in
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(record.vaccineName)
                            .font(.headline)
                        Text("Given: \(DateHelper.shortDate(record.vaccinationDate))")
                            .font(.subheadline)
                        Text("Next due: \(DateHelper.shortDate(record.nextDueDate))")
                            .font(.subheadline)
                            .foregroundStyle(record.isOverdue ? Color.red : Color.secondary)
                    }

                    Spacer()

                    HStack(spacing: 8) {
                        Button {
                            recordToEdit = record
                        } label: {
                            Image(systemName: "pencil")
                                .foregroundStyle(.orange)
                                .padding(6)
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel("Edit \(record.vaccineName)")

                        Button(role: .destructive) {
                            recordToDelete = record
                        } label: {
                            Image(systemName: "trash")
                                .foregroundStyle(.red)
                                .padding(6)
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel("Delete \(record.vaccineName)")
                    }
                }
                .swipeActions {
                    Button(role: .destructive) {
                        recordToDelete = record
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }

                    Button {
                        recordToEdit = record
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                    .tint(.orange)
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle("Vaccinations")
        .toolbar {
            Button {
                showAddForm = true
            } label: {
                Image(systemName: "plus")
            }
        }
        .sheet(isPresented: $showAddForm) {
            VaccinationFormView(petID: pet.id ?? "", viewModel: viewModel, recordToEdit: nil)
        }
        .sheet(item: $recordToEdit) { record in
            VaccinationFormView(petID: pet.id ?? "", viewModel: viewModel, recordToEdit: record)
        }
        .alert("Delete Vaccination?",
               isPresented: Binding(get: { recordToDelete != nil },
                                    set: { if !$0 { recordToDelete = nil } }),
               presenting: recordToDelete) { record in
            Button("Delete", role: .destructive) {
                viewModel.deleteVaccination(record)
            }
            Button("Cancel", role: .cancel) { }
        } message: { record in
            Text("Are you sure you want to delete \(record.vaccineName)?")
        }
    }
}

struct VaccinationFormView: View {
    let petID: String
    @ObservedObject var viewModel: VaccinationViewModel
    let recordToEdit: Vaccination?

    @Environment(\.dismiss) private var dismiss

    @State private var vaccineName = ""
    @State private var vaccinationDate = Date()
    @State private var nextDueDate = Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date()
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Vaccine") {
                    TextField("Vaccine Name (e.g. Rabies)", text: $vaccineName)
                    DatePicker("Vaccination Date", selection: $vaccinationDate, displayedComponents: .date)
                    DatePicker("Next Due Date", selection: $nextDueDate, displayedComponents: .date)
                }

                if !errorMessage.isEmpty {
                    Section {
                        Text(errorMessage).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(recordToEdit == nil ? "Add Vaccination" : "Edit Vaccination")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
            .onAppear {
                if let record = recordToEdit {
                    vaccineName = record.vaccineName
                    vaccinationDate = record.vaccinationDate
                    nextDueDate = record.nextDueDate
                }
            }
        }
    }

    private func save() {
        let cleanName = vaccineName.trimmingCharacters(in: .whitespaces)
        guard !cleanName.isEmpty else {
            errorMessage = "Please enter the vaccine name."
            return
        }
        let calendar = Calendar.current
        guard calendar.startOfDay(for: nextDueDate) >= calendar.startOfDay(for: vaccinationDate) else {
            errorMessage = "Next due date must be on or after the vaccination date."
            return
        }

        if var record = recordToEdit {
            record.vaccineName = cleanName
            record.vaccinationDate = vaccinationDate
            record.nextDueDate = nextDueDate
            viewModel.updateVaccination(record)
        } else {
            let newRecord = Vaccination(petID: petID,
                                        vaccineName: cleanName,
                                        vaccinationDate: vaccinationDate,
                                        nextDueDate: nextDueDate)
            viewModel.addVaccination(newRecord)
        }
        dismiss()
    }
}
