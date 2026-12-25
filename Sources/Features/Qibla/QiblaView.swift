import SwiftUI
import CoreLocation
import Combine

@MainActor
private final class QiblaHeadingModel: NSObject, ObservableObject, @preconcurrency CLLocationManagerDelegate {
    @Published var heading: CLLocationDirection?
    @Published var location: CLLocation?
    @Published var errorMessage: String?

    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.headingFilter = 1
    }

    func start() {
        guard CLLocationManager.locationServicesEnabled() else {
            errorMessage = "فعّل خدمات الموقع لاستخدام اتجاه القبلة."
            return
        }
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            manager.requestLocation()
            if CLLocationManager.headingAvailable() {
                manager.startUpdatingHeading()
            } else {
                errorMessage = "البوصلة غير متاحة على هذا الجهاز."
            }
        case .denied, .restricted:
            errorMessage = "اسمح لمصحفي بالوصول إلى الموقع من إعدادات الآيفون."
        @unknown default:
            errorMessage = "تعذر التحقق من إذن الموقع."
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedAlways ||
            manager.authorizationStatus == .authorizedWhenInUse {
            start()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        location = locations.last
        errorMessage = nil
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        let value = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
        heading = value
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        errorMessage = "تعذر تحديد موقعك. تحقق من خدمات الموقع وحاول مجددًا."
    }

    var qiblaBearing: Double? {
        guard let location else { return nil }
        let kaabaLatitude = 21.4225 * .pi / 180
        let kaabaLongitude = 39.8262 * .pi / 180
        let latitude = location.coordinate.latitude * .pi / 180
        let longitude = location.coordinate.longitude * .pi / 180
        let deltaLongitude = kaabaLongitude - longitude
        let y = sin(deltaLongitude)
        let x = cos(latitude) * tan(kaabaLatitude) - sin(latitude) * cos(deltaLongitude)
        let degrees = atan2(y, x) * 180 / .pi
        return (degrees + 360).truncatingRemainder(dividingBy: 360)
    }
}

struct QiblaView: View {
    @StateObject private var model = QiblaHeadingModel()

    private var relativeAngle: Double {
        guard let bearing = model.qiblaBearing, let heading = model.heading else { return 0 }
        return bearing - heading
    }

    var body: some View {
        VStack(spacing: 26) {
            VStack(spacing: 8) {
                Text("اتجاه القبلة").font(.title2.bold()).foregroundStyle(MushafiTheme.goldLight)
                Text("أمسك الهاتف أفقيًا واتبع السهم باتجاه الكعبة").font(.footnote).foregroundStyle(MushafiTheme.muted)
            }
            ZStack {
                Circle().stroke(MushafiTheme.gold.opacity(0.35), lineWidth: 2).frame(width: 270, height: 270)
                Circle().stroke(MushafiTheme.gold.opacity(0.12), style: StrokeStyle(lineWidth: 1, dash: [5, 7])).frame(width: 230, height: 230)
                VStack(spacing: 4) {
                    Image(systemName: "location.north.fill")
                        .font(.system(size: 92, weight: .light))
                        .foregroundStyle(MushafiTheme.gold)
                        .rotationEffect(.degrees(relativeAngle))
                    Text("الكعبة").font(.headline).foregroundStyle(MushafiTheme.goldLight)
                }
                .accessibilityLabel("اتجاه القبلة")
            }
            if let bearing = model.qiblaBearing {
                Text("اتجاه القبلة من الشمال: \(bearing, specifier: "%.0f")°")
                    .font(.headline).foregroundStyle(.white)
            } else {
                Text("جارٍ تحديد موقعك لحساب اتجاه القبلة").font(.subheadline).foregroundStyle(MushafiTheme.muted)
            }
            if model.heading == nil {
                Text("حرّك الهاتف حركة رقم 8 لمعايرة البوصلة إذا لم يظهر الاتجاه.")
                    .font(.footnote).multilineTextAlignment(.center).foregroundStyle(MushafiTheme.muted)
            }
            if let error = model.errorMessage {
                Text(error).font(.footnote).foregroundStyle(.red).multilineTextAlignment(.center)
            }
            Button { model.start() } label: {
                Label("تحديث الاتجاه", systemImage: "location.fill")
                    .frame(maxWidth: .infinity).padding()
                    .background(MushafiTheme.gold, in: RoundedRectangle(cornerRadius: 16))
                    .foregroundStyle(MushafiTheme.background)
            }
            .padding(.horizontal, 24)
            Spacer()
        }
        .padding(.top, 28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(MushafiTheme.background.ignoresSafeArea())
        .navigationTitle("القبلة")
        .navigationBarTitleDisplayMode(.inline)
        .environment(\.layoutDirection, .rightToLeft)
        .onAppear { model.start() }
    }
}
