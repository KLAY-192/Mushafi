import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                MushafiTheme.paper.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 22) {
                        header
                        NavigationLink {
                            PrayerTimesView()
                        } label: {
                            featureCard(
                                title: "مواقيت الصلاة",
                                subtitle: "اعرف أوقات الصلاة حسب موقعك",
                                symbol: "clock",
                                tint: MushafiTheme.forest
                            )
                        }
                        NavigationLink {
                            QuranReaderView()
                        } label: {
                            featureCard(
                                title: "قراءة القرآن",
                                subtitle: "مصحف المدينة والنص العثماني",
                                symbol: "book.closed",
                                tint: Color(red: 0.35, green: 0.39, blue: 0.25)
                            )
                        }
                        featureCard(
                            title: "القبلة",
                            subtitle: "تحديد اتجاه القبلة — قريبًا",
                            symbol: "location.north.circle",
                            tint: .secondary
                        )
                        featureCard(
                            title: "العلامات المرجعية",
                            subtitle: "احفظ مواضع القراءة — قريبًا",
                            symbol: "bookmark",
                            tint: .secondary
                        )
                        Text("مصحفي • رفيقك للقراءة والعبادة")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .padding(.top, 8)
                    }
                    .padding(20)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .environment(\.layoutDirection, .rightToLeft)
    }

    private var header: some View {
        VStack(spacing: 10) {
            Image(systemName: "book.closed.fill")
                .font(.system(size: 34))
                .foregroundStyle(MushafiTheme.gold)
            Text("مصحفي")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text("القرآن الكريم ومواقيت الصلاة")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.82))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 34)
        .background(
            LinearGradient(
                colors: [MushafiTheme.forest, Color(red: 35 / 255, green: 87 / 255, blue: 68 / 255)],
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            ),
            in: RoundedRectangle(cornerRadius: 28)
        )
    }

    private func featureCard(title: String, subtitle: String, symbol: String, tint: Color) -> some View {
        HStack(spacing: 15) {
            Image(systemName: symbol)
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 52, height: 52)
                .background(tint.opacity(0.10), in: RoundedRectangle(cornerRadius: 16))
            VStack(alignment: .trailing, spacing: 5) {
                Text(title).font(.headline).foregroundStyle(.primary)
                Text(subtitle).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.left")
                .font(.caption.weight(.bold))
                .foregroundStyle(.tertiary)
        }
        .padding(16)
        .background(.white, in: RoundedRectangle(cornerRadius: 20))
    }
}
