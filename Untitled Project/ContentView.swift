import SwiftUI
import SwiftData

private func localizedAppText(_ english: String, _ chinese: String, language: String) -> String {
    language == "en" ? english : chinese
}

private func formattedStudyDuration(_ minutes: Int, language: String) -> String {
    let hours = minutes / 60
    let remainingMinutes = minutes % 60
    if language == "en" {
        if hours == 0 { return "\(remainingMinutes) min" }
        if remainingMinutes == 0 { return "\(hours) hr" }
        return "\(hours) hr \(remainingMinutes) min"
    }
    if hours == 0 { return "\(remainingMinutes) 分鐘" }
    if remainingMinutes == 0 { return "\(hours) 小時" }
    return "\(hours) 小時 \(remainingMinutes) 分鐘"
}

private let localAccountsKey = "localAccounts"

private func loadLocalAccounts() -> [String: String] {
    guard let data = UserDefaults.standard.data(forKey: localAccountsKey),
          let accounts = try? JSONDecoder().decode([String: String].self, from: data) else {
        return [:]
    }
    return accounts
}

private func saveLocalAccounts(_ accounts: [String: String]) {
    guard let data = try? JSONEncoder().encode(accounts) else { return }
    UserDefaults.standard.set(data, forKey: localAccountsKey)
}

private extension Color {
    static let forestGreen = Color(red: 0.12, green: 0.57, blue: 0.34)
    static let forestBackground = Color(red: 0.96, green: 0.98, blue: 0.96)
}
import TipKit
import Charts
import Algorithms
#if canImport(FoundationModels)
import FoundationModels
#endif

@Model
final class StudySession {
    var id: UUID
    var topic: String
    var minutes: Int
    var createdAt: Date
    var reflection: String
    var ownerEmail: String?

    init(topic: String, minutes: Int, reflection: String = "", ownerEmail: String = "") {
        self.id = UUID()
        self.topic = topic
        self.minutes = minutes
        self.createdAt = .now
        self.reflection = reflection
        self.ownerEmail = ownerEmail
    }
}

struct FocusTip: Tip {
    var title: Text {
        Text(localizedAppText("Your learning forest", "你的學習森林", language: UserDefaults.standard.string(forKey: "appLanguage") ?? "zh-Hant"))
    }

    var message: Text? {
        Text(localizedAppText("Record focused sessions and watch your forest grow.", "記錄專注時段，看著你的森林成長。", language: UserDefaults.standard.string(forKey: "appLanguage") ?? "zh-Hant"))
    }

    var image: Image? {
        Image(systemName: "leaf.fill")
    }
}

struct AIAssistantTip: Tip {
    var title: Text {
        Text(localizedAppText("Meet your AI assistant", "認識你的 AI 小幫手", language: UserDefaults.standard.string(forKey: "appLanguage") ?? "zh-Hant"))
    }

    var message: Text? {
        Text(localizedAppText("Ask AI for a study plan, a summary, or a small next step.", "你可以請 AI 制定計畫、摘要內容或提供下一個小步驟。", language: UserDefaults.standard.string(forKey: "appLanguage") ?? "zh-Hant"))
    }

    var image: Image? {
        Image(systemName: "sparkles")
    }
}

struct StudyDay: Identifiable {
    let id = UUID()
    let label: String
    let minutes: Int
}

struct ContentView: View {
    @AppStorage("isSignedIn") private var isSignedIn = false
    @AppStorage("currentAccountEmail") private var currentAccountEmail = ""
    @AppStorage("appLanguage") private var appLanguage = "zh-Hant"

    var body: some View {
        Group {
            if isSignedIn {
                HomeView(accountEmail: currentAccountEmail) {
                    isSignedIn = false
                    currentAccountEmail = ""
                }
            } else {
                LoginView {
                    currentAccountEmail = $0
                    isSignedIn = true
                }
            }
        }
        .task {
            try? Tips.configure([
                .displayFrequency(.immediate)
            ])
        }
        .environment(\.locale, Locale(identifier: appLanguage))
        .fontDesign(.rounded)
        .onOpenURL { url in
            guard url.scheme == "timetostudy", url.host == "focus-timer" else { return }
            UserDefaults.standard.set(25, forKey: "focusTimerRequestedDuration")
            UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "focusTimerLaunchRequest")
        }
    }
}

struct LoginView: View {
    let onSignIn: (String) -> Void
    @AppStorage("registeredEmail") private var registeredEmail = ""
    @AppStorage("registeredPassword") private var registeredPassword = ""
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var isCreatingAccount = false
    @State private var errorMessage = ""
    @AppStorage("appLanguage") private var appLanguage = "zh-Hant"

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.03, green: 0.12, blue: 0.14),
                    Color(red: 0.07, green: 0.28, blue: 0.22),
                    Color(red: 0.15, green: 0.48, blue: 0.32)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color.mint.opacity(0.24))
                .frame(width: 260)
                .blur(radius: 12)
                .offset(x: 150, y: -300)

            Circle()
                .fill(Color.teal.opacity(0.20))
                .frame(width: 220)
                .blur(radius: 18)
                .offset(x: -170, y: 310)

            ScrollView {
                VStack(spacing: 22) {
                    VStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(.white.opacity(0.12))
                                .frame(width: 92, height: 92)
                                .overlay {
                                    Circle()
                                        .stroke(.white.opacity(0.30), lineWidth: 1)
                                }

                            Image(systemName: "tree.fill")
                                .font(.system(size: 42, weight: .medium))
                                .foregroundStyle(.white, Color.mint.opacity(0.75))
                                .symbolRenderingMode(.hierarchical)
                        }
                        .shadow(color: .black.opacity(0.18), radius: 18, y: 10)

                        VStack(spacing: 6) {
                            Text(localizedAppText("Time to Study", "該讀一下書了", language: appLanguage))
                                .font(.system(size: 34, weight: .bold, design: .rounded))
                                .tracking(0.5)
                                .foregroundStyle(.white)

                            Text(localizedAppText("Grow one focused moment at a time.", "一次專注一個片刻，慢慢成長。", language: appLanguage))
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.white.opacity(0.72))
                        }
                    }
                    .padding(.top, 34)

                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            VStack(alignment: .leading, spacing: 5) {
                                Text(isCreatingAccount
                                    ? localizedAppText("Create your space", "建立你的學習空間", language: appLanguage)
                                    : localizedAppText("Welcome back", "歡迎回來", language: appLanguage))
                                    .font(.title2.weight(.bold))

                                Text(isCreatingAccount
                                    ? localizedAppText("A small step starts a brighter routine.", "從一小步開始，讓學習變得更有節奏。", language: appLanguage)
                                    : localizedAppText("Your next focused moment is waiting.", "下一個專注片刻正在等你。", language: appLanguage))
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Image(systemName: isCreatingAccount ? "sparkles" : "leaf.fill")
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(Color.forestGreen)
                                .frame(width: 42, height: 42)
                                .background(Color.forestGreen.opacity(0.10), in: Circle())
                        }

                        HStack(spacing: 4) {
                            Text(localizedAppText("Email", "電子郵件", language: appLanguage))
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(localizedAppText("Required", "必填", language: appLanguage))
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }

                        HStack(spacing: 12) {
                            Image(systemName: "envelope.fill")
                                .foregroundStyle(Color.forestGreen)
                                .frame(width: 22)

                            TextField(localizedAppText("you@example.com", "you@example.com", language: appLanguage), text: $email)
                                .textContentType(.emailAddress)
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 56)
                        .background(Color(.secondarySystemBackground).opacity(0.85), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.forestGreen.opacity(0.12), lineWidth: 1)
                        }

                        HStack(spacing: 12) {
                            Image(systemName: "lock.fill")
                                .foregroundStyle(Color.forestGreen)
                                .frame(width: 22)

                            Group {
                                if showPassword {
                                    TextField(localizedAppText("Password", "密碼", language: appLanguage), text: $password)
                                        .textContentType(.oneTimeCode)
                                } else {
                                    SecureField(localizedAppText("Password", "密碼", language: appLanguage), text: $password)
                                        .textContentType(.oneTimeCode)
                                }
                            }

                            Button {
                                showPassword.toggle()
                            } label: {
                                Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                    .foregroundStyle(.secondary)
                                    .frame(width: 28, height: 28)
                            }
                            .accessibilityLabel(localizedAppText("Show or hide password", "顯示或隱藏密碼", language: appLanguage))
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 56)
                        .background(Color(.secondarySystemBackground).opacity(0.85), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.forestGreen.opacity(0.12), lineWidth: 1)
                        }

                        if !errorMessage.isEmpty {
                            Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(.red)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }

                        Button {
                            submitCredentials()
                        } label: {
                            HStack {
                                Text(isCreatingAccount
                                    ? localizedAppText("Create account", "建立帳號", language: appLanguage)
                                    : localizedAppText("Sign in", "登入", language: appLanguage))
                                    .font(.headline)
                                Spacer()
                                Image(systemName: "arrow.right")
                                    .font(.headline.weight(.bold))
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 18)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.forestGreen.gradient, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .shadow(color: Color.forestGreen.opacity(0.30), radius: 14, y: 8)
                        .disabled(email.isEmpty || password.count < 6)
                        .opacity(email.isEmpty || password.count < 6 ? 0.55 : 1)

                        Button {
                            isCreatingAccount.toggle()
                            errorMessage = ""
                        } label: {
                            HStack(spacing: 5) {
                                Text(isCreatingAccount
                                    ? localizedAppText("Already have an account?", "已經有帳號？", language: appLanguage)
                                    : localizedAppText("New here?", "第一次使用？", language: appLanguage))
                                    .foregroundStyle(.secondary)

                                Text(isCreatingAccount
                                    ? localizedAppText("Sign in", "登入", language: appLanguage)
                                    : localizedAppText("Create a local account", "建立本機帳號", language: appLanguage))
                                    .fontWeight(.bold)
                                    .foregroundStyle(Color.forestGreen)
                            }
                            .font(.subheadline)
                            .frame(maxWidth: .infinity)
                        }

                        HStack(spacing: 8) {
                            Image(systemName: "lock.shield.fill")
                                .foregroundStyle(Color.forestGreen)
                            Text(localizedAppText("Local account mode: your credentials stay on this device.", "本機帳號模式：你的帳密只會保留在這台裝置。", language: appLanguage))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(24)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .stroke(.white.opacity(0.38), lineWidth: 1)
                    }
                    .shadow(color: .black.opacity(0.16), radius: 30, y: 14)
                    .padding(.horizontal, 18)

                    Text(localizedAppText("A calm place for focused learning.", "為專注學習保留一個安靜的地方。", language: appLanguage))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.white.opacity(0.58))
                        .padding(.bottom, 18)
                }
            }
            .scrollIndicators(.hidden)
        }
    }

    private func submitCredentials() {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard normalizedEmail.contains("@"), normalizedEmail.contains(".") else {
            errorMessage = appLanguage == "en" ? "Please enter a valid email address." : "請輸入有效的電子郵件地址。"
            return
        }

        if isCreatingAccount {
            var accounts = loadLocalAccounts()
            accounts[normalizedEmail] = password
            saveLocalAccounts(accounts)
            registeredEmail = normalizedEmail
            registeredPassword = password
            errorMessage = ""
            onSignIn(normalizedEmail)
        } else if loadLocalAccounts()[normalizedEmail] == password
                    || (normalizedEmail == registeredEmail && password == registeredPassword) {
            if registeredEmail.isEmpty {
                var accounts = loadLocalAccounts()
                accounts[normalizedEmail] = password
                saveLocalAccounts(accounts)
            }
            errorMessage = ""
            onSignIn(normalizedEmail)
        } else {
            errorMessage = registeredEmail.isEmpty
                ? (appLanguage == "en" ? "Create a local account first." : "請先建立本機帳號。")
                : (appLanguage == "en" ? "Email or password is incorrect." : "電子郵件或密碼錯誤。")
        }
    }
}

struct HomeView: View {
    let accountEmail: String
    let onSignOut: () -> Void
    @AppStorage("appLanguage") private var appLanguage = "zh-Hant"

    var body: some View {
        TabView {
            DashboardView(accountEmail: accountEmail)
                .tabItem {
                    Label(localizedAppText("Home", "首頁", language: appLanguage), systemImage: "tree.fill")
                }

            AIChatView(accountEmail: accountEmail)
                .tabItem {
                    Label(localizedAppText("AI Assistant", "AI 小幫手", language: appLanguage), systemImage: "sparkles")
                }

            BoardView(accountEmail: accountEmail)
                .tabItem {
                    Label(localizedAppText("Board", "留言板", language: appLanguage), systemImage: "bubble.left.and.bubble.right.fill")
                }

            HistoryView(accountEmail: accountEmail, onSignOut: onSignOut)
                .tabItem {
                    Label(localizedAppText("Journal", "學習日誌", language: appLanguage), systemImage: "book.closed.fill")
                }
        }
        .tint(Color.forestGreen)
    }
}

struct DashboardView: View {
    let accountEmail: String
    @AppStorage("appLanguage") private var appLanguage = "zh-Hant"
    @Environment(\.modelContext) private var modelContext
    @Query private var sessions: [StudySession]
    private let focusTip = FocusTip()
    @State private var showingAddSession = false
    @State private var showingFocusTimer = false
    @State private var showingGoalEditor = false
    @State private var weeklyGoalMinutes: Int
    @AppStorage("focusTimerLaunchRequest") private var focusTimerLaunchRequest = 0

    init(accountEmail: String) {
        self.accountEmail = accountEmail
        let savedGoal = UserDefaults.standard.integer(forKey: "weeklyGoalMinutes.\(accountEmail)")
        _weeklyGoalMinutes = State(initialValue: savedGoal > 0 ? savedGoal : 150)
        let email = accountEmail
        _sessions = Query(
            filter: #Predicate<StudySession> { session in
                session.ownerEmail == email
            },
            sort: \StudySession.createdAt,
            order: .reverse
        )
    }

    private var totalMinutes: Int {
        sessions.reduce(0) { $0 + $1.minutes }
    }

    private var thisWeekMinutes: Int {
        let startOfWeek = Calendar.current.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
        return sessions
            .filter { $0.createdAt >= startOfWeek }
            .reduce(0) { $0 + $1.minutes }
    }

    private var focusStreak: Int {
        let calendar = Calendar.current
        let days = Set(sessions.map { calendar.startOfDay(for: $0.createdAt) })
        var streak = 0
        var date = calendar.startOfDay(for: .now)
        while days.contains(date) {
            streak += 1
            date = calendar.date(byAdding: .day, value: -1, to: date) ?? date
        }
        return streak
    }

    private var weekData: [StudyDay] {
        let calendar = Calendar.current
        return (0..<7).reversed().map { offset in
            let date = calendar.date(byAdding: .day, value: -offset, to: .now) ?? .now
            let minutes = sessions
                .filter { calendar.isDate($0.createdAt, inSameDayAs: date) }
                .reduce(0) { $0 + $1.minutes }
            return StudyDay(
                label: date.formatted(.dateTime.weekday(.abbreviated)),
                minutes: minutes
            )
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    DashboardHeader(totalMinutes: totalMinutes)
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .popoverTip(focusTip)

                    ProgressCard(totalMinutes: totalMinutes)

                    WeeklyGoalCard(
                        completedMinutes: thisWeekMinutes,
                        goalMinutes: weeklyGoalMinutes,
                        streak: focusStreak,
                        onEditGoal: { showingGoalEditor = true }
                    )

                    VStack(alignment: .leading, spacing: 12) {
                        Text(localizedAppText("Focus trend", "專注趨勢", language: appLanguage))
                            .font(.system(.headline, design: .rounded).weight(.semibold))
                        Chart(weekData) { day in
                            BarMark(
                                x: .value("Day", day.label),
                                y: .value("Minutes", day.minutes)
                            )
                            .foregroundStyle(Color.forestGreen.gradient)
                            .cornerRadius(5)
                        }
                        .chartYAxis {
                            AxisMarks(position: .leading)
                        }
                        .frame(height: 170)
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    }

                    HStack(spacing: 12) {
                        Button {
                            showingFocusTimer = true
                        } label: {
                            Label(localizedAppText("Focus timer", "專注計時", language: appLanguage), systemImage: "timer")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .tint(Color.forestGreen)

                        Button {
                            showingAddSession = true
                        } label: {
                            Label(localizedAppText("Record session", "記錄時段", language: appLanguage), systemImage: "plus.circle.fill")
                                .frame(maxWidth: .infinity)
                        }
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .tint(Color.forestGreen)
                }
                .padding()
            }
            .background(Color.forestBackground)
            .navigationTitle(localizedAppText("Time to Study", "該讀一下書了", language: appLanguage))
            .sheet(isPresented: $showingAddSession) {
                        AddSessionView(accountEmail: accountEmail)
            }
            .sheet(isPresented: $showingFocusTimer) {
                FocusTimerView()
            }
            .sheet(isPresented: $showingGoalEditor, onDismiss: saveWeeklyGoal) {
                WeeklyGoalEditorView(goalMinutes: $weeklyGoalMinutes)
            }
            .task {
                consumeFocusTimerLaunchRequest()
            }
            .onChange(of: focusTimerLaunchRequest) { _, _ in
                consumeFocusTimerLaunchRequest()
            }
        }
    }

    private func consumeFocusTimerLaunchRequest() {
        guard focusTimerLaunchRequest != 0 else { return }
        showingFocusTimer = true
        focusTimerLaunchRequest = 0
    }

    private func saveWeeklyGoal() {
        UserDefaults.standard.set(weeklyGoalMinutes, forKey: "weeklyGoalMinutes.\(accountEmail)")
    }
}

struct WeeklyGoalCard: View {
    let completedMinutes: Int
    let goalMinutes: Int
    let streak: Int
    let onEditGoal: () -> Void
    @AppStorage("appLanguage") private var appLanguage = "zh-Hant"

    private var progress: Double {
        min(Double(completedMinutes) / Double(max(goalMinutes, 1)), 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label(
                    localizedAppText("Weekly focus goal", "每週專注目標", language: appLanguage),
                    systemImage: "target"
                )
                .font(.system(.headline, design: .rounded).weight(.semibold))

                Spacer()

                Button(action: onEditGoal) {
                    Image(systemName: "pencil")
                        .font(.caption.bold())
                        .foregroundStyle(Color.forestGreen)
                        .padding(8)
                        .background(Color.forestGreen.opacity(0.12), in: Circle())
                }
                .accessibilityLabel(localizedAppText("Edit weekly goal", "編輯每週目標", language: appLanguage))
            }

            HStack(alignment: .lastTextBaseline) {
                Text("\(completedMinutes)")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.forestGreen)
                Text(localizedAppText(
                    "of \(formattedStudyDuration(goalMinutes, language: appLanguage))",
                    "／\(formattedStudyDuration(goalMinutes, language: appLanguage))",
                    language: appLanguage
                ))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Label(
                    localizedAppText("\(streak) day streak", "連續 \(streak) 天", language: appLanguage),
                    systemImage: "flame.fill"
                )
                .font(.caption.bold())
                .foregroundStyle(.orange)
            }

            ProgressView(value: progress)
                .tint(Color.forestGreen)
                .scaleEffect(x: 1, y: 1.5, anchor: .center)
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct WeeklyGoalEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var goalMinutes: Int
    @AppStorage("appLanguage") private var appLanguage = "zh-Hant"
    @State private var hoursText: String
    @State private var minutesText: String

    init(goalMinutes: Binding<Int>) {
        _goalMinutes = goalMinutes
        let totalMinutes = goalMinutes.wrappedValue
        _hoursText = State(initialValue: String(totalMinutes / 60))
        _minutesText = State(initialValue: String(totalMinutes % 60))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(localizedAppText("Weekly focus goal", "每週專注目標", language: appLanguage)) {
                    HStack {
                        TextField(localizedAppText("Hours", "小時", language: appLanguage), text: $hoursText)
                            .keyboardType(.numberPad)
                        Text(localizedAppText("hours", "小時", language: appLanguage))
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        TextField(localizedAppText("Minutes", "分鐘", language: appLanguage), text: $minutesText)
                            .keyboardType(.numberPad)
                        Text(localizedAppText("minutes", "分鐘", language: appLanguage))
                            .foregroundStyle(.secondary)
                    }
                }

                Text(localizedAppText("Maximum: 140 hours", "上限：140 小時", language: appLanguage))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .navigationTitle(localizedAppText("Edit goal", "編輯目標", language: appLanguage))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(localizedAppText("Cancel", "取消", language: appLanguage)) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(localizedAppText("Save", "儲存", language: appLanguage)) {
                        saveGoal()
                    }
                }
            }
        }
    }

    private func saveGoal() {
        let hours = min(max(Int(hoursText) ?? 0, 0), 140)
        let minutes = min(max(Int(minutesText) ?? 0, 0), 59)
        goalMinutes = min(hours * 60 + minutes, 140 * 60)
        dismiss()
    }
}

struct FocusTimerView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("appLanguage") private var appLanguage = "zh-Hant"
    @State private var durationMinutes = 25
    @State private var durationText = "25"
    @State private var remainingSeconds = 25 * 60
    @State private var isRunning = false
    @State private var timerTask: Task<Void, Never>?
    @AppStorage("focusTimerRequestedDuration") private var requestedDuration = 0

    private var minuteText: String {
        String(format: "%02d:%02d", remainingSeconds / 60, remainingSeconds % 60)
    }

    private var durationSeconds: Int {
        max(durationMinutes, 1) * 60
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 28) {
                HStack(spacing: 10) {
                    Text(localizedAppText("Duration", "專注時間", language: appLanguage))
                        .font(.subheadline.weight(.semibold))
                    TextField("25", text: $durationText)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 72)
                        .disabled(isRunning)
                    Text(localizedAppText("min", "分鐘", language: appLanguage))
                        .foregroundStyle(.secondary)
                    Button(localizedAppText("Apply", "套用", language: appLanguage)) {
                        applyDuration()
                    }
                    .buttonStyle(.bordered)
                    .disabled(isRunning)
                }

                ZStack {
                    Circle()
                        .stroke(Color.forestGreen.opacity(0.14), lineWidth: 18)
                    Circle()
                        .trim(from: 0, to: CGFloat(remainingSeconds) / CGFloat(durationSeconds))
                        .stroke(
                            Color.forestGreen.gradient,
                            style: StrokeStyle(lineWidth: 18, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 4) {
                        Text(minuteText)
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(Color.forestGreen)
                        Text(localizedAppText("Focus session", "專注時段", language: appLanguage))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 230, height: 230)

                VStack(spacing: 8) {
                    Text(localizedAppText("One small step at a time", "一次專注一小步", language: appLanguage))
                        .font(.title3.bold())
                    Text(localizedAppText(
                        "Stay focused for \(durationMinutes) minutes, then take a short break.",
                        "專注 \(durationMinutes) 分鐘，接著休息一下。",
                        language: appLanguage
                    ))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 14) {
                    Button {
                        toggleTimer()
                    } label: {
                        Label(
                            localizedAppText(isRunning ? "Pause" : "Start", isRunning ? "暫停" : "開始", language: appLanguage),
                            systemImage: isRunning ? "pause.fill" : "play.fill"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.forestGreen)

                    Button {
                        resetTimer()
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .frame(width: 24, height: 24)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityLabel(localizedAppText("Reset timer", "重設計時器", language: appLanguage))
                }
            }
            .padding(24)
            .navigationTitle(localizedAppText("Focus timer", "專注計時", language: appLanguage))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(localizedAppText("Done", "完成", language: appLanguage)) {
                        dismiss()
                    }
                }
            }
            .onAppear {
                applyRequestedDurationIfNeeded()
            }
            .onDisappear {
                timerTask?.cancel()
            }
        }
    }

    private func applyRequestedDurationIfNeeded() {
        guard requestedDuration > 0 else { return }
        durationMinutes = min(max(requestedDuration, 1), 600)
        durationText = String(durationMinutes)
        remainingSeconds = durationSeconds
        requestedDuration = 0
        toggleTimer()
    }

    private func toggleTimer() {
        if isRunning {
            timerTask?.cancel()
            isRunning = false
        } else {
            isRunning = true
            timerTask = Task { @MainActor in
                while !Task.isCancelled && remainingSeconds > 0 {
                    try? await Task.sleep(for: .seconds(1))
                    if !Task.isCancelled {
                        remainingSeconds -= 1
                    }
                }
                if remainingSeconds == 0 {
                    isRunning = false
                }
            }
        }
    }

    private func resetTimer() {
        timerTask?.cancel()
        remainingSeconds = durationSeconds
        isRunning = false
    }

    private func applyDuration() {
        durationMinutes = min(max(Int(durationText) ?? 25, 1), 600)
        durationText = String(durationMinutes)
        resetTimer()
    }
}

struct DashboardHeader: View {
    let totalMinutes: Int
    @AppStorage("appLanguage") private var appLanguage = "zh-Hant"

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text(localizedAppText("Good to see you", "很高興見到你", language: appLanguage))
                    .font(.system(.title2, design: .rounded).weight(.bold))
                Text(localizedAppText("Stop procrastinating.", "不要再耍廢了。", language: appLanguage))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            ZStack {
                Circle()
                    .fill(Color.forestGreen.opacity(0.14))
                    .frame(width: 56, height: 56)
                Image(systemName: totalMinutes > 0 ? "leaf.fill" : "leaf")
                    .font(.title2)
                    .foregroundStyle(.green)
            }
        }
    }
}

struct ProgressCard: View {
    let totalMinutes: Int
    @AppStorage("appLanguage") private var appLanguage = "zh-Hant"
    @Environment(\.locale) private var locale

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "flame.fill")
                .font(.title)
                .foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 4) {
                Text(locale.identifier.hasPrefix("en") ? "\(totalMinutes) minutes" : "\(totalMinutes) 分鐘")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                Text(localizedAppText("Only this much focus?! Let's go! 🔥🔥", "只專注這一點時間！？ 要拼ㄚ 🔥🔥", language: appLanguage))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Group {
                if totalMinutes >= 120 {
                    Text(localizedAppText("Growing", "成長中", language: appLanguage))
                } else {
                    Text(localizedAppText("Started", "已開始", language: appLanguage))
                }
            }
                .font(.system(.caption, design: .rounded).weight(.bold))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.forestGreen.opacity(0.14), in: Capsule())
                .foregroundStyle(Color.forestGreen)
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct AddSessionView: View {
    let accountEmail: String
    @AppStorage("appLanguage") private var appLanguage = "zh-Hant"
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var topic = ""
    @State private var minutesText = "25"
    @State private var reflection = ""

    var body: some View {
        NavigationStack {
            Form {
                Section(localizedAppText("What did you focus on?", "你專注了什麼？", language: appLanguage)) {
                    TextField(localizedAppText("For example: SwiftUI design", "例如：SwiftUI 設計", language: appLanguage), text: $topic)
                }

                Section(localizedAppText("How long did it take?", "花了多久？", language: appLanguage)) {
                    TextField(localizedAppText("Minutes (1–600)", "分鐘數（1–600）", language: appLanguage), text: $minutesText)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                }

                Section(localizedAppText("Small reflection", "小小心得", language: appLanguage)) {
                    TextEditor(text: $reflection)
                        .frame(minHeight: 110)
                        .scrollContentBackground(.hidden)
                        .background(.clear)
                }
            }
            .navigationTitle(localizedAppText("New session", "新增時段", language: appLanguage))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(localizedAppText("Cancel", "取消", language: appLanguage)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(localizedAppText("Save", "儲存", language: appLanguage)) {
                        let session = StudySession(
                            topic: topic.isEmpty ? "Focused study" : topic,
                            minutes: min(max(Int(minutesText) ?? 25, 1), 600),
                            reflection: reflection,
                            ownerEmail: accountEmail
                        )
                        modelContext.insert(session)
                        dismiss()
                    }
                }
            }
        }
    }
}

struct QuickPromptChips: View {
    let onSelect: (String) -> Void
    @AppStorage("appLanguage") private var appLanguage = "zh-Hant"

    private var prompts: [(String, String)] {
        [
            ("Plan a 25-minute study session", "規劃 25 分鐘學習"),
            ("Give me the next small step", "給我下一個步驟"),
            ("Help me review SwiftUI", "幫我複習 SwiftUI")
        ]
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(prompts, id: \.0) { prompt in
                    Button {
                        onSelect(localizedAppText(prompt.0, prompt.1, language: appLanguage))
                    } label: {
                        Text(localizedAppText(prompt.0, prompt.1, language: appLanguage))
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.forestGreen.opacity(0.10), in: Capsule())
                            .foregroundStyle(Color.forestGreen)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

struct AIChatView: View {
    let accountEmail: String
    private let assistantTip = AIAssistantTip()
    @AppStorage("appLanguage") private var appLanguage = "zh-Hant"
    @State private var prompt = ""
    @FocusState private var isPromptFocused: Bool
    @State private var messages: [ChatMessage] = [
        ChatMessage(
            role: .assistant,
            text: localizedAppText(
                "Hi! I am your AI study assistant. Ask me to plan your study or suggest the next step.",
                "你好！我是你的 AI 學習小幫手。可以請我規劃學習計畫或提供下一個步驟。",
                language: UserDefaults.standard.string(forKey: "appLanguage") ?? "zh-Hant"
            )
        )
    ]
    @State private var isThinking = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 14) {
                        ForEach(messages) { message in
                            ChatBubble(message: message)
                        }
                        if isThinking {
                            ProgressView(localizedAppText("Thinking…", "思考中……", language: appLanguage))
                                .padding(.horizontal)
                        }
                    }
                    .padding()
                }

                QuickPromptChips { selectedPrompt in
                    prompt = selectedPrompt
                    isPromptFocused = true
                }
                .padding(.bottom, 8)

                HStack(spacing: 10) {
                    TextEditor(text: $prompt)
                        .focused($isPromptFocused)
                        .frame(minHeight: 42, maxHeight: 100)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .scrollContentBackground(.hidden)
                        .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 12))
                        .overlay(alignment: .topLeading) {
                            if prompt.isEmpty {
                                Text(localizedAppText("Ask your AI assistant…", "詢問 AI 小幫手……", language: appLanguage))
                                    .foregroundStyle(.secondary)
                                    .padding(.horizontal, 13)
                                    .padding(.vertical, 11)
                                    .allowsHitTesting(false)
                            }
                        }

                    Button {
                        sendPrompt()
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.title)
                            .foregroundStyle(Color.forestGreen)
                    }
                    .disabled(prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isThinking)
                }
                .padding()
                .background(.regularMaterial)
            }
            .background(Color.forestBackground)
            .navigationTitle(localizedAppText("AI Assistant", "AI 小幫手", language: appLanguage))
            .popoverTip(assistantTip)
            .onChange(of: appLanguage) { _, newLanguage in
                if messages.count == 1, messages[0].role == .assistant {
                    messages[0] = ChatMessage(
                        role: .assistant,
                        text: newLanguage == "en"
                            ? "Hi! I am your AI study assistant. Ask me to plan your study or suggest the next step."
                            : "你好！我是你的 AI 學習小幫手。可以請我規劃學習計畫或提供下一個步驟。"
                    )
                }
            }
        }
    }

    private func sendPrompt() {
        let question = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty else { return }

        messages.append(ChatMessage(role: .user, text: question))
        prompt = ""
        isThinking = true

        let recentConversation = messages
            .suffix(8)
            .map { message in
                let speaker = message.role == .user ? "使用者" : "AI 小幫手"
                return "\(speaker)：\(message.text)"
            }
            .joined(separator: "\n")

        Task {
            let answer = await LocalAIService.reply(
                to: recentConversation,
                language: appLanguage
            )
            messages.append(ChatMessage(role: .assistant, text: answer))
            isThinking = false
        }
    }
}

struct ChatMessage: Identifiable {
    enum Role {
        case user
        case assistant
    }

    let id = UUID()
    let role: Role
    let text: String
}

struct ChatBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack {
            if message.role == .user {
                Spacer(minLength: 44)
            }
            Text(message.text)
                .padding(12)
                .foregroundStyle(message.role == .user ? .white : .primary)
                .background(
                    message.role == .user ? Color.forestGreen : Color.secondary.opacity(0.12),
                    in: RoundedRectangle(cornerRadius: 17)
                )
            if message.role == .assistant {
                Spacer(minLength: 44)
            }
        }
    }
}

enum LocalAIService {
    static func reply(to conversation: String, language: String) async -> String {
#if canImport(FoundationModels)
        if SystemLanguageModel.default.isAvailable {
            do {
                let session = LanguageModelSession(instructions: """
                你是「該讀一下書了」中的 AI 小幫手，語氣自然、真誠、有溫度。
                請根據對話脈絡回答最後一個使用者訊息，不要只套用固定格式。
                回答可以簡短聊天、提出一個問題、舉例或提供建議；只有在真的有幫助時才使用條列。
                依照使用者的語氣與問題複雜度調整長度，避免每次都用相同的開場或結尾。
                請使用與使用者主要使用的語言相同的語言回答。
                不要聲稱自己是人類，也不要提供醫療、法律或金融建議。
                """)
                let response = try await session.respond(to: conversation)
                return response.content
            } catch {
                // Fall through to varied local responses when the model is unavailable.
            }
        }
#endif
        return await fallbackReply(to: conversation, language: language)
    }

    private static func fallbackReply(to conversation: String, language: String) async -> String {
        try? await Task.sleep(for: .milliseconds(450))

        let normalized = conversation.lowercased()
        let responses: [String]

        if language == "en" {
            if normalized.contains("plan") || normalized.contains("規劃") {
                responses = [
                    "Let’s keep it manageable: choose one outcome, spend 20–25 minutes on it, then pause and see what still feels unclear.",
                    "A simple plan could work well here. What would you like to have finished by the end of your next focused session?",
                    "Start smaller than your first instinct: one clear goal, one short work block, and a quick note about what you learned."
                ]
            } else if normalized.contains("swift") || normalized.contains("code") || normalized.contains("程式") {
                responses = [
                    "Try reducing it to the smallest example that still shows the problem. That usually makes the next step much easier to see.",
                    "I’d test one assumption at a time here. Make a tiny change, run it, and compare what actually changed.",
                    "A good next move is to write down the expected result before running the code. The difference often points straight to the issue."
                ]
            } else {
                responses = [
                    "That sounds worth exploring. What part feels most important or most unclear right now?",
                    "You could start with one small, concrete step and use the result to decide where to go next.",
                    "I’m with you. Tell me a little more about what you’re trying to achieve, and we can shape the next step together."
                ]
            }
        } else if normalized.contains("plan") || normalized.contains("規劃") {
            responses = [
                "我們先把目標縮小一點：下一個專注時段只完成一件事，結束後再看看哪裡需要調整。",
                "可以先從一個簡單計畫開始。你希望下一次專注結束時，具體完成什麼？",
                "先不要急著安排太多內容，挑一個最重要的目標，完成一小段後再決定下一步。"
            ]
        } else if normalized.contains("swift") || normalized.contains("code") || normalized.contains("程式") {
            responses = [
                "可以先縮成一個仍然會出現問題的最小範例，通常這樣就比較容易看出下一步。",
                "我會建議一次只驗證一個假設：先做一個小修改、執行看看，再比較實際發生了什麼。",
                "先寫下你預期程式應該怎麼運作，再和實際結果比較，差異通常會提示問題在哪裡。"
            ]
        } else {
            responses = [
                "這個想法值得繼續探索。你現在覺得最重要，或最不確定的部分是哪一個？",
                "可以先做一個小而具體的動作，再根據結果決定接下來往哪裡走。",
                "我懂你的方向。再多告訴我一點你想達成的事，我們一起找一個自然的下一步。"
            ]
        }

        let selector = conversation.utf8.reduce(0) { $0 + Int($1) } % responses.count
        return responses[selector]
    }
}

struct HistoryView: View {
    let accountEmail: String
    let onSignOut: () -> Void
    @Query private var sessions: [StudySession]
    @AppStorage("appLanguage") private var appLanguage = "zh-Hant"

    init(accountEmail: String, onSignOut: @escaping () -> Void) {
        self.accountEmail = accountEmail
        self.onSignOut = onSignOut
        let email = accountEmail
        _sessions = Query(
            filter: #Predicate<StudySession> { session in
                session.ownerEmail == email
            },
            sort: \StudySession.createdAt,
            order: .reverse
        )
    }

    private var shareSummary: String {
        let title = localizedAppText("Your study summary", "讀書 學習摘要", language: appLanguage)
        guard !sessions.isEmpty else {
            return title + "\n" + localizedAppText("No study sessions yet.", "目前還沒有學習時段。", language: appLanguage)
        }
        let lines = sessions.prefix(8).map { session in
            "• \(session.topic) — \(session.minutes) " + localizedAppText("minutes", "分鐘", language: appLanguage)
        }
        return title + "\n\n" + lines.joined(separator: "\n")
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if sessions.isEmpty {
                        ContentUnavailableView(
                            "No sessions yet",
                            systemImage: "book.closed",
                            description: Text(localizedAppText("Your study journal will appear here.", "你的學習日誌會出現在這裡。", language: appLanguage))
                        )
                    } else {
                        ForEach(Array(sessions.indexed()), id: \.element.id) { item in
                            SessionRow(session: item.element, sequence: item.index + 1)
                        }
                    }
                }

                Section(localizedAppText("Language", "語言", language: appLanguage)) {
                    Picker(localizedAppText("App language", "App 語言", language: appLanguage), selection: $appLanguage) {
                        Text(localizedAppText("English", "英文", language: appLanguage)).tag("en")
                        Text(localizedAppText("Traditional Chinese", "繁體中文", language: appLanguage)).tag("zh-Hant")
                    }
                }

                Section(localizedAppText("Account", "帳號", language: appLanguage)) {
                    Button(localizedAppText("Sign out", "登出", language: appLanguage), role: .destructive, action: onSignOut)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.forestBackground)
            .navigationTitle(localizedAppText("Journal", "學習日誌", language: appLanguage))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    ShareLink(item: shareSummary) {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .accessibilityLabel(localizedAppText("Share study summary", "分享學習摘要", language: appLanguage))
                }
            }
        }
    }
}

struct SessionRow: View {
    let session: StudySession
    let sequence: Int
    @AppStorage("appLanguage") private var appLanguage = "zh-Hant"
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(locale.identifier.hasPrefix("en") ? "Session \(sequence)  \(session.topic)" : "第\(sequence)筆  \(session.topic)")
                    .font(.headline)
                Spacer()
                Text(locale.identifier.hasPrefix("en") ? "\(session.minutes) min" : "\(session.minutes) 分鐘")
                    .font(.subheadline.bold())
                    .foregroundStyle(.green)
            }
            Text(session.createdAt, format: .dateTime.month().day().hour().minute())
                .font(.caption)
                .foregroundStyle(.secondary)
            if !session.reflection.isEmpty {
                Text(session.reflection)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [StudySession.self, BoardPost.self], inMemory: true)
}
