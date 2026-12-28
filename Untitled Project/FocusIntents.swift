import AppIntents
import Foundation

private enum FocusTimerIntentStorage {
    nonisolated static let requestedDurationKey = "focusTimerRequestedDuration"
    nonisolated static let launchRequestKey = "focusTimerLaunchRequest"
}

struct StartFocusTimerIntent: AppIntent {
    static let title: LocalizedStringResource = "Start Focus Timer"
    static let description = IntentDescription("Open the focus timer with a selected duration.")
    static let supportedModes: IntentModes = [.foreground(.immediate)]

    @Parameter(title: "Duration", default: 25)
    var durationMinutes: Int

    static var parameterSummary: some ParameterSummary {
        Summary("Start a \(\.$durationMinutes)-minute focus timer")
    }

    func perform() async throws -> some IntentResult {
        let duration = min(max(durationMinutes, 1), 600)
        UserDefaults.standard.set(duration, forKey: FocusTimerIntentStorage.requestedDurationKey)
        UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: FocusTimerIntentStorage.launchRequestKey)

        return .result(dialog: "Opening your focus timer.")
    }
}

struct TimeToStudyFocusFilter: SetFocusFilterIntent {
    static let title: LocalizedStringResource = "Time to Study Focus"
    static let description = "Customize Time to Study while this Focus is active."

    @Parameter(title: "Reduce study distractions", default: true)
    var reduceDistractions: Bool

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "Study distractions",
            subtitle: reduceDistractions ? "Reduced" : "Allowed"
        )
    }

    var appContext: FocusFilterAppContext {
        FocusFilterAppContext(notificationFilterPredicate: NSPredicate(value: reduceDistractions))
    }

    func perform() async throws -> some IntentResult {
        UserDefaults.standard.set(reduceDistractions, forKey: "timeToStudyReduceDistractions")
        return .result()
    }
}

struct TimeToStudyShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartFocusTimerIntent(),
            phrases: [
                "Start a focus timer in \(.applicationName)",
                "Begin studying with \(.applicationName)"
            ],
            shortTitle: "Start Focus Timer",
            systemImageName: "timer"
        )
    }
}
