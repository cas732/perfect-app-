import Foundation
import UserNotifications

enum Reminders {
    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    /// Plans one reminder per day for the next 30 days at the chosen time.
    /// Today's reminder is skipped once every task of the day is ticked.
    static func reschedule(_ data: AppData) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        guard data.reminderOn, !data.hobbies.isEmpty else { return }
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let openToday = data.hobbies.filter { !$0.doneToday }.map { $0.name }
        for offset in 0..<30 {
            if offset == 0 && openToday.isEmpty { continue }
            guard let day = cal.date(byAdding: .day, value: offset, to: today),
                  let fire = cal.date(bySettingHour: data.reminderMinutes / 60, minute: data.reminderMinutes % 60, second: 0, of: day),
                  fire > Date() else { continue }
            let open = offset == 0 ? openToday : data.hobbies.map { $0.name }
            let content = UNMutableNotificationContent()
            content.title = "Zeit für deine Ziele"
            content.body = open.count == 1
                ? "\(open[0]) ist heute noch offen. Hol dir deine XP."
                : "Heute noch offen: " + open.prefix(4).joined(separator: ", ")
            content.sound = .default
            let comps = cal.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            center.add(UNNotificationRequest(identifier: "reminder-\(offset)", content: content, trigger: trigger))
        }
    }
}
