import SwiftUI

struct TrophyView: View {
    @EnvironmentObject var store: Store
    @State private var draft: Hobby?

    private var week: [Date] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let back = (cal.component(.weekday, from: today) + 5) % 7  // Monday = 0
        let monday = cal.date(byAdding: .day, value: -back, to: today) ?? today
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: monday) }
    }

    private var streak: Int {
        let all = Set(store.hobbies.flatMap { $0.done })
        let cal = Calendar.current
        var day = Date()
        if !all.contains(Day.key(day)) { day = cal.date(byAdding: .day, value: -1, to: day) ?? day }
        var n = 0
        while all.contains(Day.key(day)) {
            n += 1
            day = cal.date(byAdding: .day, value: -1, to: day) ?? day
        }
        return n
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: "Trophäen").padding(.bottom, 20)

                if store.hobbies.isEmpty {
                    EmptyBox(text: "Sobald du Hobbys hast, siehst du hier deine Stufen.") { draft = Hobby() }
                } else {
                    cards
                    weekSection
                    levelsSection
                }
            }
            .padding(18)
        }
        .navigationDestination(for: String.self) { DetailView(id: $0) }
        .toolbar(.hidden, for: .navigationBar)
        .fullScreenCover(item: $draft) { EditView(hobby: $0, isNew: true).environmentObject(store) }
    }

    private var cards: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            ForEach(store.hobbies) { h in
                let p = h.progress
                NavigationLink(value: h.id) {
                    VStack(spacing: 8) {
                        Avatar(photo: h.currentPhoto, size: 88, maxPixel: 260)
                        Text("\(p.maxed ? 100 : p.xp)%")
                            .font(.head(48))
                            .foregroundStyle(Color.white)
                        Text(p.maxed ? "Ziel erreicht" : "bis Level \(p.level + 1)")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.white)
                        Text(h.name.uppercased())
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Color.pInk)
                            .lineLimit(1)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.white)
                            .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity)
                    .background(Color.pRed)
                    .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var weekSection: some View {
        let days = week
        let keys = days.map { Day.key($0) }
        let today = Day.today
        var count = 0
        var xp = 0
        for h in store.hobbies {
            for k in keys where h.done.contains(k) {
                count += 1
                xp += h.xpPerDay
            }
        }
        let first = days.first.map { $0.formatted(.dateTime.day().month(.abbreviated).locale(Day.german)) } ?? ""
        let last = days.last.map { Day.pretty($0) } ?? ""

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("DIESE WOCHE").font(.head(30))
                Spacer()
                Text("\(first) – \(last)").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.pMut)
            }
            .padding(.top, 34)

            HStack(spacing: 0) {
                Stat(value: "\(count)", label: "Aufgaben erledigt")
                Rectangle().fill(Color.pInk).frame(width: 2)
                Stat(value: "\(xp)", label: "XP gesammelt")
                Rectangle().fill(Color.pInk).frame(width: 2)
                Stat(value: "\(streak)", label: "Tage Serie")
            }
            .fixedSize(horizontal: false, vertical: true)
            .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))

            VStack(spacing: 0) {
                HStack(spacing: 5) {
                    Spacer()
                    ForEach(["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"], id: \.self) { d in
                        Text(d).font(.system(size: 11, weight: .bold)).foregroundStyle(Color.pMut).frame(width: 26)
                    }
                }
                .padding(10)
                ForEach(store.hobbies) { h in
                    HStack(spacing: 5) {
                        Text(h.name).font(.system(size: 14, weight: .bold)).lineLimit(1)
                        Spacer(minLength: 4)
                        ForEach(keys, id: \.self) { k in
                            let done = h.done.contains(k)
                            let future = k > today
                            Rectangle()
                                .fill(done ? Color.pRed : (future ? Color.white : Color.pOff))
                                .frame(width: 26, height: 26)
                                .overlay(Rectangle().stroke(future ? Color(white: 0.73) : Color.pInk, lineWidth: 2))
                                .overlay(Rectangle().stroke(Color.pRed, lineWidth: 2).padding(-4).opacity(k == today ? 1 : 0))
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .overlay(alignment: .top) { Rectangle().fill(Color(white: 0.9)).frame(height: 1) }
                }
            }
            .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
        }
    }

    private var levelsSection: some View {
        let ov = store.data.overall
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("ALLE LEVEL").font(.head(30))
                Spacer()
                Text("\(Int((ov.frac * 100).rounded()))% vom Gesamtziel")
                    .font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.pMut)
            }
            .padding(.top, 34)
            VStack(spacing: 0) {
                ForEach(store.hobbies) { h in
                    let p = h.progress
                    LevelLine(left: h.name, right: p.maxed ? "Ziel erreicht" : "Level \(p.level) / \(h.levels)")
                }
                if store.data.profile != nil {
                    LevelLine(left: "Gesamt", right: "Level \(ov.level) / \(ov.levels)").background(Color.pOff)
                }
            }
            .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
        }
    }
}

struct Stat: View {
    var value: String
    var label: String
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(.head(36)).foregroundStyle(Color.pInk)
            Text(label).font(.system(size: 12, weight: .semibold)).foregroundStyle(Color.pMut)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct LevelLine: View {
    var left: String
    var right: String
    var body: some View {
        HStack {
            Text(left)
            Spacer()
            Text(right)
        }
        .font(.system(size: 15, weight: .semibold))
        .padding(.horizontal, 12)
        .padding(.vertical, 11)
        .overlay(alignment: .bottom) { Rectangle().fill(Color(white: 0.9)).frame(height: 1) }
    }
}
