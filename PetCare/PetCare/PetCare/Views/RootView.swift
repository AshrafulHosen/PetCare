//
//  RootView.swift
//  Decides which screen to show based on authentication state.
//  Syllabus: @EnvironmentObject, reactive UI switching with isSignedIn,
//            NavigationStack, if/else.
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject var authViewModel: AuthViewModel

    var body: some View {
        Group {
            if authViewModel.isSignedIn {
                MainTabView()
            } else {
                NavigationStack {
                    LoginView()
                }
            }
        }
        .onAppear {
            authViewModel.startAuthListener()
        }
    }
}
