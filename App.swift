
import SwiftUI

@main
struct GSSConnectApp: App {
    @StateObject var session = SessionModel()

    var body: some Scene {
        WindowGroup {
            Group {
                if session.isLoggedIn {
                    MainTabView().environmentObject(session)
                } else {
                    AuthView().environmentObject(session)
                }
            }
            .task {
                await session.load()
            }
        }
    }
}
