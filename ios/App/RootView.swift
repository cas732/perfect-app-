import SwiftUI

enum Tab: Hashable {
    case trophy, home, plus, person
}

struct RootView: View {
    @State private var tab: Tab = .home

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch tab {
                case .trophy: NavigationStack { TrophyView() }
                case .home: NavigationStack { HomeView() }
                case .plus: NavigationStack { PlusView() }
                case .person: NavigationStack { PersonView() }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            NavBar(tab: $tab)
        }
        .background(Color.white)
        .ignoresSafeArea(.keyboard)
    }
}

private struct NavItem: Identifiable {
    let tab: Tab
    let icon: String
    let label: String
    var id: Tab { tab }
}

struct NavBar: View {
    @Binding var tab: Tab

    private let items = [
        NavItem(tab: .trophy, icon: "trophy", label: "Trophäen"),
        NavItem(tab: .home, icon: "house", label: "Start"),
        NavItem(tab: .plus, icon: "plus.circle", label: "Hobbys"),
        NavItem(tab: .person, icon: "person", label: "Gesamtfortschritt")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items) { item in
                Button {
                    tab = item.tab
                } label: {
                    Image(systemName: item.icon)
                        .font(.system(size: 22, weight: .regular))
                        .foregroundStyle(Color.pInk)
                        .frame(width: 54, height: 54)
                        .background(Circle().fill(tab == item.tab ? Color.pAct : Color.clear))
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.label)
            }
        }
        .padding(.vertical, 8)
        .background(Color.pNav.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Color.pInk).frame(height: 2) }
    }
}

// MARK: - Shared bits

struct PageTitle: View {
    var text: String
    var size: CGFloat = 48
    var body: some View {
        Text(text.uppercased())
            .font(.head(size))
            .foregroundStyle(Color.pInk)
            .lineLimit(2)
            .minimumScaleFactor(0.6)
    }
}

struct Label12: View {
    var text: String
    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 12, weight: .bold))
            .foregroundStyle(Color.pInk)
    }
}

struct RedButton: ButtonStyle {
    var white = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .bold))
            .foregroundStyle(white ? Color.pInk : Color.white)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(white ? Color.white : Color.pRed)
            .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

struct BackButton: View {
    var title: String = "Zurück"
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: "chevron.left.circle")
                    .font(.system(size: 24, weight: .regular))
                Text(title).font(.system(size: 16, weight: .bold))
            }
            .foregroundStyle(Color.pInk)
            .frame(minHeight: 44)
        }
        .buttonStyle(.plain)
    }
}

struct Toast: View {
    var text: String
    var red: Bool
    var body: some View {
        Text(text)
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(red ? Color.pRed : Color.pInk)
            .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
            .padding(.bottom, 16)
            .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}

struct EmptyBox: View {
    var text: String
    var action: () -> Void
    var body: some View {
        VStack(spacing: 14) {
            Text(text)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.pMut)
            Button(action: action) {
                Label("Hobby anlegen", systemImage: "plus")
            }
            .buttonStyle(RedButton())
            .frame(maxWidth: 220)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .overlay(Rectangle().stroke(Color(white: 0.73), style: StrokeStyle(lineWidth: 2, dash: [6, 5])))
    }
}
