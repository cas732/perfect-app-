import SwiftUI
import PhotosUI

/// "Menü 2": create or edit a hobby, or set up the overall role model.
struct EditView: View {
    enum Kind { case hobby, profile }

    private enum DateField: String, Identifiable {
        case from, to
        var id: String { rawValue }
    }

    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    @State private var h: Hobby
    let isNew: Bool
    let kind: Kind

    @State private var picks: [PhotosPickerItem] = []
    @State private var loading = false
    @State private var dateField: DateField?
    @State private var confirmDelete = false
    @State private var nameMissing = false

    init(hobby: Hobby, isNew: Bool, kind: Kind = .hobby) {
        _h = State(initialValue: hobby)
        self.isNew = isNew
        self.kind = kind
    }

    private var isProfile: Bool { kind == .profile }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    BackButton { dismiss() }
                    PageTitle(text: isProfile ? "Dein Vorbild" : (isNew ? "Neues Hobby" : "Bearbeiten"), size: 44)
                        .padding(.bottom, 16)

                    Label12(text: isProfile ? "Evolutionsstufen" : "Evolutionsstufen deines Vorbilds")
                    photoStrip
                    Text("Erstes Foto = Anfang, letztes = Ziel. Reihenfolge wie ausgewählt.")
                        .font(.system(size: 13)).foregroundStyle(Color.pMut)

                    if !isProfile {
                        field("Hobby") {
                            TextField("z. B. Boxen", text: $h.name)
                                .font(.system(size: 18, weight: .bold))
                        }
                        if nameMissing {
                            Text("Gib dem Hobby einen Namen.").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.pRed)
                        }
                        field("Tägliche Aufgabe") {
                            TextField("z. B. 45 Min. Training", text: $h.task)
                                .font(.system(size: 17))
                        }
                    }

                    levelBox.padding(.top, 18)

                    Label12(text: "Zeitraum").padding(.top, 18)
                    HStack(spacing: 12) {
                        dateButton("Von", h.from) { dateField = .from }
                        dateButton("Bis", h.to) { dateField = .to }
                    }
                    .padding(.top, 6)

                    if !isProfile {
                        Text("\(h.days) Tage · jeden Tag abhaken = +\(h.xpPerDay) XP · Ziel: \(h.levels * 100) XP")
                            .font(.system(size: 13)).foregroundStyle(Color.pMut)
                            .padding(.top, 6)

                        Label12(text: "Ziele").padding(.top, 18)
                        NavigationLink {
                            GoalsView(text: $h.goals)
                        } label: {
                            VStack(alignment: .leading, spacing: 0) {
                                if h.goalList.isEmpty {
                                    Text("Tippen, um deine Ziele aufzuschreiben …").foregroundStyle(Color.pMut)
                                }
                                ForEach(Array(h.goalList.enumerated()), id: \.offset) { item in
                                    GoalLine(text: item.element)
                                }
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity, minHeight: 110, alignment: .topLeading)
                            .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 6)
                    }

                    VStack(spacing: 10) {
                        Button("Speichern", action: save).buttonStyle(RedButton())
                        if !isNew && !isProfile {
                            Button("Hobby löschen") { confirmDelete = true }
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(Color.pRed)
                                .frame(minHeight: 44)
                        }
                    }
                    .padding(.top, 26)
                }
                .padding(18)
            }
            .scrollDismissesKeyboard(.interactively)
            .toolbar(.hidden, for: .navigationBar)
            .background(Color.white)
        }
        .onChange(of: picks) { _, items in
            guard !items.isEmpty else { return }
            loading = true
            Task { @MainActor in
                for item in items {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let name = Photos.save(data) {
                        h.photos.append(name)
                    }
                }
                picks = []
                loading = false
            }
        }
        .sheet(item: $dateField) { f in
            VStack(spacing: 14) {
                PageTitle(text: f == .from ? "Von" : "Bis", size: 30)
                    .frame(maxWidth: .infinity, alignment: .leading)
                DatePicker("", selection: f == .from ? $h.from : $h.to, displayedComponents: .date)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .environment(\.locale, Day.german)
                    .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
                Button("Übernehmen") {
                    if h.to < h.from {
                        if f == .from { h.to = h.from } else { h.from = h.to }
                    }
                    dateField = nil
                }
                .buttonStyle(RedButton())
            }
            .padding(18)
            .presentationDetents([.height(400)])
        }
        .confirmationDialog("„\(h.name)“ löschen? Alle XP dieses Hobbys gehen verloren.", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Löschen", role: .destructive) {
                store.delete(h.id)
                dismiss()
            }
        }
    }

    // MARK: pieces

    private var photoStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 12) {
                ForEach(h.photos, id: \.self) { p in
                    let i = h.photos.firstIndex(of: p) ?? 0
                    VStack(spacing: 4) {
                        Avatar(photo: p, size: 84, maxPixel: 260)
                            .overlay(alignment: .topTrailing) {
                                Button {
                                    h.photos.removeAll { $0 == p }
                                } label: {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 11, weight: .heavy))
                                        .foregroundStyle(Color.pInk)
                                        .frame(width: 26, height: 26)
                                        .background(Circle().fill(Color.white))
                                        .overlay(Circle().stroke(Color.pInk, lineWidth: 2))
                                }
                                .buttonStyle(.plain)
                                .offset(x: 4, y: -4)
                                .accessibilityLabel("Foto entfernen")
                            }
                        Text(stageLabel(i)).font(.system(size: 11, weight: .bold))
                    }
                }

                PhotosPicker(selection: $picks, maxSelectionCount: 12, matching: .images) {
                    VStack(spacing: 4) {
                        ZStack(alignment: .bottomTrailing) {
                            Circle().fill(Color.white)
                                .overlay(Circle().stroke(Color.pInk, lineWidth: 2))
                                .overlay(Image(systemName: "person").font(.system(size: 36, weight: .light)).foregroundStyle(Color.pInk))
                                .frame(width: 84, height: 84)
                            Image(systemName: "plus")
                                .font(.system(size: 13, weight: .heavy))
                                .foregroundStyle(Color.white)
                                .frame(width: 28, height: 28)
                                .background(Circle().fill(Color(white: 0.6)))
                                .overlay(Circle().stroke(Color.white, lineWidth: 2))
                        }
                        Text(loading ? "Lädt …" : (h.photos.isEmpty ? "Vorbild-Fotos" : "Weitere Stufe"))
                            .font(.system(size: 11, weight: .bold))
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 4)
        }
    }

    private func stageLabel(_ i: Int) -> String {
        let n = max(1, h.photos.count)
        let L = h.levels
        let a = Int((Double(i * L) / Double(n)).rounded(.up))
        let b = max(a, Int((Double((i + 1) * L) / Double(n)).rounded(.up)) - 1)
        return a == b ? "Lvl \(a)" : "Lvl \(a)–\(b)"
    }

    private var levelBox: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Label12(text: "Level")
                Spacer()
                Text("\(h.levels)").font(.head(32))
            }
            Slider(value: Binding(get: { Double(h.levels) }, set: { h.levels = Int($0.rounded()) }), in: 1...20, step: 1)
                .tint(Color.pRed)
            HStack {
                Text("1"); Spacer(); Text("10"); Spacer(); Text("20")
            }
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(Color.pMut)
        }
        .padding(14)
        .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
    }

    private func field<Content: View>(_ label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label12(text: label)
            content()
                .foregroundStyle(Color.pInk)
                .padding(.horizontal, 14)
                .frame(minHeight: 52)
                .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
        }
        .padding(.top, 18)
    }

    private func dateButton(_ label: String, _ date: Date, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 2) {
                Label12(text: label)
                Text(Day.pretty(date)).font(.system(size: 17, weight: .bold)).foregroundStyle(Color.pInk)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func save() {
        if isProfile {
            var p = Profile()
            p.levels = h.levels
            p.from = h.from
            p.to = h.to
            p.photos = h.photos
            store.saveProfile(p)
            dismiss()
            return
        }
        h.name = h.name.trimmingCharacters(in: .whitespaces)
        h.task = h.task.trimmingCharacters(in: .whitespaces)
        guard !h.name.isEmpty else {
            nameMissing = true
            return
        }
        store.upsert(h)
        dismiss()
    }
}

struct GoalsView: View {
    @Binding var text: String
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            BackButton { dismiss() }
            PageTitle(text: "Ziele", size: 44)
            Text("Ein Ziel pro Zeile.").font(.system(size: 14)).foregroundStyle(Color.pMut)
            TextEditor(text: $text)
                .focused($focused)
                .font(.system(size: 17))
                .scrollContentBackground(.hidden)
                .padding(10)
                .frame(maxHeight: .infinity)
                .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
            Button("Fertig") { dismiss() }.buttonStyle(RedButton())
        }
        .padding(18)
        .toolbar(.hidden, for: .navigationBar)
        .background(Color.white)
        .onAppear { focused = true }
    }
}
