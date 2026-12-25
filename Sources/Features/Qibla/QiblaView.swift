import SwiftUI
import CoreLocation
import Combine

@MainActor
private final class QiblaHeadingModel: NSObject, ObservableObject, @preconcurrency CLLocationManagerDelegate {
    @Published var heading: CLLocationDirection?
    @Published var location: CLLocation?
    @Published var errorMessage: String?
    @Published var isLocating = false

    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = kCLDistanceFilterNone
        manager.headingFilter = 1
        manager.headingOrientation = .portrait
    }

    func start() {
        errorMessage = nil
        guard CLLocationManager.locationServicesEnabled() else {
            isLocating = false
            errorMessage = "فعّل خدمات الموقع من إعدادات الآيفون لاستخدام القبلة."
            return
        }

        switch manager.authorizationStatus {
        case .notDetermined:
            isLocating = true
            manager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            beginUpdates()
        case .denied, .restricted:
            isLocating = false
            errorMessage = "إذن الموقع مرفوض. افتح الإعدادات ← الخصوصية والأمان ← خدمات الموقع، واسمح لمصحفي أثناء الاستخدام."
        @unknown default:
            isLocating = false
            errorMessage = "تعذر التحقق من إذن الموقع."
        }
    }

    private func beginUpdates() {
        isLocating = true
        guard CLLocationManager.headingAvailable() else {
            errorMessage = "مستشعر البوصلة غير متاح على هذا الجهاز."
            isLocating = false
            return
        }
        manager.startUpdatingLocation()
        manager.startUpdatingHeading()
        manager.requestLocation()
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            beginUpdates()
        case .denied, .restricted:
            isLocating = false
            errorMessage = "اسمح لمصحفي باستخدام الموقع من إعدادات الآيفون."
        default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let newest = locations.last, newest.horizontalAccuracy >= 0 else { return }
        location = newest
        isLocating = false
        errorMessage = nil
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        // Use true north only. Magnetic north can produce a visibly incorrect bearing.
        guard newHeading.trueHeading >= 0 else {
            heading = nil
            return
        }
        heading = newHeading.trueHeading
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        isLocating = false
        if let clError = error as? CLError, clError.code == .denied {
            errorMessage = "تعذر الوصول إلى الموقع. راجع إذن الموقع في إعدادات الآيفون."
        } else {
            errorMessage = "تعذر تحديد موقعك. تأكد من تفعيل الموقع ثم اضغط تحديث الاتجاه."
        }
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
        VStack(spacing: 24) {
            VStack(spacing: 8) {
                Text("اتجاه القبلة")
                    .font(.title2.bold())
                    .foregroundStyle(MushafiTheme.goldLight)
                Text("وجّه أعلى الهاتف نحو اتجاه السهم")
                    .font(.footnote)
                    .foregroundStyle(MushafiTheme.muted)
            }

            ZStack {
                Circle()
                    .stroke(MushafiTheme.gold.opacity(0.35), lineWidth: 2)
                    .frame(width: 270, height: 270)
                Circle()
                    .stroke(MushafiTheme.gold.opacity(0.12), style: StrokeStyle(lineWidth: 1, dash: [5, 7]))
                    .frame(width: 230, height: 230)
                VStack(spacing: 8) {
                    Image(systemName: "location.north.fill")
                        .font(.system(size: 92, weight: .light))
                        .foregroundStyle(MushafiTheme.gold)
                        .rotationEffect(.degrees(relativeAngle))
                    Text("الكعبة")
                        .font(.headline)
                        .foregroundStyle(MushafiTheme.goldLight)
                }
                .accessibilityLabel("سهم اتجاه القبلة")
            }

            if let bearing = model.qiblaBearing {
                Text("زاوية القبلة من الشمال الحقيقي: \(bearing, specifier: "%.0f")°")
                    .font(.headline)
                    .foregroundStyle(.white)
            } else {
                Text(model.isLocating ? "جارٍ تحديد موقعك…" : "لم يتم تحديد الموقع بعد")
                    .font(.subheadline)
                    .foregroundStyle(MushafiTheme.muted)
            }

            if model.heading == nil {
                Text("بانتظار قراءة البوصلة. أبعد الهاتف عن المعادن والمغناطيس، وحرّكه برسم رقم 8 لمعايرته.")
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(MushafiTheme.muted)
                    .padding(.horizontal, 20)
            }

            if let error = model.errorMessage {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }

            Button { model.start() } label: {
                Label("تحديث اتجاه القبلة", systemImage: "location.fill")
                    .frame(maxWidth: .infinity)
                    .padding()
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
