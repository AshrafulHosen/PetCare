//
//  Theme.swift
//  Simple app colors and one reusable button style.
//  Syllabus: type properties (static), protocol conformance (ButtonStyle).
//

import SwiftUI

extension Color {
    // Type property (static): we access it as Color.appGreen, no instance needed.
    static let appGreen = Color(red: 0.40, green: 0.73, blue: 0.42)
    static let lightGreen = Color(red: 0.88, green: 0.96, blue: 0.88)
}

// A struct that conforms to the ButtonStyle protocol.
// Used for the big green buttons on Login and Register screens.
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.appGreen.opacity(configuration.isPressed ? 0.7 : 1.0)) // ternary operator
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
