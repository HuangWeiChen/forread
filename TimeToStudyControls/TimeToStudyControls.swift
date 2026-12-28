import AppIntents
import SwiftUI
import WidgetKit

struct FocusTimerControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "devplaceholder.Untitled-Project.focusTimerControl") {
            ControlWidgetButton(
                action: OpenURLIntent(URL(string: "timetostudy://focus-timer") ?? URL(filePath: "/"))
            ) {
                Label("Start Focus Timer", systemImage: "timer")
            }
        }
        .displayName("Start Focus Timer")
        .description("Open Time to Study and start a focus timer.")
    }
}
