import SwiftUI

struct PlusView: View {
    @EnvironmentObject var store: Store
    @State private var draft: Hobby?
    @State private var isNew = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                PageTitle(text: "Hobbys").padding(.bottom, 8)

                if store.hobbies.isEmpty {
                    Text("Tippe auf Plus, um dein erstes Hobby anzulegen.").foregroundStyle(Color.pMut)
                }

                ForEach(store.hobbies) { h in
                    Button {
                        isNew = false
                        draft = h
                    } label: {
                        HStack {
                            Text(h.name).font(.system(size: 18, weight: .bold)).foregroundStyle(Color.pInk)
                            Spacer()
                            Image(systemName: "pencil").foregroundStyle(Color.pInk)
                        }
                        .padding(.horizontal, 16)
                        .frame(minHeight: 58)
                        .background(Color.white)
                        .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    isNew = true
                    draft = Hobby()
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(Color.white)
                        .frame(width: 66, height: 66)
                        .background(Circle().fill(Color.pRed))
                        .overlay(Circle().stroke(Color.pInk, lineWidth: 2))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Neues Hobby")
                .frame(maxWidth: .infinity)
                .padding(.top, 14)
            }
            .padding(18)
        }
        .toolbar(.hidden, for: .navigationBar)
        .fullScreenCover(item: $draft) { EditView(hobby: $0, isNew: isNew).environmentObject(store) }
    }
}
