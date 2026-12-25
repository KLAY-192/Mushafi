import SwiftUI
import CoreLocation

struct PrayerTimesView: View {
    @StateObject private var locationManager = LocationManager()
    @State private var prayerTimes: [PrayerTimeItem] = []
    @State private var statusMessage: String?
    @State private var cityQuery = ""
    @State private var selectedCityName: String?
    @State private var selectedCoordinate: CLLocationCoordinate2D?
    @State private var isSearchingCity = false
    @State private var isScheduling = false

    private var coordinate: CLLocationCoordinate2D? {
        selectedCoordinate ?? locationManager.location?.coordinate
    }

    private var currentPlaceName: String {
        selectedCityName ?? (locationManager.location == nil ? "لم يُحدد الموقع" : "موقعي الحالي")
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .trailing, spacing: 8) {
                    Text("مواقيت الصلاة")
                        .font(.title2.bold())
                    Text(Date.now.formatted(
                        .dateTime.weekday(.wide).day().month(.wide).locale(Locale(identifier: "ar"))
                    ))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    Text(currentPlaceName)
                        .font(.headline)
                        .foregroundStyle(MushafiTheme.forest)
                    if let coordinate {
                        Text(String(format: "%.4f, %.4f", coordinate.latitude, coordinate.longitude))
                            .font(.caption2.monospaced())
                            .foregroundStyle(.tertiary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.vertical, 8)
            }

            Section("اختر المدينة داخل المملكة") {
                HStack {
                    TextField("اكتب اسم المدينة، مثل الطائف أو جدة", text: $cityQuery)
                        .multilineTextAlignment(.trailing)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.search)
                        .onSubmit { Task { await searchCity() } }

                    Button {
                        Task { await searchCity() }
                    } label: {
                        if isSearchingCity {
                            ProgressView()
                        } else {
                            Image(systemName: "magnifyingglass")
                        }
                    }
                    .disabled(cityQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSearchingCity)
                    .accessibilityLabel("ابحث عن المدينة")
                }

                Button {
                    selectedCoordinate = nil
                    selectedCityName = nil
                    locationManager.requestLocation()
                    statusMessage = "جارٍ تحديد موقعك الحالي."
                } label: {
                    Label("استخدم موقعي الحالي", systemImage: "location.fill")
                        .frame(maxWidth: .infinity)
                }
            }

            Section("صلوات اليوم") {
                if prayerTimes.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "location.slash")
                            .font(.title)
                            .foregroundStyle(.secondary)
                        Text("المواقيت غير متاحة").font(.headline)
                        Text("حدد مدينة سعودية أو اسمح بالوصول إلى موقعك.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                } else {
                    ForEach(prayerTimes) { prayer in
                        HStack {
                            Text(prayer.date.formatted(date: .omitted, time: .shortened))
                                .font(.system(.body, design: .rounded).monospacedDigit())
                                .foregroundStyle(MushafiTheme.forest)
                            Spacer()
                            Text(prayer.title).font(.headline)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }

            Section {
                Button {
                    Task { await enableNotifications() }
                } label: {
                    HStack {
                        if isScheduling { ProgressView().padding(.leading, 6) }
                        Label("تفعيل تنبيهات الصلاة للأيام السبعة القادمة", systemImage: "bell.badge")
                    }
                    .frame(maxWidth: .infinity)
                }
                .disabled(coordinate == nil || isScheduling)
            }

            if let statusMessage {
                Section {
                    Text(statusMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            if let error = locationManager.errorMessage {
                Section {
                    Text(error).font(.footnote).foregroundStyle(.red)
                }
            }

            Section {
                Text("الحساب بطريقة أم القرى، مع احتساب الإحداثيات لكل مدينة تختارها. البحث يستخدم خدمة الخرائط للعثور على المدن داخل السعودية. تنبيهات هذه النسخة تستخدم صوت إشعار iOS الافتراضي، وليست تشغيلًا كاملًا للأذان.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("مواقيت الصلاة")
        .environment(\.layoutDirection, .rightToLeft)
        .onAppear { locationManager.requestLocation() }
        .onChange(of: locationManager.location) { _ in
            if selectedCoordinate == nil { refreshPrayerTimes() }
        }
    }

    @MainActor
    private func searchCity() async {
        let query = cityQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }
        isSearchingCity = true
        defer { isSearchingCity = false }

        do {
            let geocoder = CLGeocoder()
            let placemarks = try await geocoder.geocodeAddressString(
                "\(query), المملكة العربية السعودية",
                in: nil,
                preferredLocale: Locale(identifier: "ar")
            )
            guard let place = placemarks.first(where: {
                $0.isoCountryCode == "SA" && $0.location != nil
            }), let location = place.location else {
                statusMessage = "لم نعثر على مدينة بهذا الاسم داخل المملكة. جرّب كتابة الاسم بشكل أوضح."
                return
            }

            selectedCoordinate = location.coordinate
            selectedCityName = place.locality ?? place.subAdministrativeArea ?? place.administrativeArea ?? query
            statusMessage = "تم تحديد \(selectedCityName ?? query)، وحُسبت مواقيت الصلاة لإحداثياتها."
            refreshPrayerTimes()
        } catch {
            statusMessage = "تعذر البحث عن المدينة. تحقق من اتصال الإنترنت وحاول مرة أخرى."
        }
    }

    private func refreshPrayerTimes() {
        guard let coordinate else { return }
        prayerTimes = PrayerTimesCalculator.calculate(
            latitude: coordinate.latitude,
            longitude: coordinate.longitude
        ) ?? []
    }

    @MainActor
    private func enableNotifications() async {
        guard let coordinate else { return }
        isScheduling = true
        defer { isScheduling = false }
        do {
            try await PrayerNotificationManager.scheduleWeek(
                latitude: coordinate.latitude,
                longitude: coordinate.longitude
            )
            statusMessage = "تم تفعيل تنبيهات الصلوات للموقع المحدد للأيام السبعة القادمة."
        } catch {
            statusMessage = error.localizedDescription
        }
    }
}
