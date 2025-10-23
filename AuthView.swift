
import SwiftUI

struct AuthView: View {
    @EnvironmentObject var session: SessionModel
    @State private var email = ""
    @State private var password = ""
    @State private var creating = false
    @State private var errorText: String?

    var body: some View {
        VStack(spacing: 20) {
            Text("GSS Connect").font(.largeTitle).bold()
            Text("Willkommen! Melde dich an oder erstelle ein Konto.")
                .foregroundStyle(.secondary)

            VStack(spacing: 12) {
                TextField("E-Mail", text: $email).textContentType(.emailAddress).keyboardType(.emailAddress)
                    .textFieldStyle(.roundedBorder)
                SecureField("Passwort", text: $password)
                    .textFieldStyle(.roundedBorder)
            }.padding(.horizontal)

            if let e = errorText {
                Text(e).foregroundStyle(.red).font(.footnote)
            }

            PrimaryButton(title: creating ? "Konto erstellen" : "Anmelden") {
                Task {
                    await handleAuth()
                }
            }

            Button(creating ? "Schon ein Konto? Anmelden" : "Neu hier? Konto erstellen") {
                creating.toggle()
            }
            .padding(.top, 4)

            Spacer()
        }
        .padding()
        .smallFooter()
    }

    func handleAuth() async {
        guard !email.isEmpty, !password.isEmpty else {
            errorText = "Bitte E-Mail und Passwort eingeben."
            return
        }
        do {
            if creating {
                try await session.signUp(email: email, password: password)
            } else {
                try await session.signIn(email: email, password: password)
            }
        } catch {
            errorText = "\(error)"
        }
    }
}
