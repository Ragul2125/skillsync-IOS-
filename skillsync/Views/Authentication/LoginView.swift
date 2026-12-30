import SwiftUI

struct LoginView: View {
    @EnvironmentObject var appState: AppState

    @State private var isLogin: Bool = true
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var errorMessage: String = ""
    @State private var isLoading: Bool = false
    @State private var animateGradient: Bool = false
    @FocusState private var focusedField: Field?

    private enum Field {
        case name, email, password, confirmPassword
    }

    var body: some View {
        ZStack {
            // Animated gradient background matching Login.css
            LinearGradient(
                colors: [
                    SkillSyncTheme.bg100,
                    SkillSyncTheme.primary100,
                    SkillSyncTheme.bg200,
                    SkillSyncTheme.primary200,
                ],
                startPoint: animateGradient ? .topLeading : .bottomLeading,
                endPoint: animateGradient ? .bottomTrailing : .topTrailing
            )
            .ignoresSafeArea()
            .onAppear {
                withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
                    animateGradient.toggle()
                }
            }

            // Soft radial blobs matching .gradient-blob-1/2/3
            GeometryReader { geo in
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [SkillSyncTheme.accent100, SkillSyncTheme.primary100.opacity(0.4), .clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 150
                        )
                    )
                    .frame(width: 280, height: 280)
                    .blur(radius: 36)
                    .opacity(animateGradient ? 0.65 : 0.45)
                    .position(x: 40, y: 60)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [SkillSyncTheme.accent200.opacity(0.7), SkillSyncTheme.primary200.opacity(0.3), .clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 130
                        )
                    )
                    .frame(width: 240, height: 240)
                    .blur(radius: 40)
                    .opacity(animateGradient ? 0.35 : 0.6)
                    .position(x: geo.size.width - 20, y: geo.size.height * 0.55)

                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [SkillSyncTheme.primary100, SkillSyncTheme.accent100.opacity(0.3), .clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 140
                        )
                    )
                    .frame(width: 250, height: 180)
                    .blur(radius: 34)
                    .opacity(0.55)
                    .position(x: geo.size.width * 0.4, y: geo.size.height - 40)
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)

            GeometryReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        VStack(spacing: 22) {
                        // Header
                        VStack(spacing: 8) {
                            Image("skillsync_logo")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 56, height: 56)
                                .padding(.bottom, 4)

                            Text(isLogin ? "Welcome Back" : "Create Account")
                                .font(SkillSyncTheme.font(30, weight: .bold))
                                .foregroundStyle(SkillSyncTheme.headingGradient)
                                .id(isLogin ? "login-title" : "signup-title")

                            Text(isLogin ? "Sign in to your SkillSync account" : "Join SkillSync – Find your ideal teammates")
                                .font(SkillSyncTheme.font(15))
                                .foregroundStyle(SkillSyncTheme.text200.opacity(0.8))
                                .multilineTextAlignment(.center)
                        }

                        // Error banner
                        if !errorMessage.isEmpty {
                            Text(errorMessage)
                                .font(SkillSyncTheme.font(14))
                                .foregroundStyle(SkillSyncTheme.loginErrorRed)
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity)
                                .padding(10)
                                .background(SkillSyncTheme.loginErrorRed.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                                        .stroke(SkillSyncTheme.loginErrorRed, lineWidth: 1)
                                )
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        }

                        // Form Fields
                        VStack(spacing: 14) {
                            if !isLogin {
                                inputField(
                                    label: "Full Name",
                                    placeholder: "Enter your full name",
                                    text: $name,
                                    isSecure: false,
                                    field: .name,
                                    keyboard: .default,
                                    autocap: .words
                                )
                                .transition(.opacity.combined(with: .move(edge: .top)))
                            }

                            inputField(
                                label: "Email Address",
                                placeholder: "Enter your email",
                                text: $email,
                                isSecure: false,
                                field: .email,
                                keyboard: .emailAddress,
                                autocap: .never
                            )

                            inputField(
                                label: "Password",
                                placeholder: "Enter your password",
                                text: $password,
                                isSecure: true,
                                field: .password,
                                keyboard: .default,
                                autocap: .never
                            )

                            if !isLogin {
                                inputField(
                                    label: "Confirm Password",
                                    placeholder: "Confirm your password",
                                    text: $confirmPassword,
                                    isSecure: true,
                                    field: .confirmPassword,
                                    keyboard: .default,
                                    autocap: .never
                                )
                                .transition(.opacity.combined(with: .move(edge: .top)))
                            }

                            Button {
                                Task { await handleSubmit() }
                            } label: {
                                HStack(spacing: 8) {
                                    if isLoading {
                                        ProgressView()
                                            .tint(.white)
                                            .scaleEffect(0.85)
                                    }
                                    Text(submitButtonTitle)
                                        .font(SkillSyncTheme.font(17, weight: .semibold))
                                }
                                .foregroundStyle(SkillSyncTheme.text100)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .background(SkillSyncTheme.primary100)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .shadow(color: SkillSyncTheme.primary300.opacity(0.22), radius: 12, x: 0, y: 6)
                                .opacity(isLoading ? 0.7 : 1.0)
                            }
                            .buttonStyle(.plain)
                            .disabled(isLoading)
                            .padding(.top, 6)
                        }

                        // Preview Notice
                        Text("Local preview mode — backend API connects in Phase 2")
                            .font(SkillSyncTheme.font(12))
                            .foregroundStyle(SkillSyncTheme.primary300.opacity(0.75))
                            .multilineTextAlignment(.center)

                        // Footer Toggle
                        VStack(spacing: 14) {
                            Rectangle()
                                .fill(SkillSyncTheme.bg300)
                                .frame(height: 1)

                            HStack(spacing: 4) {
                                Text(isLogin ? "Don't have an account?" : "Already have an account?")
                                    .font(SkillSyncTheme.font(14))
                                    .foregroundStyle(SkillSyncTheme.text200)
                                Button {
                                    withAnimation(.easeInOut(duration: 0.3)) {
                                        toggleMode()
                                    }
                                } label: {
                                    Text(isLogin ? "Sign Up" : "Sign In")
                                        .font(SkillSyncTheme.font(14, weight: .semibold))
                                        .foregroundStyle(SkillSyncTheme.accent200)
                                        .underline()
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.top, 4)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 30)
                    .frame(maxWidth: 440)
                    .background(SkillSyncTheme.bg200.opacity(0.95))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(Color(hex: "#D4EAF7").opacity(0.3), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.25), radius: 24, x: 0, y: 12)
                    .padding(.horizontal, 18)
                    }
                    .padding(.vertical, 24)
                    .frame(maxWidth: .infinity, minHeight: proxy.size.height, alignment: .center)
                }
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .hideKeyboardOnTap()
    }

    private var submitButtonTitle: String {
        if isLoading {
            return isLogin ? "Signing in..." : "Creating Account..."
        }
        return isLogin ? "Sign In" : "Create Account"
    }

    @ViewBuilder
    private func inputField(
        label: String,
        placeholder: String,
        text: Binding<String>,
        isSecure: Bool,
        field: Field,
        keyboard: UIKeyboardType,
        autocap: TextInputAutocapitalization
    ) -> some View {
        let isFocused = focusedField == field
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(SkillSyncTheme.font(14, weight: .semibold))
                .foregroundStyle(SkillSyncTheme.text200)

            Group {
                if isSecure {
                    SecureField(
                        "",
                        text: text,
                        prompt: Text(placeholder).foregroundStyle(SkillSyncTheme.text200.opacity(0.55))
                    )
                } else {
                    TextField(
                        "",
                        text: text,
                        prompt: Text(placeholder).foregroundStyle(SkillSyncTheme.text200.opacity(0.55))
                    )
                    .keyboardType(keyboard)
                    .textInputAutocapitalization(autocap)
                    .autocorrectionDisabled()
                }
            }
            .font(SkillSyncTheme.font(15))
            .foregroundStyle(SkillSyncTheme.text100)
            .focused($focusedField, equals: field)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(SkillSyncTheme.bg300)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isFocused ? SkillSyncTheme.accent100 : SkillSyncTheme.bg300, lineWidth: 2)
            )
            .scaleEffect(isFocused ? 1.01 : 1.0)
            .animation(.easeOut(duration: 0.18), value: isFocused)
            .onChange(of: text.wrappedValue) { _, _ in
                if !errorMessage.isEmpty { errorMessage = "" }
            }
        }
    }

    private func toggleMode() {
        isLogin.toggle()
        errorMessage = ""
        name = ""
        email = ""
        password = ""
        confirmPassword = ""
        focusedField = nil
    }

    private func handleSubmit() async {
        focusedField = nil
        errorMessage = ""

        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedEmail.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill in email and password."
            return
        }

        if !isLogin {
            guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                errorMessage = "Please enter your full name."
                return
            }
            guard password == confirmPassword else {
                errorMessage = "Passwords do not match"
                return
            }
        }

        isLoading = true
        defer { isLoading = false }

        do {
            if isLogin {
                try await appState.login(email: trimmedEmail, password: password)
            } else {
                try await appState.register(name: name.trimmingCharacters(in: .whitespacesAndNewlines), email: trimmedEmail, password: password)
                withAnimation {
                    isLogin = true
                    password = ""
                    confirmPassword = ""
                }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
