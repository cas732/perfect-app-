import Foundation

enum Shared {
    static let groupID = "group.com.cas732.perfectapp"

    static var container: URL {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupID)
            ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    static var dataURL: URL { container.appendingPathComponent("data.json") }

    static var photoDir: URL {
        let url = container.appendingPathComponent("photos", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }
}

enum Day {
    static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    static func key(_ date: Date = Date()) -> String {
        formatter.timeZone = TimeZone.current
        return formatter.string(from: date)
    }

    static var today: String { key() }

    static let german = Locale(identifier: "de_DE")

    static func pretty(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.abbreviated).year().locale(german))
    }
}

struct XPState {
    let levels: Int
    let rawTotal: Int

    var cap: Int { levels * 100 }
    var total: Int { min(cap, rawTotal) }
    var maxed: Bool { total >= cap }
    var level: Int { min(levels, total / 100) }
    var xp: Int { maxed ? 100 : total - level * 100 }
    var frac: Double { cap > 0 ? Double(total) / Double(cap) : 0 }
}

func stagePhoto(_ photos: [String], level: Int, levels: Int) -> String? {
    guard !photos.isEmpty else { return nil }
    guard levels > 0 else { return photos[0] }
    let i = Int(Double(level) / Double(levels) * Double(photos.count))
    return photos[max(0, min(photos.count - 1, i))]
}

func startOfToday() -> Date { Calendar.current.startOfDay(for: Date()) }
func inDays(_ n: Int) -> Date { Calendar.current.date(byAdding: .day, value: n, to: startOfToday()) ?? Date() }

struct Hobby: Codable, Identifiable, Hashable {
    var id: String = UUID().uuidString
    var name: String = ""
    var task: String = ""
    var levels: Int = 3
    var from: Date = startOfToday()
    var to: Date = inDays(89)
    var goals: String = ""
    var photos: [String] = []
    var done: [String] = []
    var created: Date = Date()

    var days: Int {
        let cal = Calendar.current
        let d = cal.dateComponents([.day], from: cal.startOfDay(for: from), to: cal.startOfDay(for: to)).day ?? 0
        return max(1, d + 1)
    }

    var xpPerDay: Int {
        max(1, Int((Double(max(1, levels) * 100) / Double(days)).rounded(.up)))
    }

    var progress: XPState { XPState(levels: max(1, levels), rawTotal: done.count * xpPerDay) }

    var doneToday: Bool { done.contains(Day.today) }

    var goalList: [String] {
        goals.split(separator: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    var currentPhoto: String? { stagePhoto(photos, level: progress.level, levels: max(1, levels)) }

    var levelText: String {
        let p = progress
        return p.maxed ? "ZIEL ERREICHT" : "LVL \(p.level) / \(levels)"
    }

    mutating func toggleToday() {
        let t = Day.today
        if let i = done.firstIndex(of: t) { done.remove(at: i) } else { done.append(t) }
    }
}

struct Profile: Codable, Hashable {
    var levels: Int = 3
    var from: Date = startOfToday()
    var to: Date = inDays(364)
    var photos: [String] = []
}

struct Overall {
    let frac: Double
    let level: Int
    let pct: Int
    let levels: Int
}

struct AppData: Codable {
    var profile: Profile? = nil
    var hobbies: [Hobby] = []
    var reminderOn: Bool = false
    var reminderMinutes: Int = 19 * 60

    static func load() -> AppData {
        guard let d = try? Data(contentsOf: Shared.dataURL),
              let v = try? JSONDecoder().decode(AppData.self, from: d) else { return AppData() }
        return v
    }

    func save() {
        if let d = try? JSONEncoder().encode(self) {
            try? d.write(to: Shared.dataURL, options: .atomic)
        }
    }

    var overall: Overall {
        let t = hobbies.reduce(0) { $0 + $1.progress.total }
        let m = hobbies.reduce(0) { $0 + $1.progress.cap }
        let frac = m > 0 ? Double(t) / Double(m) : 0
        let L = max(1, profile?.levels ?? 1)
        let f = frac * Double(L)
        let level = min(L, Int(f + 1e-9))
        let pct = level >= L ? 100 : Int(((f - Double(level)) * 100).rounded())
        return Overall(frac: frac, level: level, pct: pct, levels: L)
    }

    var doneTodayCount: Int { hobbies.filter { $0.doneToday }.count }

    static var sample: AppData {
        var a = Hobby(); a.name = "Boxen"; a.levels = 3
        a.done = (0..<4).map { Day.key(Calendar.current.date(byAdding: .day, value: -$0 - 1, to: Date()) ?? Date()) }
        a.from = Calendar.current.date(byAdding: .day, value: -10, to: Date()) ?? Date()
        a.to = Calendar.current.date(byAdding: .day, value: 10, to: Date()) ?? Date()
        var b = Hobby(); b.name = "Lesen"; b.levels = 5; b.done = [Day.today]
        var c = Hobby(); c.name = "Zeichnen"; c.levels = 2
        var d = AppData()
        d.hobbies = [a, b, c]
        d.profile = Profile()
        return d
    }
}
