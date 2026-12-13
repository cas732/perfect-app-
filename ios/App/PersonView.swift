import SwiftUI

struct PersonView: View {
    @EnvironmentObject var store: Store
    @State private var editing: Hobby?
    @State private var reminderTime = Date()

    var body: some View {
        let ov = store.data.overall
        let profile = store.data.profile
        ScrollView {
            VStack(spacing: 0) {
                PageTitle(text: "Level \(profile == nil ? 0 : ov.level)", size: 52)

                Button {
                    var d = Hobby()
                    if let p = profile {
                        d.levels = p.levels
                        d.from = p.from
                        d.to = p.to
                        d.photos = p.photos
                    } else {
                        d.to = Calendar.current.date(byAdding: .day, value: 364, to: d.from) ?? d.to
                    }
                    editing = d
                } label: {
                    ZStack {
                        Ring(pct: profile == nil ? 0 : ov.pct, width: 18)
                        if let p = profile {
                            Avatar(photo: stagePhoto(p.photos, level: ov.level, levels: p.levels), size: 214, line: 3, maxPixel: 700)
                        } else {
                            Circle().fill(Color.white)
                                .overlay(Circle().stroke(Color.pInk, lineWidth: 2))
                                .overlay(Image(systemName: "plus").font(.system(size: 54, weight: .light)).foregroundStyle(Color.pInk))
                                .frame(width: 214, height: 214)
                        }
                    }
                    .frame(width: 280, height: 280)
                    .animation(.easeOut(duration: 0.8), value: ov.pct)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(profile == nil ? "Vorbild einrichten" : "Vorbild bearbeiten")
                .padding(.vertical, 22)

                Text("\(profile == nil ? 0 : ov.pct)%").font(.head(66))
                Text(caption(ov, profile))
                    .font(.system(size: 14))
                    .foregroundStyle(Color.pMut)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)

                if profile != nil {
                    HStack(spacing: 0) {
                        Stat(value: "\(store.hobbies.count)", label: "Hobbys")
                        Rectangle().fill(Color.pInk).frame(width: 2)
                        Stat(value: "\(store.hobbies.reduce(0) { $0 + $1.progress.total })", label: "XP gesamt")
                        Rectangle().fill(Color.pInk).frame(width: 2)
                        Stat(value: "\(Int((ov.frac * 100).rounded()))%", label: "vom Gesamtziel")
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
                    .padding(.top, 26)
                }

                reminderBox.padding(.top, 26)
            }
            .padding(18)
        }
        .toolbar(.hidden, for: .navigationBar)
        .fullScreenCover(item: $editing) { EditView(hobby: $0, isNew: store.data.profile == nil, kind: .profile).environmentObject(store) }
        .onAppear {
            let m = store.data.reminderMinutes
            reminderTime = Calendar.current.date(bySettingHour: m / 60, minute: m % 60, second: 0, of: Date()) ?? Date()
        }
    }

    private func caption(_ ov: Overall, _ p: Profile?) -> String {
        guard let p else { return "Tippe aufs Plus und richte dein Gesamt-Vorbild ein." }
        let head = ov.level >= ov.levels ? "Gesamtziel erreicht." : "bis Level \(ov.level + 1) von \(ov.levels)"
        return head + " · Ziel bis " + Day.pretty(p.to)
    }

    private var minutes: Int {
        let c = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
        return (c.hour ?? 19) * 60 + (c.minute ?? 0)
    }

    private var reminderBox: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle(isOn: Binding(
                get: { store.data.reminderOn },
                set: { on in Task { await store.setReminder(on: on, minutes: minutes) } }
            )) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Tägliche Erinnerung").font(.system(size: 16, weight: .bold))
                    Text("Nur wenn heute noch etwas offen ist.").font(.system(size: 13)).foregroundStyle(Color.pMut)
                }
            }
            .tint(Color.pRed)

            if store.data.reminderOn {
                DatePicker("Uhrzeit", selection: $reminderTime, displayedComponents: .hourAndMinute)
                    .font(.system(size: 15, weight: .semibold))
                    .environment(\.locale, Day.german)
                    .onChange(of: reminderTime) { _, _ in
                        Task { await store.setReminder(on: true, minutes: minutes) }
                    }
            }
        }
        .padding(14)
        .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
    }
}
