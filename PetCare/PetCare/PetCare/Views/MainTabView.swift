//
//  MainTabView.swift
//  The main screen after login: 3 tabs (Home, Pets, Schedule).
//  Syllabus: @StateObject (this view OWNS the view models),
//            .environmentObject (shares them with all child views),
//            @State + Binding (selectedTab is passed to HomeView).
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var petViewModel = PetViewModel()
    @StateObject private var vaccinationViewModel = VaccinationViewModel()
    @StateObject private var groomingViewModel = GroomingViewModel()

    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeView(selectedTab: $selectedTab)   // pass a Binding with $
            }
            .tabItem { Label("Home", systemImage: "house.fill") }
            .tag(0)

            NavigationStack {
                PetListView()
            }
            .tabItem { Label("Pets", systemImage: "pawprint.fill") }
            .tag(1)

            NavigationStack {
                ScheduleView()
            }
            .tabItem { Label("Schedule", systemImage: "calendar") }
            .tag(2)
        }
        .environmentObject(petViewModel)
        .environmentObject(vaccinationViewModel)
        .environmentObject(groomingViewModel)
        .onAppear {
            // Start real-time Firestore listeners for the logged-in user.
            petViewModel.startListening()
            vaccinationViewModel.startListening()
            groomingViewModel.startListening()
        }
        .onDisappear {
            // Called after logout, so the next user does not see old data.
            petViewModel.stopListening()
            vaccinationViewModel.stopListening()
            groomingViewModel.stopListening()
        }
    }
}
