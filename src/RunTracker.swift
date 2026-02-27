import CoreLocation
import HealthKit

class RunTracker: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    private let healthStore = HKHealthStore()

    @Published var currentPace: Double = 0.0 // min/km
    @Published var distance: Double = 0.0 // km
    @Published var duration: TimeInterval = 0.0
    @Published var heartRate: Double = 0.0
    @Published var isRunning = false

    private var startDate: Date?
    private var lastLocation: CLLocation?
    private var timer: Timer?

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        locationManager.activityType = .running
    }

    func requestPermissions() async throws {
        try await withCheckedThrowingContinuation { cont in
            locationManager.requestWhenInUseAuthorization()
            // HealthKit permissions will be requested separately in HealthManager
            cont.resume(returning: ())
        }
    }

    func startRun() {
        guard !isRunning else { return }
        isRunning = true
        startDate = Date()
        lastLocation = nil
        distance = 0
        duration = 0
        currentPace = 0

        locationManager.startUpdatingLocation()
        startTimer()
    }

    func pauseRun() {
        isRunning = false
        locationManager.stopUpdatingLocation()
        timer?.invalidate()
    }

    func resumeRun() {
        guard !isRunning else { return }
        isRunning = true
        locationManager.startUpdatingLocation()
        startTimer()
    }

    func endRun() -> RunSummary {
        isRunning = false
        locationManager.stopUpdatingLocation()
        timer?.invalidate()

        let summary = RunSummary(
            date: startDate ?? Date(),
            distance: distance,
            duration: duration,
            avgPace: distance > 0 ? duration / 60 / distance : 0,
            heartRateAvg: heartRate
        )
        reset()
        return summary
    }

    private func reset() {
        startDate = nil
        lastLocation = nil
        distance = 0
        duration = 0
        currentPace = 0
        heartRate = 0
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if self.isRunning {
                self.duration += 1
                self.calculateMetrics()
            }
        }
    }

    private func calculateMetrics() {
        guard let lastLoc = lastLocation else { return }
        if let firstLoc = locationManager.location {
            let delta = firstLoc.distance(from: lastLoc) / 1000.0 // convert to km
            if delta > 0.01 { // ignore small jitter
                distance += delta
                if duration > 0 {
                    currentPace = (duration / 60) / distance // min/km
                }
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        lastLocation = location
        // Heart rate from HealthKit would be updated separately
    }
}

struct RunSummary: Identifiable, Codable {
    let id = UUID()
    let date: Date
    let distance: Double
    let duration: TimeInterval
    let avgPace: Double
    let heartRateAvg: Double
}
