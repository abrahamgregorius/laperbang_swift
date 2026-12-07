import SwiftUI

// MARK: - Splash (C0.1)

struct SplashView: View {
    var body: some View {
        ZStack {
            Theme.primary.ignoresSafeArea()
            Text("LaperBang")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(.white)
        }
    }
}

// MARK: - Shared auth field

struct AuthField: View {
    let label: String
    @Binding var text: String
    var secure: Bool = false
    var showCheck: Bool = true
    @State private var revealsPassword = false

    var isValid: Bool {
        if secure {
            return !text.isEmpty
        }
        return text.range(of: CardDetails.emailRegex, options: .regularExpression) != nil
    }

    var body: some View {
        VStack(spacing: 2) {
            HStack {
                Text(label)
                    .font(.system(size: 14))
                    .foregroundStyle(Color(hex: 0x475569))
                Spacer()
                if showCheck && isValid {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Theme.success)
                }
                if secure {
                    Button {
                        revealsPassword.toggle()
                    } label: {
                        Image(systemName: revealsPassword ? "eye" : "eye.slash")
                            .font(.system(size: 15))
                            .foregroundStyle(Color(hex: 0x64748B))
                    }
                }
            }
            Group {
                if secure && !revealsPassword {
                    SecureField("", text: $text)
                } else {
                    TextField("", text: $text)
                }
            }
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(Color(hex: 0x0F172A))
            .textContentType(nil)

            Rectangle()
                .fill(Color(hex: 0xE2E8F0))
                .frame(height: 1)
        }
    }
}

struct AuthHeadline: View {
    let segments: [(text: String, highlight: Bool)]

    var body: some View {
        segments.reduce(Text("")) { partial, segment in
            partial + Text(segment.text)
                .foregroundStyle(segment.highlight ? Theme.primary : Color(hex: 0x1E293B))
        }
        .font(.system(size: 24, weight: .bold))
        .lineSpacing(6)
    }
}

// MARK: - Sign In (C0.2)

struct SignInView: View {
    @Environment(AppEnvironment.self) private var app
    @Binding var showSignUp: Bool

    @State private var email = ""
    @State private var password = ""

    private var canSubmit: Bool {
        !email.isEmpty && !password.isEmpty
    }

    var body: some View {
        ZStack {
            Theme.warmGradient.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    AuthHeadline(segments: [
                        ("Jajan gampang, perut kenyang. Mulai dari ", false),
                        ("LaperBang", true),
                        (".", false)
                    ])
                    .padding(.top, 24)

                    VStack(alignment: .leading, spacing: 18) {
                        Text("Sign In")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundStyle(Color(hex: 0x0F172A))
                        Text("Masukkan Kredensial Anda")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textMuted)

                        AuthField(label: "Email", text: $email)
                            .padding(.top, 8)
                        AuthField(label: "Password", text: $password, secure: true, showCheck: false)
                    }
                    .padding(.top, 8)

                    Button {
                        app.session.signIn(email: email)
                    } label: {
                        Text("Sign in")
                    }
                    .buttonStyle(FilledButtonStyle())
                    .disabled(!canSubmit)
                    .opacity(canSubmit ? 1 : 0.6)

                    HStack(spacing: 4) {
                        Text("Belum memiliki akun?")
                            .font(.system(size: 13))
                            .foregroundStyle(Color(hex: 0x334155))
                        Button {
                            showSignUp = true
                        } label: {
                            Text("Sign Up")
                                .font(.system(size: 13, weight: .bold))
                        }
                        .foregroundStyle(Theme.primary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }
}

// MARK: - Sign Up (C0.3)

struct SignUpView: View {
    @Environment(AppEnvironment.self) private var app
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var email = ""
    @State private var password = ""

    private var canSubmit: Bool {
        !name.isEmpty && !email.isEmpty && !password.isEmpty
    }

    var body: some View {
        ZStack {
            Theme.warmGradient.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(Color(hex: 0x0F172A))
                    }
                    .padding(.top, 16)

                    AuthHeadline(segments: [
                        ("Nyari jajanan nggak perlu nunggu lewat. Buka ", false),
                        ("LaperBang", true),
                        (", langsung sikat!", false)
                    ])

                    VStack(alignment: .leading, spacing: 18) {
                        Text("Sign Up")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundStyle(Color(hex: 0x0F172A))
                        Text("Masukkan Kredensial Anda")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textMuted)

                        AuthField(label: "Nama", text: $name)
                            .padding(.top, 8)
                        AuthField(label: "Email", text: $email)
                        AuthField(label: "Password", text: $password, secure: true, showCheck: false)
                    }

                    Text("Dengan melanjutkan, anda menyetujui ")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textMuted)
                     +
                    Text("Syarat dan Ketentuan")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.primary)
                     +
                    Text(" dan ")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textMuted)
                     +
                    Text("Kebijakan Privasi")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.primary)
                     +
                    Text(" kami.")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textMuted)

                    Button {
                        app.session.signIn(email: email, name: name)
                    } label: {
                        Text("Sign up")
                    }
                    .buttonStyle(FilledButtonStyle())
                    .disabled(!canSubmit)
                    .opacity(canSubmit ? 1 : 0.6)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}
