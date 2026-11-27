//
//  ScheduleView.swift
//  Upcoming Care Schedule: all vaccinations and grooming, sorted by due date.
//  Overdue items are shown in their own section in red.
//  Syllabus: computed properties, closures ($0), filter, List, Section.
//

import SwiftUI

struct ScheduleView: View {
    @EnvironmentObject var petViewModel: PetViewModel
    @EnvironmentObject var vaccinationViewModel: VaccinationViewModel
    @EnvironmentObject var groomingViewModel: GroomingViewModel

    var allItems: [ScheduleItem] {
        ScheduleItem.buildSchedule(pets: petViewModel.pets,
                                   vaccinations: vaccinationViewModel.vaccinations,
                                   groomings: groomingViewModel.groomings)
    }

    var overdueItems: [ScheduleItem] {
        allItems.filter { $0.isOverdue }
    }

    var upcomingItems: [ScheduleItem] {
        allItems.filter { !$0.isOverdue }
    }

    var body: some View {
        List {
            if allItems.isEmpty {
                Text("No care activities yet. Add vaccination or grooming records from a pet's page.")
                    .foregroundStyle(.secondary)
            }

            if !overdueItems.isEmpty {
                Section("Overdue (\(overdueItems.count))") {
                    ForEach(overdueItems) { item in
                        ScheduleRowView(item: item)
                    }
                }
            }

            if !upcomingItems.isEmpty {
                Section("Upcoming") {
                    ForEach(upcomingItems) { item in
                        ScheduleRowView(item: item)
                    }
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle("Care Schedule")
    }
}

// Reused on the Home screen too.
struct ScheduleRowView: View {
    let item: ScheduleItem

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: item.kind.iconName)
                .foregroundStyle(item.isOverdue ? Color.red : Color.appGreen)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.careTitle)
                    .font(.headline)
                Text("\(item.petName) • \(item.kind.rawValue)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(DateHelper.shortDate(item.dueDate))
                    .font(.subheadline)
                Text(item.statusText)
                    .font(.caption)
                    .foregroundStyle(item.isOverdue ? Color.red : Color.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
