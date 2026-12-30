import SwiftUI

struct HomeView: View {
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            ZStack {
                MushafiTheme.background.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .trailing, spacing: 24) {
                        header
                        dailyVerse
                        LazyVGrid(columns: columns, spacing: 13) {
                            NavigationLink { QuranReaderView() } label: {
                                featureCard(title: "القرآن الكريم", subtitle: "تابع وردك اليومي", symbol: "book.closed.fill")
                            }
                            NavigationLink { PrayerTimesView() } label: {
                                featureCard(title: "مواقيت الصلاة", subtitle: "تنبيهات حسب مدينتك", symbol: "moon.stars.fill")
                            }
                            NavigationLink { AzkarView() } label: {
                                featureCard(title: "الأذكار", subtitle: "صباح • مساء • نوم", symbol: "hands.sparkles.fill")
                            }
                            NavigationLink { QiblaView() } label: {
                                featureCard(title: "القبلة", subtitle: "اتجاه الكعبة بالبوصلة", symbol: "location.north.circle.fill")
                            }
                            NavigationLink { NotificationsView() } label: {
                                featureCard(title: "الإشعارات", subtitle: "الأذكار والنصائح والاختبار", symbol: "bell.badge.fill")
                            }
                            NavigationLink { ReportProblemView() } label: {
                                featureCard(title: "الإبلاغ عن مشكلة", subtitle: "أرسل ملاحظاتك لفريق مصحفي", symbol: "exclamationmark.bubble.fill")
                            }
                        }
                        HStack {
                            Text("مصحفي • رفيق يومك")
                                .font(.footnote)
                                .foregroundStyle(MushafiTheme.muted)
                            Spacer()
                            Image(systemName: "sparkle")
                                .foregroundStyle(MushafiTheme.gold)
                        }
                        .padding(.top, 4)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 14)
                    .padding(.bottom, 28)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .tint(MushafiTheme.gold)
        .preferredColorScheme(.dark)
        .environment(\.layoutDirection, .rightToLeft)
        .task {
            let defaults = UserDefaults.standard
            if defaults.bool(forKey: "mushafi.prayer.hasLocation") {
                await PrayerNotificationManager.refreshIfAuthorized(
                    latitude: defaults.double(forKey: "mushafi.prayer.latitude"),
                    longitude: defaults.double(forKey: "mushafi.prayer.longitude")
                )
            }
            let azkarEnabled = defaults.bool(forKey: "mushafi.notifications.azkar")
            let tipsEnabled = defaults.bool(forKey: "mushafi.notifications.tips")
            if azkarEnabled || tipsEnabled {
                try? await PrayerNotificationManager.scheduleDailyReminders(
                    azkarEnabled: azkarEnabled,
                    tipsEnabled: tipsEnabled
                )
            }
        }
    }

    private var header: some View {
        HStack(spacing: 14) {
            Image("MushafiLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 112, height: 112)
                .accessibilityLabel("شعار مصحفي")
            VStack(alignment: .trailing, spacing: 5) {
                Text("مصحفي")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(MushafiTheme.goldLight)
                Text("سكينتك تبدأ بآية")
                    .font(.subheadline)
                    .foregroundStyle(MushafiTheme.muted)
            }
            Spacer()
            NavigationLink { NotificationsView() } label: {
                Image(systemName: "bell.badge")
                    .font(.system(size: 19, weight: .medium))
                    .foregroundStyle(MushafiTheme.gold)
                    .padding(12)
                    .background(MushafiTheme.surface, in: Circle())
            }
            .accessibilityLabel("الإشعارات")
        }
        .padding(.vertical, 14)
    }

    private var dailyVerse: some View {
        VStack(alignment: .trailing, spacing: 12) {
            HStack {
                Text("وِردك اليوم")
                    .font(.headline)
                    .foregroundStyle(MushafiTheme.goldLight)
                Spacer()
                Image(systemName: "sparkles")
                    .foregroundStyle(MushafiTheme.gold)
            }
            Text("﴿ وَهُوَ مَعَكُمْ أَيْنَ مَا كُنتُمْ ﴾")
                .font(.system(size: 23, weight: .medium, design: .serif))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .trailing)
            Text("الحديد • ٤")
                .font(.caption)
                .foregroundStyle(MushafiTheme.muted)
        }
        .padding(20)
        .background(
            LinearGradient(colors: [MushafiTheme.surfaceRaised, MushafiTheme.surface],
                           startPoint: .topTrailing, endPoint: .bottomLeading),
            in: RoundedRectangle(cornerRadius: 24)
        )
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(MushafiTheme.gold.opacity(0.25), lineWidth: 1))
    }

    private func featureCard(title: String, subtitle: String, symbol: String) -> some View {
        VStack(alignment: .trailing, spacing: 18) {
            Image(systemName: symbol)
                .font(.system(size: 23, weight: .medium))
                .foregroundStyle(MushafiTheme.gold)
                .frame(width: 48, height: 48)
                .background(MushafiTheme.gold.opacity(0.10), in: RoundedRectangle(cornerRadius: 15))
            VStack(alignment: .trailing, spacing: 5) {
                Text(title).font(.headline).foregroundStyle(.white)
                Text(subtitle).font(.caption).foregroundStyle(MushafiTheme.muted)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .frame(maxWidth: .infinity, minHeight: 126, alignment: .trailing)
        .padding(16)
        .background(MushafiTheme.surface, in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(MushafiTheme.gold.opacity(0.16), lineWidth: 1))
    }
}

private struct MushafiLogo: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28)
                .fill(MushafiTheme.surfaceRaised)
            RoundedRectangle(cornerRadius: size * 0.28)
                .stroke(MushafiTheme.gold, lineWidth: 1.5)
            Image(systemName: "moon.stars.fill")
                .font(.system(size: size * 0.19))
                .foregroundStyle(MushafiTheme.gold)
                .offset(y: -size * 0.23)
            Image(systemName: "book.closed.fill")
                .font(.system(size: size * 0.43))
                .foregroundStyle(MushafiTheme.goldLight)
                .offset(y: size * 0.12)
        }
        .frame(width: size, height: size)
        .accessibilityLabel("شعار مصحفي")
    }
}
