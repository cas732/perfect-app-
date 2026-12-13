import SwiftUI

extension Color {
    /// The red of the LIFEMAXXING thumbnail.
    static let pRed = Color(red: 233 / 255, green: 35 / 255, blue: 50 / 255)
    static let pInk = Color(white: 0.04)
    static let pOff = Color(white: 0.89)   // unfilled bar
    static let pNav = Color(white: 0.815)  // menu bar, a bit darker
    static let pAct = Color(white: 0.68)   // active tab circle
    static let pMut = Color(white: 0.42)
}

extension Font {
    /// Heavy condensed poster type.
    static func head(_ size: CGFloat) -> Font {
        .system(size: size, weight: .black).width(.condensed)
    }
}

struct Avatar: View {
    var photo: String?
    var size: CGFloat
    var line: CGFloat = 2
    var maxPixel: CGFloat = 500

    var body: some View {
        ZStack {
            Circle().fill(Color(white: 0.95))
            if let img = Photos.image(photo, maxPixel: maxPixel) {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .grayscale(1)
                    .contrast(1.08)
            } else {
                Image(systemName: "person")
                    .font(.system(size: size * 0.4, weight: .light))
                    .foregroundStyle(Color.pInk)
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(Circle().stroke(Color.pInk, lineWidth: line))
    }
}

struct XPBar: View {
    var xp: Int
    var height: CGFloat = 20
    var labels: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            GeometryReader { g in
                let w = g.size.width * CGFloat(xp) / 100
                ZStack(alignment: .leading) {
                    Rectangle().fill(Color.pOff)
                    Rectangle().fill(Color.pRed).frame(width: w)
                    if xp > 0 && xp < 100 {
                        Rectangle().fill(Color.pInk).frame(width: 2).offset(x: max(0, w - 1))
                    }
                }
            }
            .frame(height: height)
            .overlay(Rectangle().stroke(Color.pInk, lineWidth: 2))

            if labels {
                ZStack(alignment: .leading) {
                    HStack {
                        Text("0xp")
                        Spacer()
                        Text("100xp")
                    }
                    GeometryReader { g in
                        if xp > 12 && xp < 82 {
                            Text("\(xp)xp")
                                .fixedSize()
                                .position(x: g.size.width * CGFloat(xp) / 100, y: 7)
                        }
                    }
                }
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Color.pInk)
                .frame(height: 14)
            }
        }
    }
}

struct Ring: View {
    var pct: Int
    var width: CGFloat

    var body: some View {
        ZStack {
            Circle().stroke(Color.pOff, lineWidth: width)
            Circle()
                .trim(from: 0, to: CGFloat(pct) / 100)
                .stroke(Color.pRed, style: StrokeStyle(lineWidth: width))
                .rotationEffect(.degrees(-90))
            Circle().inset(by: -width / 2).stroke(Color.pInk, lineWidth: 1.5)
            Circle().inset(by: width / 2).stroke(Color.pInk, lineWidth: 1.5)
        }
    }
}
