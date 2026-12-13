import AppIntents
import WidgetKit

/// Ticks (or unticks) today's task of a hobby. Used by the widget's check buttons.
struct ToggleTaskIntent: AppIntent {
    static var title: LocalizedStringResource = "Aufgabe abhaken"
    static var description = IntentDescription("Hakt die heutige Aufgabe eines Hobbys ab.")

    @Parameter(title: "Hobby-ID")
    var hobbyID: String

    init() {}

    init(hobbyID: String) {
        self.hobbyID = hobbyID
    }

    func perform() async throws -> some IntentResult {
        var data = AppData.load()
        if let i = data.hobbies.firstIndex(where: { $0.id == hobbyID }) {
            data.hobbies[i].toggleToday()
            data.save()
            Reminders.reschedule(data)
        }
        return .result()
    }
}
