//
//  RegisterView.swift
//  Email/password registration with Firebase Authentication.
//

import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.crop.circle.badge.plus")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundStyle(Color.appGreen)

            Text("Create Account")
                .font(.title)
                .bold()

            TextField("Email", text: $email)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            SecureField("Password (min 6 characters)", text: $password)
                .textFieldStyle(.roundedBorder)

            SecureField("Confirm Password", text: $confirmPassword)
                .textFieldStyle(.roundedBorder)

            if !authViewModel.errorMessage.isEmpty {
                Text(authViewModel.errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }

            Button(authViewModel.isLoading ? "Creating account..." : "Register") {
                authViewModel.register(email: email,
                                       password: password,
                                       confirmPassword: confirmPassword)
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(authViewModel.isLoading)

            Button("Already have an account? Login") {
                authViewModel.errorMessage = ""
                dismiss()
            }

            Spacer()
        }
        .padding()
        .background(Color.white)
        .navigationTitle("Register")
        .navigationBarTitleDisplayMode(.inline)
    }
}
