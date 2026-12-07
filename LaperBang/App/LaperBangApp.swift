import SwiftUI

@main
struct LaperBangApp: App {
    @State private var environment = AppEnvironment()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(environment)
        }
    }
}

/// Splash → (session ? tabs : auth) gating.
struct RootView: View {
    @Environment(AppEnvironment.self) private var app
    @State private var showSplash = true

    var body: some View {
        ZStack {
            if app.session.isSignedIn {
                MainTabView()
            } else {
                AuthFlow()
            }

            if showSplash {
                SplashView()
                    .task {
                        try? await Task.sleep(nanoseconds: 1_500_000_000)
                        withAnimation(.easeOut(duration: 0.25)) {
                            showSplash = false
                        }
                    }
            }
        }
    }
}

/// Sign In ⇄ Sign Up flow.
struct AuthFlow: View {
    @Environment(AppEnvironment.self) private var app
    @State private var showSignUp = false

    var body: some View {
        NavigationStack {
            SignInView(showSignUp: $showSignUp)
                .navigationDestination(isPresented: $showSignUp) {
                    SignUpView()
                }
        }
        .onAppear {
            showSignUp = false
        }
        .onChange(of: app.session.isSignedIn) { _, signedIn in
            if signedIn {
                showSignUp = false
            }
        }
    }
}
