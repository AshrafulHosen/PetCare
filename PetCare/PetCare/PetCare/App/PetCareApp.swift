//
//  PetCareApp.swift
//  PetCare – Pet Health & Care Manager
//
//  This is the entry point of the app (@main).
//  Syllabus: FirebaseApp.configure(), App Check for debug builds,
//            @StateObject, @EnvironmentObject.
//

import SwiftUI
import FirebaseCore
import FirebaseAppCheck

@main
struct PetCareApp: App {

    // @StateObject: the App OWNS this view model and keeps it alive
    // for the whole life of the app.
    @StateObject private var authViewModel = AuthViewModel()

    init() {
        // App Check: in DEBUG builds we use the debug provider.
        // When the app runs, a "debug token" is printed in the Xcode console.
        // Copy it to Firebase Console > App Check > Apps > Manage debug tokens.
        // (Only needed if you turn on App Check enforcement.)
        #if DEBUG
        let providerFactory = AppCheckDebugProviderFactory()
        AppCheck.setAppCheckProviderFactory(providerFactory)
        #endif

        // Connect the app to Firebase using GoogleService-Info.plist.
        // This MUST run before we use Auth or Firestore.
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                // Share the auth view model with every child view.
                .environmentObject(authViewModel)
                .tint(Color.appGreen)
                .preferredColorScheme(.light)   // keeps the white background
        }
    }
}
