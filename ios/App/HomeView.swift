import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: Store
    @State private var draft: Hobby?

    private var dateLine: String {
        Date().formatted(.dateTime.weekday(.wide).day().month(.wide).locale(Day.german))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        PageTitle(text: "Heute")
                        Text(dateLine).font(.system(size: 14)).foregroundStyle(Color.pMut)
                    }
                    Spacer()
                    if !store.hobbies.isEmpty {
                        Text("\(store.data.doneTodayCount) / \(store.hobbies.count) erledigt")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.pMut)
                            .padding(.bottom, 4)
                    }
                }
                .padding(.bottom, 20)

                if store.hobbies.isEmpty {
                    EmptyBox(text: "Noch keine Hobbys. Leg dein erstes Ziel an und wähle dein Vorbild.") {
                        draft = Hobby()
                    }
                }

                ForEach(store.hobbies) { h in
                    HStack(spacing: 12) {
                        NavigationLink(value: h.id) {
                            HobbyRow(h: h)
                        }
                        .buttonStyle(.plain)

                        Button {
                            withAnimation(.spring(duration: 0.3)) { _ = store.toggle(h.id) }
                        } label: {
                            Image(systemName: "checkmark")
                                .font(.system(size: 13, weight: .heavy))
                                .foregroundStyle(h.doneToday ? Color.white : Color.clear)
                                .frame(width: 26, height: 26)
                                .background(h.doneToday ? Color.pInk : Color.white)
                                .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(h.doneToday ? "\(h.name) heute erledigt" : "\(h.name) abhaken")
                        .sensoryFeedback(.success, trigger: h.doneToday)
                    }
                    .padding(.vertical, 14)
                    .overlay(alignment: .bottom) { Rectangle().fill(Color(white: 0.93)).frame(height: 1) }
                }
            }
            .padding(18)
        }
        .navigationDestination(for: String.self) { DetailView(id: $0) }
        .toolbar(.hidden, for: .navigationBar)
        .fullScreenCover(item: $draft) { EditView(hobby: $0, isNew: true).environmentObject(store) }
    }
}

struct HobbyRow: View {
    var h: Hobby

    var body: some View {
        let p = h.progress
        HStack(spacing: 14) {
            Avatar(photo: h.currentPhoto, size: 64, maxPixel: 200)
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline) {
                    Text(h.name.uppercased())
                        .font(.head(24))
                        .foregroundStyle(Color.pInk)
                        .lineLimit(1)
                    Spacer(minLength: 6)
                    Text(h.levelText)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(p.maxed ? Color.pRed : Color.pInk)
                }
                XPBar(xp: p.xp)
            }
        }
        .contentShape(Rectangle())
    }
}
