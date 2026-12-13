import WidgetKit
import SwiftUI
import AppIntents

struct Entry: TimelineEntry {
    let date: Date
    let data: AppData
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry {
        Entry(date: Date(), data: .sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        let d = AppData.load()
        completion(Entry(date: Date(), data: context.isPreview && d.hobbies.isEmpty ? .sample : d))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let cal = Calendar.current
        // Refresh right after midnight so the ticks reset for the new day.
        let tomorrow = cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: Date())) ?? Date().addingTimeInterval(3600)
        completion(Timeline(entries: [Entry(date: Date(), data: AppData.load())], policy: .after(tomorrow.addingTimeInterval(60))))
    }
}

struct WidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: Entry

    private var hobbies: [Hobby] { entry.data.hobbies.sorted { $0.created < $1.created } }

    var body: some View {
        Group {
            if hobbies.isEmpty {
                empty
            } else {
                switch family {
                case .systemSmall: small
                case .systemLarge: list(max: 6)
                case .accessoryCircular: circular
                case .accessoryRectangular: rectangular
                default: list(max: 3)
                }
            }
        }
        .containerBackground(for: .widget) { Color.white }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("THE PERFECT APP").font(.head(18)).foregroundStyle(Color.pInk)
            Text("Leg in der App dein erstes Hobby an.").font(.system(size: 12)).foregroundStyle(Color.pMut)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("HEUTE").font(.head(20)).foregroundStyle(Color.pInk)
            Spacer()
            Text("\(entry.data.doneTodayCount) / \(hobbies.count) erledigt")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Color.pMut)
        }
    }

    // Small: overall level ring.
    private var small: some View {
        let ov = entry.data.overall
        let p = entry.data.profile
        let photo = p.flatMap { stagePhoto($0.photos, level: ov.level, levels: $0.levels) }
        return VStack(spacing: 6) {
            ZStack {
                Ring(pct: ov.pct, width: 8)
                Avatar(photo: photo, size: 70, line: 1.5, maxPixel: 160)
            }
            .frame(width: 96, height: 96)
            HStack(spacing: 6) {
                Text("LVL \(ov.level)").font(.head(18))
                Text("\(ov.pct)%").font(.head(18)).foregroundStyle(Color.pRed)
            }
            .foregroundStyle(Color.pInk)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // Medium / large: hobbies with bar and a check button.
    private func list(max: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            header
            ForEach(hobbies.prefix(max)) { h in
                let p = h.progress
                HStack(spacing: 10) {
                    Avatar(photo: h.currentPhoto, size: 34, line: 1.5, maxPixel: 100)
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(h.name.uppercased()).font(.head(15)).lineLimit(1)
                            Spacer(minLength: 4)
                            Text(h.levelText).font(.system(size: 9, weight: .bold))
                                .foregroundStyle(p.maxed ? Color.pRed : Color.pInk)
                        }
                        .foregroundStyle(Color.pInk)
                        XPBar(xp: p.xp, height: 9, labels: false)
                    }
                    Button(intent: ToggleTaskIntent(hobbyID: h.id)) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundStyle(h.doneToday ? Color.white : Color.clear)
                            .frame(width: 26, height: 26)
                            .background(h.doneToday ? Color.pRed : Color.white)
                            .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                }
            }
            Spacer(minLength: 0)
        }
    }

    // Lock screen.
    private var circular: some View {
        let ov = entry.data.overall
        return Gauge(value: Double(ov.pct), in: 0...100) {
            Text("LVL")
        } currentValueLabel: {
            Text("\(ov.level)")
        }
        .gaugeStyle(.accessoryCircularCapacity)
    }

    private var rectangular: some View {
        let open = hobbies.filter { !$0.doneToday }.map { $0.name }
        return VStack(alignment: .leading, spacing: 1) {
            Text("Heute \(entry.data.doneTodayCount)/\(hobbies.count) erledigt").font(.system(size: 14, weight: .bold))
            Text(open.isEmpty ? "Alles geschafft." : "Offen: " + open.joined(separator: ", "))
                .font(.system(size: 12))
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PerfectWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "PerfectWidget", provider: Provider()) { entry in
            WidgetView(entry: entry)
        }
        .configurationDisplayName("The Perfect App")
        .description("Deine Hobbys, XP und die Aufgaben von heute. Direkt im Widget abhaken.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryCircular, .accessoryRectangular])
    }
}

@main
struct PerfectWidgetBundle: WidgetBundle {
    var body: some Widget {
        PerfectWidget()
    }
}
