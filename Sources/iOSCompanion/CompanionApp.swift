import SwiftUI

// Kleine iPhone-App, die nur für die Sideload-Variante (Sideloadly/AltStore) gebraucht wird:
// Sie nimmt die Watch-App mit aufs iPhone, und iOS spielt sie von dort auf die Uhr.
@main
struct TennisScoreCompanionApp: App {
    var body: some Scene {
        WindowGroup {
            CompanionView()
        }
    }
}

struct CompanionView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "applewatch")
                .font(.system(size: 64))
                .foregroundStyle(.green)
            Text("Tennis-Zähler")
                .font(.largeTitle.bold())
            Text("Die App läuft auf deiner Apple Watch.")
                .font(.headline)
            VStack(alignment: .leading, spacing: 8) {
                Text("Nicht auf der Uhr?")
                    .font(.subheadline.bold())
                Text("Öffne auf dem iPhone die App „Watch“ → Meine Uhr → nach unten scrollen → bei „Tennis“ auf „Installieren“ tippen.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
        }
        .multilineTextAlignment(.center)
        .padding(24)
    }
}
