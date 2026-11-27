//
//  HomeView.swift
//  Dashboard: welcome message, total pets, quick buttons, upcoming care.
//  Syllabus: @Binding, @EnvironmentObject, computed property, List, HStack,
//            VStack, NavigationLink, .sheet.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var petViewModel: PetViewModel
    @EnvironmentObject var vaccinationViewModel: VaccinationViewModel
    @EnvironmentObject var groomingViewModel: GroomingViewModel

    // @Binding: HomeView does not own selectedTab, MainTabView does.
    // Changing it here switches the tab in MainTabView.
    @Binding var selectedTab: Int

    @State private var showAddPet = false

    // Computed property: the next 3 care activities.
    var upcomingItems: [ScheduleItem] {
        let all = ScheduleItem.buildSchedule(pets: petViewModel.pets,
                                             vaccinations: vaccinationViewModel.vaccinations,
                                             groomings: groomingViewModel.groomings)
        return Array(all.prefix(3))
    }

    var body: some View {
        List {
            // Welcome + total pets
            Section {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Welcome!")
                        .font(.title2)
                        .bold()
                    Text(authViewModel.userEmail)
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Image(systemName: "pawprint.circle.fill")
                        .font(.largeTitle)
                        .foregroundStyle(Color.appGreen)
                    Text("Total Pets")
                    Spacer()
                    Text("\(petViewModel.pets.count)")
                        .font(.title)
                        .bold()
                }
            }

            // Quick navigation buttons
            Section("Quick Actions") {
                Button {
                    selectedTab = 1
                } label: {
                    Label("My Pets", systemImage: "list.bullet")
                }

                Button {
                    showAddPet = true
                } label: {
                    Label("Add a Pet", systemImage: "plus.circle")
                }

                Button {
                    selectedTab = 2
                } label: {
                    Label("Care Schedule", systemImage: "calendar")
                }
            }

            // Upcoming care activities
            Section("Upcoming Care") {
                if upcomingItems.isEmpty {
                    Text("No upcoming care activities.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(upcomingItems) { item in
                        ScheduleRowView(item: item)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("PetCare")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Logout") {
                    authViewModel.logout()
                }
            }
        }
        .sheet(isPresented: $showAddPet) {
            PetFormView(petToEdit: nil)
                .environmentObject(petViewModel)
        }
    }
}
