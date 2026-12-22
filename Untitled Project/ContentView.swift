import SwiftUI
import SwiftData
import TipKit
import Charts

@Model
final class StudySession {
    var id: UUID
    var topic: String
    var minutes: Int
    var createdAt: Date
    var reflection: String

    init(topic: String, minutes: Int, reflection: String = "") {
        self.id = UUID()
        self.topic = topic
        self.minutes = minutes
        self.createdAt = .now
        self.reflection = reflection
    }
}

struct FocusTip: Tip {
    var title: Text {
        Text("Your study forest")
    }

    var message: Text? {
        Text("Record a focus session and watch your forest grow.")
    }

    var image: Image? {
        Image(systemName: "leaf.fill")
    }
}

struct AICoachTip: Tip {
    var title: Text {
        Text("Meet your AI coach")
    }

    var message: Text? {
        Text("Ask for a study plan, a summary, or a small next step.")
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

    var body: some View {
        Group {
            if isSignedIn {
                HomeView {
                    isSignedIn = false
                }
            } else {
                LoginView {
                    isSignedIn = true
                }
            }
        }
        .task {
            try? Tips.configure([
                .displayFrequency(.immediate)
            ])
        }
    }
}

struct LoginView: View {
    let onSignIn: () -> Void
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.mint.opacity(0.18), .blue.opacity(0.12), .indigo.opacity(0.08)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 26) {
                    Spacer(minLength: 40)

                    Image(systemName: "tree.fill")
                        .font(.system(size: 58))
                        .foregroundStyle(.green.gradient)
                        .symbolRenderingMode(.hierarchical)

                    VStack(spacing: 8) {
                        Text("ForestMind")
                            .font(.largeTitle.bold())
                        Text("Grow one focused moment at a time.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    VStack(spacing: 14) {
                        TextField("Email", text: $email)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .padding()
                            .background(.background, in: RoundedRectangle(cornerRadius: 16))

                        HStack {
                            Group {
                                if showPassword {
                                    TextField("Password", text: $password)
                                } else {
                                    SecureField("Password", text: $password)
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

                    Button(action: onSignIn) {
                        Text("Sign in")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .tint(.green)
                    .disabled(email.isEmpty || password.isEmpty)

                    HStack {
                        Rectangle().frame(height: 1).foregroundStyle(.quaternary)
                        Text("or").foregroundStyle(.secondary)
                        Rectangle().frame(height: 1).foregroundStyle(.quaternary)
                    }

                    Button {
                        onSignIn()
                    } label: {
                        Label("Continue with Google", systemImage: "g.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)

                    Text("Demo mode: any non-empty credentials work.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(24)
            }
        }
    }
}

struct HomeView: View {
    let onSignOut: () -> Void

    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Forest", systemImage: "tree.fill")
                }

            AIChatView()
                .tabItem {
                    Label("AI Coach", systemImage: "sparkles")
                }

            HistoryView(onSignOut: onSignOut)
                .tabItem {
                    Label("Journal", systemImage: "book.closed.fill")
                }
        }
        .tint(.green)
    }
}

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \StudySession.createdAt, order: .reverse) private var sessions: [StudySession]
    private let focusTip = FocusTip()
    @State private var showingAddSession = false

    private var totalMinutes: Int {
        sessions.reduce(0) { $0 + $1.minutes }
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
                        .popoverTip(focusTip)

                    ProgressCard(totalMinutes: totalMinutes)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Focus trend")
                            .font(.headline)
                        Chart(weekData) { day in
                            BarMark(
                                x: .value("Day", day.label),
                                y: .value("Minutes", day.minutes)
                            )
                            .foregroundStyle(.green.gradient)
                            .cornerRadius(5)
                        }
                        .chartYAxis {
                            AxisMarks(position: .leading)
                        }
                        .frame(height: 170)
                        .padding()
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 22))
                    }

                    Button {
                        showingAddSession = true
                    } label: {
                        Label("Log a focus session", systemImage: "plus.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .tint(.green)
                }
                .padding()
            }
            .navigationTitle("ForestMind")
            .sheet(isPresented: $showingAddSession) {
                AddSessionView()
            }
        }
    }
}

struct DashboardHeader: View {
    let totalMinutes: Int

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Good to see you")
                    .font(.title2.bold())
                Text("Your next small step is enough.")
                    .foregroundStyle(.secondary)
            }
            Spacer()
            ZStack {
                Circle()
                    .fill(.green.opacity(0.14))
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

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "flame.fill")
                .font(.title)
                .foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 4) {
                Text("(totalMinutes) minutes")
                    .font(.title3.bold())
                Text("focused in your forest")
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(totalMinutes >= 120 ? "Growing" : "Started")
                .font(.caption.bold())
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(.green.opacity(0.14), in: Capsule())
                .foregroundStyle(.green)
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 22))
    }
}

struct AddSessionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var topic = ""
    @State private var minutes = 25
    @State private var reflection = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("What did you focus on?") {
                    TextField("e.g. SwiftUI layout", text: $topic)
                }

                Section("How long?") {
                    Stepper("(minutes) minutes", value: $minutes, in: 5...180, step: 5)
                }

                Section("Tiny reflection") {
                    TextField("What clicked today?", text: $reflection, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("New session")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let session = StudySession(
                            topic: topic.isEmpty ? "Focused study" : topic,
                            minutes: minutes,
                            reflection: reflection
                        )
                        modelContext.insert(session)
                        dismiss()
                    }
                }
            }
        }
    }
}

struct AIChatView: View {
    private let coachTip = AICoachTip()
    @State private var prompt = ""
    @State private var messages: [ChatMessage] = [
        ChatMessage(role: .assistant, text: "Hi! I’m your offline AI study coach. Ask me for a plan or a next step.")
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
                            ProgressView("Thinking…")
                                .padding(.horizontal)
                        }
                    }
                    .padding()
                }

                HStack(spacing: 10) {
                    TextField("Ask your AI coach…", text: $prompt, axis: .vertical)
                        .lineLimit(1...4)
                        .textFieldStyle(.roundedBorder)

                    Button {
                        sendPrompt()
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.title)
                    }
                    .disabled(prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isThinking)
                }
                .padding()
                .background(.bar)
            }
            .navigationTitle("AI Coach")
            .popoverTip(coachTip)
        }
    }

    private func sendPrompt() {
        let question = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty else { return }
        messages.append(ChatMessage(role: .user, text: question))
        prompt = ""
        isThinking = true

        Task {
            let answer = await LocalAIService.reply(to: question)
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
                    message.role == .user ? Color.green : Color.secondary.opacity(0.12),
                    in: RoundedRectangle(cornerRadius: 17)
                )
            if message.role == .assistant {
                Spacer(minLength: 44)
            }
        }
    }
}

enum LocalAIService {
    static func reply(to prompt: String) async -> String {
        try? await Task.sleep(for: .milliseconds(450))
        let normalized = prompt.lowercased()
        if normalized.contains("plan") || normalized.contains("規劃") {
            return "Try a 25-minute loop: 5 minutes to define the goal, 15 minutes of focused work, then 5 minutes to write one takeaway. Small loops make progress visible."
        }
        if normalized.contains("swift") || normalized.contains("code") || normalized.contains("程式") {
            return "Start with one concrete question. Write a tiny example, run it, and record what changed. I suggest asking: “What is the smallest version I can make compile?”"
        }
        return "That sounds worth exploring. Choose the smallest next action you can finish in 10 minutes, then log what you learned. Momentum is a feature, too."
    }
}

struct HistoryView: View {
    let onSignOut: () -> Void
    @Query(sort: \StudySession.createdAt, order: .reverse) private var sessions: [StudySession]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if sessions.isEmpty {
                        ContentUnavailableView(
                            "No sessions yet",
                            systemImage: "book.closed",
                            description: Text("Your learning journal will appear here.")
                        )
                    } else {
                        ForEach(sessions) { session in
                            SessionRow(session: session)
                        }
                    }
                }

                Section("Account") {
                    Button("Sign out", role: .destructive, action: onSignOut)
                }
            }
            .navigationTitle("Journal")
        }
    }
}

struct SessionRow: View {
    let session: StudySession

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(session.topic)
                    .font(.headline)
                Spacer()
                Text("(session.minutes)m")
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
