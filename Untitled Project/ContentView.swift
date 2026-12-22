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

struct AICoachTip: Tip {
    var title: Text {
        Text(localizedAppText("Meet your AI coach", "認識你的 AI 教練", language: UserDefaults.standard.string(forKey: "appLanguage") ?? "zh-Hant"))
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
                colors: [.forestGreen.opacity(0.18), .teal.opacity(0.12), .blue.opacity(0.08)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 26) {
                    Spacer(minLength: 40)

                    Image(systemName: "tree.fill")
                        .font(.system(size: 58, weight: .medium))
                        .foregroundStyle(Color.forestGreen.gradient)
                        .symbolRenderingMode(.hierarchical)
                        .padding(18)
                        .background(.white.opacity(0.72), in: Circle())
                        .shadow(color: Color.forestGreen.opacity(0.18), radius: 18, y: 8)

                    VStack(spacing: 8) {
                        Text(localizedAppText("Time to Study", "該讀一下書了", language: appLanguage))
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .tracking(0.4)
                            .foregroundStyle(Color.forestGreen.gradient)
                        Text(localizedAppText("Grow one focused moment at a time.", "一次專注一個片刻，慢慢成長。", language: appLanguage))
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(.secondary)
                    }

                    VStack(spacing: 14) {
                        TextField(localizedAppText("Email", "電子郵件", language: appLanguage), text: $email)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .padding()
                            .background(.background, in: RoundedRectangle(cornerRadius: 16))

                        HStack {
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
                                Image(systemName: showPassword ? "eye.slash" : "eye")
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding()
                        .background(.background, in: RoundedRectangle(cornerRadius: 16))
                    }

                    if !errorMessage.isEmpty {
                        Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Button {
                        submitCredentials()
                    } label: {
                        Group {
                            if isCreatingAccount {
                                Text(localizedAppText("Create account", "建立帳號", language: appLanguage))
                            } else {
                                Text(localizedAppText("Sign in", "登入", language: appLanguage))
                            }
                        }
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .tint(Color.forestGreen)
                    .shadow(color: Color.forestGreen.opacity(0.22), radius: 12, y: 6)
                    .disabled(email.isEmpty || password.count < 6)

                    Button {
                        isCreatingAccount.toggle()
                        errorMessage = ""
                    } label: {
                        Group {
                            if isCreatingAccount {
                                Text(localizedAppText("Already have an account? Sign in", "已經有帳號？登入", language: appLanguage))
                            } else {
                                Text(localizedAppText("Create a local account", "建立本機帳號", language: appLanguage))
                            }
                        }
                            .font(.footnote)
                    }

                    Text(localizedAppText("Local account mode: your credentials stay on this device.", "本機帳號模式：你的帳密只會保留在這台裝置。", language: appLanguage))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(24)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .stroke(.white.opacity(0.55), lineWidth: 1)
                }
                .padding(.horizontal, 18)
            }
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
                    Label(localizedAppText("AI Coach", "AI 教練", language: appLanguage), systemImage: "sparkles")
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
        }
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
            .onDisappear {
                timerTask?.cancel()
            }
        }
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
    private let coachTip = AICoachTip()
    @AppStorage("appLanguage") private var appLanguage = "zh-Hant"
    @State private var prompt = ""
    @FocusState private var isPromptFocused: Bool
    @State private var messages: [ChatMessage] = [
        ChatMessage(
            role: .assistant,
            text: localizedAppText(
                "Hi! I am your AI study coach. Ask me to plan your study or suggest the next step.",
                "你好！我是你的 AI 學習教練。可以請我規劃學習計畫或提供下一個步驟。",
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
                                Text(localizedAppText("Ask your AI coach…", "詢問 AI 教練……", language: appLanguage))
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
            .navigationTitle(localizedAppText("AI Coach", "AI 教練", language: appLanguage))
            .popoverTip(coachTip)
            .onChange(of: appLanguage) { _, newLanguage in
                if messages.count == 1, messages[0].role == .assistant {
                    messages[0] = ChatMessage(
                        role: .assistant,
                        text: newLanguage == "en"
                            ? "Hi! I am your AI study coach. Ask me to plan your study or suggest the next step."
                            : "你好！我是你的 AI 學習教練。可以請我規劃學習計畫或提供下一個步驟。"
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

        Task {
            let answer = await LocalAIService.reply(to: question, language: appLanguage)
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
    static func reply(to prompt: String, language: String) async -> String {
#if canImport(FoundationModels)
        if SystemLanguageModel.default.isAvailable {
            do {
                let session = LanguageModelSession(instructions: """
                你是該讀一下書了，一位簡潔且鼓勵學習者的教練。
                請使用與使用者問題相同的語言回答，並提供實用的下一個步驟或好的計劃。
                不要聲稱自己是人類，也不要提供醫療、法律或金融建議。
                """)
                let response = try await session.respond(to: prompt)
                return response.content
            } catch {
                // Fall through to the deterministic response when the model is unavailable.
            }
        }
#endif
        return await fallbackReply(to: prompt, language: language)
    }

    private static func fallbackReply(to prompt: String, language: String) async -> String {
        try? await Task.sleep(for: .milliseconds(450))
        if language == "en" {
            let normalized = prompt.lowercased()
            if normalized.contains("plan") || normalized.contains("規劃") {
                return "Try a 25-minute cycle: define the goal for 5 minutes, take focused action for 15 minutes, then write one reflection for the final 5 minutes. Small cycles make progress visible."
            }
            if normalized.contains("swift") || normalized.contains("code") || normalized.contains("程式") {
                return "Start with one specific question, write a minimal example, run it, and note what changed. Ask yourself: what is the smallest compilable version?"
            }
            return "Choose one small action you can finish in 10 minutes, then record what you learned. Continuing forward is a skill too."
        }
        let normalized = prompt.lowercased()
        if normalized.contains("plan") || normalized.contains("規劃") {
            return "試試 25 分鐘循環：5 分鐘定義目標、15 分鐘專注行動，最後 5 分鐘寫下一個心得。小循環能讓進步變得清楚可見。"
        }
        if normalized.contains("swift") || normalized.contains("code") || normalized.contains("程式") {
            return "先提出一個具體問題，寫一個最小範例、執行它，再記錄發生了什麼變化。可以問自己：最小可編譯版本是什麼？"
        }
        return "選擇一個能在 10 分鐘內完成的最小行動，然後記錄你學到的事。持續前進本身也是一種能力。"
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
        .modelContainer(for: StudySession.self, inMemory: true)
}
