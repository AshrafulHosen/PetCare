//
//  GroomingView.swift
//  List + Add/Edit form for one pet's grooming records.
//  Same structure as VaccinationView.
//

import SwiftUI

struct GroomingView: View {
    let pet: Pet
    @ObservedObject var viewModel: GroomingViewModel

    @State private var showAddForm = false
    @State private var recordToEdit: Grooming? = nil
    @State private var recordToDelete: Grooming? = nil

    var records: [Grooming] {
        viewModel.records(for: pet.id ?? "")
    }

    var body: some View {
        List {
            if !viewModel.errorMessage.isEmpty {
                Text(viewModel.errorMessage)
                    .foregroundStyle(.red)
            }

            if records.isEmpty {
                Text("No grooming records yet. Tap + to add one.")
                    .foregroundStyle(.secondary)
            }

            ForEach(records) { record in
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(record.groomingType)
                            .font(.headline)
                        Text("Done: \(DateHelper.shortDate(record.groomingDate))")
                            .font(.subheadline)
                        Text("Next: \(DateHelper.shortDate(record.nextGroomingDate))")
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
                        .accessibilityLabel("Edit \(record.groomingType)")

                        Button(role: .destructive) {
                            recordToDelete = record
                        } label: {
                            Image(systemName: "trash")
                                .foregroundStyle(.red)
                                .padding(6)
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel("Delete \(record.groomingType)")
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
        .navigationTitle("Grooming")
        .toolbar {
            Button {
                showAddForm = true
            } label: {
                Image(systemName: "plus")
            }
        }
        .sheet(isPresented: $showAddForm) {
            GroomingFormView(petID: pet.id ?? "", viewModel: viewModel, recordToEdit: nil)
        }
        .sheet(item: $recordToEdit) { record in
            GroomingFormView(petID: pet.id ?? "", viewModel: viewModel, recordToEdit: record)
        }
        .alert("Delete Grooming?",
               isPresented: Binding(get: { recordToDelete != nil },
                                    set: { if !$0 { recordToDelete = nil } }),
               presenting: recordToDelete) { record in
            Button("Delete", role: .destructive) {
                viewModel.deleteGrooming(record)
            }
            Button("Cancel", role: .cancel) { }
        } message: { record in
            Text("Are you sure you want to delete \(record.groomingType)?")
        }
    }
}

struct GroomingFormView: View {
    let petID: String
    @ObservedObject var viewModel: GroomingViewModel
    let recordToEdit: Grooming?

    @Environment(\.dismiss) private var dismiss

    @State private var groomingType = Grooming.groomingTypes[0]
    @State private var groomingDate = Date()
    @State private var nextGroomingDate = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date()
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Grooming") {
                    Picker("Grooming Type", selection: $groomingType) {
                        ForEach(Grooming.groomingTypes, id: \.self) { type in
                            Text(type).tag(type)
                        }
                    }
                    DatePicker("Grooming Date", selection: $groomingDate, displayedComponents: .date)
                    DatePicker("Next Grooming Date", selection: $nextGroomingDate, displayedComponents: .date)
                }

                if !errorMessage.isEmpty {
                    Section {
                        Text(errorMessage).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(recordToEdit == nil ? "Add Grooming" : "Edit Grooming")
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
                    groomingType = record.groomingType
                    groomingDate = record.groomingDate
                    nextGroomingDate = record.nextGroomingDate
                }
            }
        }
    }

    private func save() {
        guard nextGroomingDate >= groomingDate else {
            errorMessage = "Next grooming date must be after the grooming date."
            return
        }

        if var record = recordToEdit {
            record.groomingType = groomingType
            record.groomingDate = groomingDate
            record.nextGroomingDate = nextGroomingDate
            viewModel.updateGrooming(record)
        } else {
            let newRecord = Grooming(petID: petID,
                                     groomingType: groomingType,
                                     groomingDate: groomingDate,
                                     nextGroomingDate: nextGroomingDate)
            viewModel.addGrooming(newRecord)
        }
        dismiss()
    }
}
