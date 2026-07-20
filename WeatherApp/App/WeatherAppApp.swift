import SwiftUI
import OSLog

@main
struct WeatherAppApp: App {
    @StateObject private var viewModel = WeatherViewModel()
    @State private var loginState = DemoLoginState()

    init() {
        AppLogger.app.info("WeatherApp launched")
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                if loginState.isAuthenticated {
                    MainWeatherView()
                        .environmentObject(viewModel)
                        .transition(.opacity)
                } else {
                    DemoLoginView(state: loginState) {
                        AppLogger.app.info("Demo login completed")
                    }
                    .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.35), value: loginState.isAuthenticated)
            .preferredColorScheme(.dark)
            .onAppear { AppLogger.app.info("WindowGroup root appeared") }
        }
    }
}

struct DemoLoginView: View {
    @State private var state: DemoLoginState
    let onAuthenticated: () -> Void

    init(state: DemoLoginState, onAuthenticated: @escaping () -> Void) {
        _state = State(initialValue: state)
        self.onAuthenticated = onAuthenticated
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var focusedField: Field?
    @State private var isPasswordVisible = false
    @State private var validationError: DemoLoginValidationError?
    @State private var hasAppeared = false

    private enum Field: Hashable { case email, password }

    var body: some View {
        ZStack {
            LoginAtmosphere()
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    hero.padding(.top, 28)
                    Spacer(minLength: 44)
                    credentialsCard
                    Text("Demo access only — any valid email and password will open the forecast.")
                        .font(.footnote).foregroundStyle(.white.opacity(0.68))
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 18)
                        .accessibilityIdentifier("login.demoNote")
                }
                .frame(maxWidth: 560, alignment: .leading).padding(.horizontal, 24).padding(.bottom, 28)
                .opacity(hasAppeared || reduceMotion ? 1 : 0).offset(y: hasAppeared || reduceMotion ? 0 : 16)
            }
            .scrollDismissesKeyboard(.interactively).scrollIndicators(.hidden)
        }
        .foregroundStyle(.white)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeOut(duration: 0.65)) { hasAppeared = true }
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("YOUR PERSONAL FORECAST", systemImage: "sparkles").font(.caption.weight(.semibold)).tracking(1.4).foregroundStyle(.white.opacity(0.78)).accessibilityIdentifier("login.eyebrow")
            Text("Weather,\nmade personal.").font(.largeTitle.weight(.bold)).fixedSize(horizontal: false, vertical: true).accessibilityIdentifier("login.title")
            Text("A clearer view of the sky ahead, wherever the day takes you.").font(.body).foregroundStyle(.white.opacity(0.82)).fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private var credentialsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Welcome back").font(.title2.weight(.bold))
            Text("Sign in to continue to your local forecast.").font(.subheadline).foregroundStyle(.white.opacity(0.72))
            VStack(spacing: 12) {
                inputField(title: "Email", systemImage: "envelope", field: .email) {
                    TextField("Email", text: $state.email).textContentType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(.emailAddress).submitLabel(.next).focused($focusedField, equals: .email).onSubmit { focusedField = .password }.accessibilityIdentifier("login.emailField")
                }
                inputField(title: "Password", systemImage: "lock", field: .password) {
                    Group { if isPasswordVisible { TextField("Password", text: $state.password) } else { SecureField("Password", text: $state.password) } }
                        .textContentType(.password).submitLabel(.go).focused($focusedField, equals: .password).onSubmit(submit).accessibilityIdentifier("login.passwordField")
                    Button { isPasswordVisible.toggle(); focusedField = .password } label: { Image(systemName: isPasswordVisible ? "eye.slash" : "eye").foregroundStyle(.white.opacity(0.75)).frame(minWidth: 44, minHeight: 44) }
                        .accessibilityIdentifier("login.passwordVisibility").accessibilityLabel(isPasswordVisible ? "Hide password" : "Show password")
                }
            }
            if let validationError {
                Label(validationError.message, systemImage: "exclamationmark.circle.fill").font(.footnote.weight(.medium)).foregroundStyle(.yellow).fixedSize(horizontal: false, vertical: true).accessibilityIdentifier("login.validationError").transition(.opacity)
            }
            Button(action: submit) {
                HStack(spacing: 10) { Text("Enter forecast").font(.headline); Image(systemName: "arrow.right").font(.headline.weight(.semibold)) }
                    .frame(maxWidth: .infinity, minHeight: 54)
            }
            .buttonStyle(LoginPrimaryButtonStyle()).accessibilityIdentifier("login.submit").accessibilityHint("Opens the weather forecast after validating your credentials")
        }
        .padding(22).background(.regularMaterial.opacity(0.72), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(.white.opacity(0.24), lineWidth: 1) }
        .shadow(color: .black.opacity(0.24), radius: 26, y: 14).accessibilityIdentifier("login.credentialsCard")
    }

    private func inputField<Content: View>(title: String, systemImage: String, field: Field, @ViewBuilder content: () -> Content) -> some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage).foregroundStyle(.white.opacity(0.72)).frame(width: 20)
            content().font(.body).foregroundStyle(.white).accessibilityLabel(title)
        }
        .padding(.horizontal, 14).frame(minHeight: 54)
        .background(.white.opacity(focusedField == field ? 0.16 : 0.10), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(focusedField == field ? .white.opacity(0.8) : .white.opacity(0.20), lineWidth: focusedField == field ? 1.5 : 1) }
    }

    private func submit() {
        validationError = state.submit()
        guard validationError == nil else { return }
        focusedField = nil
        onAuthenticated()
    }
}

private struct LoginPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(Color(red: 0.05, green: 0.12, blue: 0.28))
            .background(.white.opacity(configuration.isPressed ? 0.64 : 0.96), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

private struct LoginAtmosphere: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.03, green: 0.04, blue: 0.14), Color(red: 0.08, green: 0.07, blue: 0.28), Color(red: 0.10, green: 0.25, blue: 0.54)], startPoint: .topLeading, endPoint: .bottomTrailing)
            Circle().fill(.cyan.opacity(0.22)).frame(width: 320, height: 320).blur(radius: 64).offset(x: 128, y: -278)
            Circle().fill(.purple.opacity(0.28)).frame(width: 360, height: 360).blur(radius: 82).offset(x: -150, y: 300)
            Image(systemName: "cloud.moon.rain.fill").font(.system(size: 180, weight: .thin)).symbolRenderingMode(.hierarchical).foregroundStyle(.white.opacity(0.08)).offset(x: 92, y: -85).accessibilityHidden(true)
        }
        .ignoresSafeArea()
    }
}
