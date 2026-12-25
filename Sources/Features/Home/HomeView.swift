import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                MushafiTheme.paper.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 18) {
                        header
                        NavigationLink {
                            PrayerTimesView()
                        } label: {
                            featureCard(
                                title: "مواقيت الصلاة",
                                subtitle: "مواقيت مدينتك وتنبيهات الأذان",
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
                        NavigationLink {
                            AzkarView()
                        } label: {
                            featureCard(
                                title: "الأذكار",
                                subtitle: "أذكار الصباح والمساء وبعد الصلاة والنوم",
                                symbol: "hands.sparkles",
                                tint: Color(red: 0.68, green: 0.48, blue: 0.16)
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
        .task {
            let defaults = UserDefaults.standard
            guard defaults.bool(forKey: "mushafi.prayer.hasLocation") else { return }
            let latitude = defaults.double(forKey: "mushafi.prayer.latitude")
            let longitude = defaults.double(forKey: "mushafi.prayer.longitude")
            await PrayerNotificationManager.refreshIfAuthorized(latitude: latitude, longitude: longitude)
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            MushafiLogo(size: 104)
            Text("مصحفي")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text("القرآن الكريم • مواقيت الصلاة • الأذكار")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.86))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 26)
        .background(
            LinearGradient(
                colors: [MushafiTheme.forest, Color(red: 0.04, green: 0.20, blue: 0.14)],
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

private struct MushafiLogo: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.24)
                .fill(Color(red: 0.015, green: 0.16, blue: 0.10))
            RoundedRectangle(cornerRadius: size * 0.24)
                .stroke(MushafiTheme.gold, lineWidth: 2)
            Image(systemName: "moon.fill")
                .font(.system(size: size * 0.20, weight: .medium))
                .foregroundStyle(MushafiTheme.gold)
                .offset(y: -size * 0.22)
            Image(systemName: "book.closed.fill")
                .font(.system(size: size * 0.47, weight: .regular))
                .foregroundStyle(Color(red: 0.98, green: 0.91, blue: 0.72))
                .offset(y: size * 0.12)
            RoundedRectangle(cornerRadius: size * 0.20)
                .stroke(MushafiTheme.gold.opacity(0.8), lineWidth: 1)
                .padding(size * 0.09)
        }
        .frame(width: size, height: size)
        .accessibilityLabel("شعار مصحفي")
    }
}
