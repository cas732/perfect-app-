import SwiftUI
import WidgetKit

final class Store: ObservableObject {
    @Published var data = AppData.load()

    func reload() { data = AppData.load() }

    private func commit() {
        data.save()
        WidgetCenter.shared.reloadAllTimelines()
        Reminders.reschedule(data)
    }

    var hobbies: [Hobby] { data.hobbies.sorted { $0.created < $1.created } }

    func hobby(_ id: String) -> Hobby? { data.hobbies.first { $0.id == id } }

    func upsert(_ h: Hobby) {
        if let i = data.hobbies.firstIndex(where: { $0.id == h.id }) {
            data.hobbies[i] = h
        } else {
            data.hobbies.append(h)
        }
        commit()
    }

    func delete(_ id: String) {
        if let i = data.hobbies.firstIndex(where: { $0.id == id }) {
            data.hobbies[i].photos.forEach(Photos.delete)
            data.hobbies.remove(at: i)
        }
        commit()
    }

    func saveProfile(_ p: Profile) {
        data.profile = p
        commit()
    }

    /// Ticks or unticks today's task. Returns a short message for the toast.
    @discardableResult
    func toggle(_ id: String) -> String? {
        guard let i = data.hobbies.firstIndex(where: { $0.id == id }) else { return nil }
        let before = data.hobbies[i].progress
        data.hobbies[i].toggleToday()
        let h = data.hobbies[i]
        let after = h.progress
        commit()
        guard h.doneToday else { return nil }
        if after.maxed && !before.maxed { return "Ziel erreicht! \(h.name)" }
        if after.level > before.level { return "Level \(after.level) erreicht!" }
        return "+\(h.xpPerDay) XP"
    }

    @MainActor
    func setReminder(on: Bool, minutes: Int) async {
        var allowed = on
        if on { allowed = await Reminders.requestPermission() }
        data.reminderOn = allowed
        data.reminderMinutes = minutes
        commit()
    }
}
