import SwiftUI

struct DetailView: View {
    let id: String
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var toast: String?
    @State private var toastRed = false

    var body: some View {
        Group {
            if let h = store.hobby(id) {
                content(h)
            } else {
                Text("Dieses Hobby gibt es nicht mehr.").foregroundStyle(Color.pMut)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .overlay(alignment: .bottom) {
            if let toast { Toast(text: toast, red: toastRed) }
        }
    }

    private func content(_ h: Hobby) -> some View {
        let p = h.progress
        let on = h.doneToday
        let photo = h.currentPhoto
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                BackButton(title: "Start") { dismiss() }

                VStack(spacing: 12) {
                    Avatar(photo: photo, size: 210, line: 3, maxPixel: 700)
                    if let photo, let i = h.photos.firstIndex(of: photo) {
                        Text("STUFE \(i + 1) VON \(h.photos.count)")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Color.pMut)
                    }
                    PageTitle(text: h.name, size: 52)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)

                HStack {
                    Text(h.levelText)
                    Spacer()
                    Text("\(p.total) / \(p.cap) XP gesamt")
                }
                .font(.system(size: 13, weight: .bold))
                .padding(.bottom, 6)
                XPBar(xp: p.xp)

                // Daily task: bar fills red, black check appears.
                Button {
                    let msg = withAnimation(.easeOut(duration: 0.45)) { store.toggle(h.id) }
                    if let msg { show(msg, red: msg.contains("erreicht")) }
                } label: {
                    HStack(spacing: 0) {
                        ZStack(alignment: .leading) {
                            Color.pOff
                            Color.pRed.scaleEffect(x: on ? 1 : 0.001, anchor: .leading)
                            Text(h.task.isEmpty ? "Heutige Aufgabe" : h.task)
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(on ? Color.white : Color.pInk)
                                .padding(.horizontal, 16)
                        }
                        Rectangle().fill(Color.pInk).frame(width: 2)
                        ZStack {
                            Color.white
                            Image(systemName: "checkmark")
                                .font(.system(size: 26, weight: .heavy))
                                .foregroundStyle(Color.pInk)
                                .opacity(on ? 1 : 0)
                                .scaleEffect(on ? 1 : 0.4)
                        }
                        .frame(width: 64)
                    }
                    .frame(height: 64)
                    .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
                }
                .buttonStyle(.plain)
                .sensoryFeedback(.success, trigger: on)
                .padding(.top, 20)

                Text(on ? "Erledigt, +\(h.xpPerDay) XP. Nochmal tippen zum Rückgängigmachen." : "Abhaken bringt +\(h.xpPerDay) XP.")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.pMut)
                    .padding(.top, 6)

                HStack(spacing: 12) {
                    InfoBox(label: "Von", value: Day.pretty(h.from))
                    InfoBox(label: "Bis", value: Day.pretty(h.to))
                }
                .padding(.vertical, 18)

                VStack(alignment: .leading, spacing: 0) {
                    Label12(text: "Ziele").padding(.bottom, 4)
                    if h.goalList.isEmpty {
                        Text("Keine Ziele eingetragen.").foregroundStyle(Color.pMut).padding(.vertical, 6)
                    }
                    ForEach(Array(h.goalList.enumerated()), id: \.offset) { item in
                        GoalLine(text: item.element)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))

                Text("Bearbeiten geht über das Plus-Menü.")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.pMut)
                    .padding(.top, 12)
            }
            .padding(18)
        }
    }

    private func show(_ text: String, red: Bool) {
        toastRed = red
        withAnimation { toast = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation { toast = nil }
        }
    }
}

struct InfoBox: View {
    var label: String
    var value: String
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label12(text: label)
            Text(value).font(.system(size: 17, weight: .bold)).foregroundStyle(Color.pInk)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
    }
}

struct GoalLine: View {
    var text: String
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Circle().fill(Color.pInk).frame(width: 7, height: 7).offset(y: -2)
            Text(text).foregroundStyle(Color.pInk)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 7)
    }
}
