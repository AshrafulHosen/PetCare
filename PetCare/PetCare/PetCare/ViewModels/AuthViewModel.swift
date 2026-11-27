//
//  AuthViewModel.swift
//  Handles register, login and logout with Firebase Authentication.
//  Syllabus: class, ObservableObject, @Published, isSignedIn,
//            guard statements, closures, if let.
//

import Foundation
import Combine
import FirebaseAuth

class AuthViewModel: ObservableObject {

    // @Published: when these change, every view using this object redraws.
    @Published var isSignedIn = false
    @Published var userEmail = ""
    @Published var errorMessage = ""
    @Published var isLoading = false

    private var authHandle: AuthStateDidChangeListenerHandle?

    // Listen for login / logout. Firebase calls this closure every time
    // the auth state changes (also once at app start if already logged in).
    func startAuthListener() {
        guard authHandle == nil else { return }   // only start once

        authHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            // [weak self] avoids a memory leak (closure does not keep self alive).
            self?.isSignedIn = (user != nil)
            self?.userEmail = user?.email ?? ""
        }
    }

    // MARK: - Register
    func register(email: String, password: String, confirmPassword: String) {
        errorMessage = ""
        let cleanEmail = email.trimmingCharacters(in: .whitespaces)

        guard !cleanEmail.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter email and password."
            return
        }
        guard password.count >= 6 else {
            errorMessage = "Password must be at least 6 characters."
            return
        }
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match."
            return
        }

        isLoading = true
        Auth.auth().createUser(withEmail: cleanEmail, password: password) { [weak self] _, error in
            self?.isLoading = false
            if let error = error {
                self?.errorMessage = error.localizedDescription
            }
            // On success the auth listener sets isSignedIn = true,
            // and RootView automatically shows the main screen.
        }
    }

    // MARK: - Login
    func login(email: String, password: String) {
        errorMessage = ""
        let cleanEmail = email.trimmingCharacters(in: .whitespaces)

        guard !cleanEmail.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter email and password."
            return
        }

        isLoading = true
        Auth.auth().signIn(withEmail: cleanEmail, password: password) { [weak self] _, error in
            self?.isLoading = false
            if let error = error {
                self?.errorMessage = error.localizedDescription
            }
        }
    }

    // MARK: - Logout
    func logout() {
        do {
            try Auth.auth().signOut()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
