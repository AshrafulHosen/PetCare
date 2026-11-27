//
//  LoginView.swift
//  Syllabus: @State, @EnvironmentObject, VStack, Text, Image, Button,
//            programmatic navigation with navigationDestination(isPresented:).
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel

    // @State: private values owned by this view.
    @State private var email = ""
    @State private var password = ""
    @State private var showRegister = false

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "pawprint.circle.fill")
                .resizable()
                .frame(width: 90, height: 90)
                .foregroundStyle(Color.appGreen)

            Text("PetCare")
                .font(.largeTitle)
                .bold()

            Text("Pet Health & Care Manager")
                .foregroundStyle(.secondary)

            TextField("Email", text: $email)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            SecureField("Password", text: $password)
                .textFieldStyle(.roundedBorder)

            if !authViewModel.errorMessage.isEmpty {
                Text(authViewModel.errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }

            Button(authViewModel.isLoading ? "Logging in..." : "Login") {
                authViewModel.login(email: email, password: password)
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(authViewModel.isLoading)

            // Programmatic navigation: changing showRegister to true opens RegisterView.
            Button("Don't have an account? Register") {
                authViewModel.errorMessage = ""
                showRegister = true
            }

            Spacer()
        }
        .padding()
        .background(Color.white)
        .navigationDestination(isPresented: $showRegister) {
            RegisterView()
        }
    }
}
