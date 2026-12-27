import SwiftUI
import CoreLocation
import UniformTypeIdentifiers
import AVFoundation

struct PrayerTimesView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var locationManager = LocationManager()
    @AppStorage("mushafi.prayer.latitude") private var savedLatitude = 0.0
    @AppStorage("mushafi.prayer.longitude") private var savedLongitude = 0.0
    @AppStorage("mushafi.prayer.city") private var savedCity = ""
    @AppStorage("mushafi.prayer.hasLocation") private var hasSavedLocation = false
    @AppStorage("mushafi.prayer.autoLocation") private var autoUpdateLocation = false
    @AppStorage("mushafi.prayer.alertMode") private var alertMode = "normal"
    @AppStorage("mushafi.prayer.customSoundFile") private var customSoundFile = ""
    @AppStorage("mushafi.prayer.enabled.fajr") private var fajrEnabled = true
    @AppStorage("mushafi.prayer.enabled.dhuhr") private var dhuhrEnabled = true
    @AppStorage("mushafi.prayer.enabled.asr") private var asrEnabled = true
    @AppStorage("mushafi.prayer.enabled.maghrib") private var maghribEnabled = true
    @AppStorage("mushafi.prayer.enabled.isha") private var ishaEnabled = true

    @State private var prayerTimes: [PrayerTimeItem] = []
    @State private var statusMessage: String?
    @State private var cityQuery = ""
    @State private var selectedCityName: String?
    @State private var selectedCoordinate: CLLocationCoordinate2D?
    @State private var isSearchingCity = false
    @State private var isScheduling = false
    @State private var isImportingSound = false

    private var coordinate: CLLocationCoordinate2D? {
        if let selectedCoordinate { return selectedCoordinate }
        if let location = locationManager.location { return location.coordinate }
        guard hasSavedLocation else { return nil }
        return CLLocationCoordinate2D(latitude: savedLatitude, longitude: savedLongitude)
    }

    private var currentPlaceName: String {
        selectedCityName ?? (locationManager.location != nil ? "موقعي الحالي" : (savedCity.isEmpty ? "لم يُحدد الموقع" : savedCity))
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .trailing, spacing: 8) {
                    Text("مواقيت الصلاة").font(.title2.bold())
                    Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(Locale(identifier: "ar"))))
                        .font(.subheadline).foregroundStyle(.secondary)
                    Text(currentPlaceName).font(.headline).foregroundStyle(MushafiTheme.gold)
                    if let coordinate {
                        Text(String(format: "%.4f, %.4f", coordinate.latitude, coordinate.longitude))
                            .font(.caption2.monospaced()).foregroundStyle(.tertiary)
                    }
                    Label("الحساب يعمل دون إنترنت بعد تحديد الموقع", systemImage: "wifi.slash")
                        .font(.caption).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.vertical, 8)
            }

            Section("اختر المدينة") {
                Toggle("تحديث موقعي تلقائيًا عند فتح الصفحة", isOn: $autoUpdateLocation)
                    .onChange(of: autoUpdateLocation) { enabled in
                        if enabled {
                            selectedCoordinate = nil
                            locationManager.requestLocation()
                            statusMessage = "سيتم تحديث المدينة تلقائيًا بعد السماح بالوصول للموقع."
                        }
                    }
                HStack {
                    TextField("مثال: الطائف أو جدة", text: $cityQuery)
                        .multilineTextAlignment(.trailing)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.search)
                        .onSubmit { Task { await searchCity() } }
                    Button { Task { await searchCity() } } label: {
                        if isSearchingCity { ProgressView() } else { Image(systemName: "magnifyingglass") }
                    }
                    .disabled(cityQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSearchingCity)
                    .accessibilityLabel("ابحث عن المدينة")
                }
                Button {
                    selectedCoordinate = nil
                    selectedCityName = nil
                    locationManager.requestLocation()
                    statusMessage = "يتم تحديد موقعك. بعد حفظ الإحداثيات سيستمر الحساب دون إنترنت."
                } label: {
                    Label("استخدم موقعي الحالي", systemImage: "location.fill").frame(maxWidth: .infinity)
                }
            }

            Section("مدن سريعة — تعمل دون إنترنت") {
                let cities = ["الطائف", "مكة المكرمة", "جدة", "المدينة المنورة", "الرياض", "الدمام"]
                ForEach(cities, id: \.self) { city in
                    Button(city) { chooseOfflineCity(city) }
                        .foregroundStyle(MushafiTheme.gold)
                }
            }

            Section("صلوات اليوم") {
                if prayerTimes.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "location.slash").font(.title).foregroundStyle(.secondary)
                        Text("المواقيت غير متاحة").font(.headline)
                        Text("اختر مدينة من القائمة أو اسمح بالوصول إلى موقعك.")
                            .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 18)
                } else {
                    ForEach(prayerTimes) { prayer in
                        HStack {
                            Text(prayer.date.formatted(date: .omitted, time: .shortened))
                                .font(.system(.body, design: .rounded).monospacedDigit())
                                .foregroundStyle(MushafiTheme.gold)
                            Spacer()
                            Text(prayer.title).font(.headline)
                        }.padding(.vertical, 4)
                    }
                }
            }

            Section("إعدادات تنبيه الأذان") {
                Picker("نوع التنبيه", selection: $alertMode) {
                    Text("إشعار عادي").tag("normal")
                    Text("أذان بصوت أختاره").tag("adhan")
                }
                .pickerStyle(.navigationLink)

                if alertMode == "adhan" {
                    VStack(alignment: .trailing, spacing: 8) {
                        Text(customSoundFile.isEmpty ? "لم يُستورد صوت أذان بعد" : "الصوت المختار: \(customSoundFile)")
                            .font(.subheadline).foregroundStyle(.secondary)
                        Button { isImportingSound = true } label: {
                            Label("اختيار ملف صوت للقارئ", systemImage: "music.note").frame(maxWidth: .infinity)
                        }
                        Text("اختر ملفًا تملك حق استخدامه بصيغة CAF أو AIFF أو WAV. في iPhone يجب أن يكون صوت الإشعار أقصر من 30 ثانية؛ الأذان الكامل لا يمكن تشغيله كاملًا كصوت إشعار.")
                            .font(.caption).foregroundStyle(.secondary)
                        Button {
                            Task {
                                do {
                                    try await PrayerNotificationManager.scheduleTestAdhanSound()
                                    statusMessage = "تم جدولة تجربة الصوت بعد خمس ثوانٍ."
                                } catch {
                                    statusMessage = error.localizedDescription
                                }
                            }
                        } label: {
                            Label("تجربة صوت الأذان", systemImage: "play.circle").frame(maxWidth: .infinity)
                        }
                    }
                }

                Toggle("الفجر", isOn: $fajrEnabled)
                Toggle("الظهر", isOn: $dhuhrEnabled)
                Toggle("العصر", isOn: $asrEnabled)
                Toggle("المغرب", isOn: $maghribEnabled)
                Toggle("العشاء", isOn: $ishaEnabled)

                Button { Task { await enableNotifications() } } label: {
                    HStack {
                        if isScheduling { ProgressView().padding(.leading, 6) }
                        Label("حفظ وجدولة تنبيهات الصلاة", systemImage: "bell.badge")
                    }.frame(maxWidth: .infinity)
                }
                .disabled(coordinate == nil || isScheduling || (alertMode == "adhan" && customSoundFile.isEmpty))
            }

            if let statusMessage {
                Section { Text(statusMessage).font(.footnote).foregroundStyle(.secondary) }
            }
            if let error = locationManager.errorMessage {
                Section { Text(error).font(.footnote).foregroundStyle(.red) }
            }
            Section {
                Text("تُحسب المواقيت على الجهاز بطريقة أم القرى وبإحداثيات المدينة المحفوظة. لا يحتاج الحساب إلى اتصال بالإنترنت. صوت الأذان المختار يعمل كصوت إشعار قصير فقط؛ iOS لا يشغّل الأذان الكامل من تنبيه محلي، وقد تؤثر إعدادات الصامت والتركيز ومستوى الصوت على التنبيه.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("مواقيت الصلاة")
        .fileImporter(isPresented: $isImportingSound, allowedContentTypes: [.audio], allowsMultipleSelection: false) { result in
            Task { await importAdhanSound(result) }
        }
        .environment(\.layoutDirection, .rightToLeft)
        .onAppear {
            if hasSavedLocation {
                refreshPrayerTimes()
                refreshPrayerNotificationsIfAuthorized()
                statusMessage = "تم تحميل آخر مدينة محفوظة؛ الحساب متاح دون إنترنت."
            }
            if autoUpdateLocation { locationManager.requestLocation() }
        }
        .onChange(of: scenePhase) { phase in
            guard phase == .active else { return }
            refreshPrayerTimes()
            if autoUpdateLocation {
                selectedCoordinate = nil
                locationManager.requestLocation()
            }
            if let coordinate {
                Task {
                    await PrayerNotificationManager.refreshIfAuthorized(latitude: coordinate.latitude, longitude: coordinate.longitude)
                }
            }
        }
        .task {
            var scheduledDay = Calendar.current.startOfDay(for: .now)
            while !Task.isCancelled {
                refreshPrayerTimes()
                let today = Calendar.current.startOfDay(for: .now)
                if today != scheduledDay {
                    scheduledDay = today
                    refreshPrayerNotificationsIfAuthorized()
                }
                try? await Task.sleep(for: .seconds(60))
            }
        }
        .onChange(of: locationManager.location) { location in
            guard let location, autoUpdateLocation || selectedCoordinate == nil else { return }
            savedLatitude = location.coordinate.latitude
            savedLongitude = location.coordinate.longitude
            savedCity = "موقعي الحالي"
            hasSavedLocation = true
            refreshPrayerTimes()
            refreshPrayerNotificationsIfAuthorized()
            statusMessage = "تم حفظ موقعك على الجهاز. ستعمل المواقيت دون إنترنت."
        }
    }

    private func chooseOfflineCity(_ city: String) {
        guard let point = OfflineSaudiCities.coordinates(for: city) else { return }
        selectedCoordinate = CLLocationCoordinate2D(latitude: point.latitude, longitude: point.longitude)
        selectedCityName = city
        savedLatitude = point.latitude
        savedLongitude = point.longitude
        savedCity = city
        hasSavedLocation = true
        refreshPrayerTimes()
        refreshPrayerNotificationsIfAuthorized()
        statusMessage = "تم اختيار \(city) وحفظ إحداثياتها. الحساب يعمل الآن دون إنترنت."
    }

    @MainActor
    private func searchCity() async {
        let query = cityQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }
        if let point = OfflineSaudiCities.coordinates(for: query) {
            chooseOfflineCity(OfflineSaudiCities.displayName(for: query) ?? query)
            return
        }
        isSearchingCity = true
        defer { isSearchingCity = false }
        do {
            let placemarks = try await CLGeocoder().geocodeAddressString(
                "\(query), المملكة العربية السعودية",
                in: nil,
                preferredLocale: Locale(identifier: "ar")
            )
            guard let place = placemarks.first(where: { $0.isoCountryCode == "SA" && $0.location != nil }),
                  let location = place.location else {
                statusMessage = "لم نعثر على مدينة بهذا الاسم. جرّب إحدى المدن السريعة."
                return
            }
            selectedCoordinate = location.coordinate
            selectedCityName = place.locality ?? place.subAdministrativeArea ?? query
            savedLatitude = location.coordinate.latitude
            savedLongitude = location.coordinate.longitude
            savedCity = selectedCityName ?? query
            hasSavedLocation = true
            refreshPrayerTimes()
            refreshPrayerNotificationsIfAuthorized()
            statusMessage = "تم حفظ إحداثيات \(savedCity). ستعمل المواقيت لاحقًا دون إنترنت."
        } catch {
            statusMessage = "تعذر البحث عبر الإنترنت. اختر مدينة من قائمة المدن السريعة؛ فهي تعمل دون إنترنت."
        }
    }

    private func refreshPrayerTimes() {
        guard let coordinate else { return }
        prayerTimes = PrayerTimesCalculator.calculate(latitude: coordinate.latitude, longitude: coordinate.longitude) ?? []
    }

    private func refreshPrayerNotificationsIfAuthorized() {
        guard let coordinate else { return }
        Task {
            await PrayerNotificationManager.refreshIfAuthorized(
                latitude: coordinate.latitude,
                longitude: coordinate.longitude
            )
        }
    }

    @MainActor
    private func importAdhanSound(_ result: Result<[URL], Error>) async {
        do {
            guard let source = try result.get().first else { return }
            let allowedExtensions = ["caf", "aiff", "wav"]
            let ext = source.pathExtension.lowercased()
            guard allowedExtensions.contains(ext) else {
                statusMessage = "صيغة الملف غير مدعومة. استخدم CAF أو AIFF أو WAV."
                return
            }
            let hasAccess = source.startAccessingSecurityScopedResource()
            defer { if hasAccess { source.stopAccessingSecurityScopedResource() } }
            let asset = AVURLAsset(url: source)
            let duration = CMTimeGetSeconds(try await asset.load(.duration))
            guard duration.isFinite, duration > 0, duration <= 30 else {
                statusMessage = "مدة الصوت يجب ألا تتجاوز 30 ثانية حتى يقبله iOS كصوت إشعار."
                return
            }
            let soundsDirectory = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("Sounds", isDirectory: true)
            try FileManager.default.createDirectory(at: soundsDirectory, withIntermediateDirectories: true)
            let safeName = "MushafiAdhan.\(ext)"
            let destination = soundsDirectory.appendingPathComponent(safeName)
            if FileManager.default.fileExists(atPath: destination.path) { try FileManager.default.removeItem(at: destination) }
            try FileManager.default.copyItem(at: source, to: destination)
            customSoundFile = safeName
            statusMessage = "تم استيراد الصوت بنجاح. اضغط «حفظ وجدولة تنبيهات الصلاة» لتطبيقه."
        } catch {
            statusMessage = "تعذر استيراد الملف الصوتي: \(error.localizedDescription)"
        }
    }

    @MainActor
    private func enableNotifications() async {
        guard let coordinate else { return }
        isScheduling = true
        defer { isScheduling = false }
        do {
            try await PrayerNotificationManager.scheduleUpcoming(latitude: coordinate.latitude, longitude: coordinate.longitude, daysAhead: 7)
            statusMessage = "تم تفعيل إشعارات الصلوات وجدولتها للأيام القادمة. يجدد مصحفي الجدول عند فتح التطبيق."
        } catch {
            statusMessage = error.localizedDescription
        }
    }
}

private enum OfflineSaudiCities {
    private static let cities: [String: (name: String, latitude: Double, longitude: Double)] = [
        "الطائف": ("الطائف", 21.2703, 40.4158), "taif": ("الطائف", 21.2703, 40.4158),
        "جدة": ("جدة", 21.4858, 39.1925), "jeddah": ("جدة", 21.4858, 39.1925),
        "مكة": ("مكة المكرمة", 21.3891, 39.8579), "مكة المكرمة": ("مكة المكرمة", 21.3891, 39.8579), "مكه": ("مكة المكرمة", 21.3891, 39.8579),
        "مكة المكرمه": ("مكة المكرمة", 21.3891, 39.8579), "mecca": ("مكة المكرمة", 21.3891, 39.8579), "مكه المكرمه": ("مكة المكرمة", 21.3891, 39.8579),
        "المدينة": ("المدينة المنورة", 24.5247, 39.5692), "المدينة المنورة": ("المدينة المنورة", 24.5247, 39.5692), "المدينه المنوره": ("المدينة المنورة", 24.5247, 39.5692), "madinah": ("المدينة المنورة", 24.5247, 39.5692),
        "الرياض": ("الرياض", 24.7136, 46.6753), "riyadh": ("الرياض", 24.7136, 46.6753),
        "الدمام": ("الدمام", 26.4207, 50.0888), "dammam": ("الدمام", 26.4207, 50.0888),
        "الخبر": ("الخبر", 26.2172, 50.1971), "الجبيل": ("الجبيل", 27.0046, 49.6460),
        "أبها": ("أبها", 18.2164, 42.5053), "ابها": ("أبها", 18.2164, 42.5053),
        "تبوك": ("تبوك", 28.3838, 36.5550), "بريدة": ("بريدة", 26.3260, 43.9750),
        "حائل": ("حائل", 27.5114, 41.7208), "جازان": ("جازان", 16.8892, 42.5511),
        "ينبع": ("ينبع", 24.0895, 38.0618), "خميس مشيط": ("خميس مشيط", 18.3064, 42.7294),
        "الباحة": ("الباحة", 20.0129, 41.4677), "نجران": ("نجران", 17.5650, 44.2289),
        "عرعر": ("عرعر", 30.9753, 41.0381)
    ]

    static func coordinates(for input: String) -> (latitude: Double, longitude: Double)? {
        let key = input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard let city = cities[key] else { return nil }
        return (city.latitude, city.longitude)
    }

    static func displayName(for input: String) -> String? {
        cities[input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()]?.name
    }
}
