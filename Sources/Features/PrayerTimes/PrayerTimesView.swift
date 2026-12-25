import SwiftUI
import CoreLocation

struct PrayerTimesView: View {
    @StateObject private var locationManager = LocationManager()
    @State private var prayerTimes: [PrayerTimeItem] = []
    @State private var statusMessage: String?
    @State private var isScheduling = false

    private var coordinate: CLLocationCoordinate2D? {
        locationManager.location?.coordinate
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
                    if let location = locationManager.location {
                        Text("تم تحديد موقعك")
                            .font(.caption)
                            .foregroundStyle(.green)
                        Text(String(format: "%.4f, %.4f", location.coordinate.latitude, location.coordinate.longitude))
                            .font(.caption2.monospaced())
                            .foregroundStyle(.tertiary)
                    } else {
                        Text("نحتاج إذن الموقع لحساب المواقيت محليًا")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.vertical, 8)
            }

            Section("صلوات اليوم") {
                if prayerTimes.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "location.slash")
                            .font(.title)
                            .foregroundStyle(.secondary)
                        Text("المواقيت غير متاحة").font(.headline)
                        Text("اسمح بالوصول إلى موقعك لعرض مواقيت الصلاة.")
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
                    locationManager.requestLocation()
                } label: {
                    Label("تحديث الموقع والمواقيت", systemImage: "location.fill")
                        .frame(maxWidth: .infinity)
                }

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
                Text("طريقة الحساب: أم القرى. أوقات الصلاة تُحسب على الجهاز من إحداثيات موقعك. تنبيهات هذه النسخة تستخدم صوت إشعار iOS الافتراضي، وليست تشغيلًا كاملًا للأذان.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("مواقيت الصلاة")
        .environment(\.layoutDirection, .rightToLeft)
        .onAppear { locationManager.requestLocation() }
        .onChange(of: locationManager.location) { _ in refreshPrayerTimes() }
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
            statusMessage = "تم تفعيل تنبيهات الصلوات للأيام السبعة القادمة."
        } catch {
            statusMessage = error.localizedDescription
        }
    }
}
