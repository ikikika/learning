import SwiftUI

struct AuthView: View {
    @Bindable var auth: AuthService
    let onAuthenticated: () -> Void
    @State private var isRegistering = false
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var role: TaskFlowRole = .member

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Account", selection: $isRegistering) {
                        Text("Sign In").tag(false)
                        Text("Create Account").tag(true)
                    }
                    .pickerStyle(.segmented)
                }

                Section(isRegistering ? "Your details" : "Welcome back") {
                    if isRegistering {
                        TextField("Name", text: $name)
                            .textContentType(.name)
                            .accessibilityIdentifier("auth.name")
                        Picker("Role", selection: $role) {
                            ForEach(TaskFlowRole.allCases) { option in
                                Text(option.title).tag(option)
                            }
                        }
                    }
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .accessibilityIdentifier("auth.email")
                    SecureField("Password (at least 8 characters)", text: $password)
                        .textContentType(isRegistering ? .newPassword : .password)
                        .accessibilityIdentifier("auth.password")
                }

                if let errorMessage = auth.errorMessage {
                    Section {
                        Label(errorMessage, systemImage: "exclamationmark.circle")
                            .foregroundStyle(.red)
                            .accessibilityIdentifier("auth.error")
                    }
                }

                Section {
                    Button(isRegistering ? "Create Account" : "Sign In", action: submit)
                        .frame(maxWidth: .infinity)
                        .accessibilityIdentifier("auth.submit")
                }
            }
            .navigationTitle("TaskFlow")
            .safeAreaInset(edge: .bottom) {
                Text("Local demo account · Your password stays in Keychain")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 8)
            }
        }
    }

    private func submit() {
        do {
            if isRegistering {
                try auth.register(name: name, email: email, password: password, role: role)
            } else {
                try auth.signIn(email: email, password: password)
            }
            onAuthenticated()
        } catch {
            auth.errorMessage = error.localizedDescription
        }
    }
}
