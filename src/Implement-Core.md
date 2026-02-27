# Running App iPhone — Core Implementation

## Core Features Implementation

### 1. GPS Tracking

#### Core Logic
```swift
class GPSService: LocationService {
    private let locationManager = CLLocationManager()
    private var locationUpdates: [CLLocation] = []
    private var currentLocation: CLLocation?
    private var isTracking = false
    
    func startTracking() {
        requestLocationAuthorization()
        locationManager.startUpdatingLocation()
        isTracking = true
    }
    
    func stopTracking() {
        locationManager.stopUpdatingLocation()
        isTracking = false
    }
    
    func getCurrentLocation() -> CLLocation? {
        return currentLocation
    }
    
    func getRoute() -> [CLLocation] {
        return locationUpdates
    }
    
    func calculateDistance() -> Double {
        guard locationUpdates.count > 1 else { return 0.0 }
        var totalDistance: Double = 0.0
        for i in 1..<locationUpdates.count {
            let previous = locationUpdates[i-1]
            let current = locationUpdates[i]
            totalDistance += current.distance(from: previous)
        }
        return totalDistance / 1000.0 // convert to km
    }
    
    func calculatePace(distance: Double, duration: TimeInterval) -> Double {
        guard distance > 0 else { return 0.0 }
        return duration / 60.0 / distance // min/km
    }
}
```

#### Real-time Updates
- Update location every 5 seconds or 10 meters
- Smooth location interpolation for better accuracy
- Background location updates for long runs

### 2. Workout Logging

#### Core Data Model
```swift
class WorkoutSession {
    var id: UUID
    var startTime: Date
    var endTime: Date?
    var duration: TimeInterval {
        return (endTime ?? Date()).timeIntervalSince(startTime)
    }
    var distance: Double = 0.0
    var pace: Double = 0.0
    var calories: Double = 0.0
    var heartRateData: [HeartRateSample] = []
    var route: [CLLocation] = []
    var elevationData: [ElevationSample] = []
    var weatherData: WeatherData?
    var notes: String?
    var isPaused = false
    var pauseTime: TimeInterval = 0
    
    init(id: UUID = UUID(), startTime: Date = Date()) {
        self.id = id
        self.startTime = startTime
    }
    
    func pause() {
        isPaused = true
        pauseTime = Date().timeIntervalSince(startTime)
    }
    
    func resume() {
        isPaused = false
        let currentTime = Date().timeIntervalSince(startTime)
        pauseTime = currentTime - pauseTime
    }
    
    func finish() {
        endTime = Date()
        calculateMetrics()
    }
    
    private func calculateMetrics() {
        // Calculate distance, pace, calories based on route and heart rate
        distance = gpsService.calculateDistance()
        pace = gpsService.calculatePace(distance: distance, duration: duration)
        calories = calculateCalories()
    }
    
    private func calculateCalories() -> Double {
        // Calorie calculation based on MET values and user profile
        let met = getMETValue()
        let weight = userProfile?.weight ?? 70.0 // kg
        let time = duration / 3600.0 // hours
        return met * weight * time
    }
    
    private func getMETValue() -> Double {
        // MET values for different running intensities
        switch pace {
        case 0...6: return 7.0 // Easy run
        case 6...7: return 8.5 // Moderate run
        case 7...8: return 9.5 // Hard run
        case 8...9: return 11.0 // Very hard run
        default: return 7.0
        }
    }
}
```

#### UI Integration
- Real-time display of pace, distance, duration
- Audio cues for mile/kilometer splits
- Heart rate zone visualization
- Route map with current location

### 3. Real-time Pace/Speed Display

#### Core Logic
```swift
class PaceCalculator {
    private var recentSpeeds: [Double] = []
    private let maxSamples = 10
    
    func updateSpeed(currentSpeed: Double) -> Double {
        recentSpeeds.append(currentSpeed)
        if recentSpeeds.count > maxSamples {
            recentSpeeds.removeFirst()
        }
        return recentSpeeds.average()
    }
    
    func calculatePace(speed: Double) -> Double {
        guard speed > 0 else { return 0.0 }
        return 60.0 / speed // min/km
    }
    
    func getAveragePace() -> Double {
        guard !recentSpeeds.isEmpty else { return 0.0 }
        let totalSpeed = recentSpeeds.reduce(0, +)
        let averageSpeed = totalSpeed / Double(recentSpeeds.count)
        return calculatePace(speed: averageSpeed)
    }
}
```

#### UI Display
- Large, readable pace display (e.g., "5:30 min/km")
- Color-coded pace zones (green for easy, yellow for target, red for hard)
- Current vs target pace comparison
- Trend indicator (improving, maintaining, slowing)

### 4. Heart Rate Zones

#### Core Logic
```swift
class HeartRateZoneCalculator {
    private let userProfile: UserProfile
    
    init(userProfile: UserProfile) {
        self.userProfile = userProfile
    }
    
    func calculateZones(heartRate: Double) -> HeartRateZone {
        let maxHR = calculateMaxHeartRate()
        let zones = getHeartRateZones(maxHR: maxHR)
        
        for zone in zones {
            if heartRate >= zone.minHeartRate && heartRate <= zone.maxHeartRate {
                return zone
            }
        }
        return zones.last ?? HeartRateZone(zone: 5, minHeartRate: 0, maxHeartRate: 0)
    }
    
    private func calculateMaxHeartRate() -> Double {
        // Common formulas for max heart rate
        let age = userProfile.age ?? 30
        return 220 - Double(age)
    }
    
    private func getHeartRateZones(maxHR: Double) -> [HeartRateZone] {
        let zone1Max = maxHR * 0.6
        let zone2Max = maxHR * 0.7
        let zone3Max = maxHR * 0.8
        let zone4Max = maxHR * 0.9
        
        return [
            HeartRateZone(zone: 1, minHeartRate: 0, maxHeartRate: zone1Max),
            HeartRateZone(zone: 2, minHeartRate: zone1Max, maxHeartRate: zone2Max),
            HeartRateZone(zone: 3, minHeartRate: zone2Max, maxHeartRate: zone3Max),
            HeartRateZone(zone: 4, minHeartRate: zone3Max, maxHeartRate: zone4Max),
            HeartRateZone(zone: 5, minHeartRate: zone4Max, maxHeartRate: maxHR)
        ]
    }
}
```

#### UI Visualization
- Color-coded heart rate zones (blue, green, yellow, orange, red)
- Zone percentage display (e.g., "Zone 3: 45%")
- Zone time tracking during workout
- Post-workout zone analysis chart

### 5. Route Map

#### Core Logic
```swift
class RouteMap {
    private let mapView: MKMapView
    private var routePolyline: MKPolyline?
    private var currentLocationAnnotation: MKPointAnnotation?
    
    func updateRoute(locations: [CLLocation]) {
        let coordinates = locations.map { $0.coordinate }
        
        // Remove old polyline
        if let oldPolyline = routePolyline {
            mapView.removeOverlay(oldPolyline)
        }
        
        // Create new polyline
        routePolyline = MKPolyline(coordinates: coordinates, count: coordinates.count)
        mapView.addOverlay(routePolyline!)
        
        // Update region to fit route
        let region = MKCoordinateRegion(coordinates: coordinates)
        mapView.setRegion(region, animated: true)
    }
    
    func updateCurrentLocation(location: CLLocation) {
        // Remove old annotation
        if let oldAnnotation = currentLocationAnnotation {
            mapView.removeAnnotation(oldAnnotation)
        }
        
        // Create new annotation
        let annotation = MKPointAnnotation()
        annotation.coordinate = location.coordinate
        annotation.title = "Current Location"
        currentLocationAnnotation = annotation
        mapView.addAnnotation(annotation)
        
        // Center map on current location
        let region = MKCoordinateRegion(center: location.coordinate, latitudinalMeters: 500, longitudinalMeters: 500)
        mapView.setRegion(region, animated: true)
    }
}
```

#### Map Features
- Real-time route tracking with polyline
- Current location marker with direction
- Zoom controls and map type selector
- Route elevation profile (when available)
- Street/Satellite view toggle
- Offline map support for areas with poor connectivity

### 6. Audio Cues

#### Core Logic
```swift
class AudioService {
    private let speechSynthesizer = AVSpeechSynthesizer()
    private var audioPlayer: AVAudioPlayer?
    
    func playVoiceCue(_ cue: VoiceCue, value: String? = nil) {
        let utterance = AVSpeechUtterance(string: getVoiceCueText(cue, value: value))
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.5 // slower for better understanding
        
        speechSynthesizer.speak(utterance)
    }
    
    func playAudio(_ audioFile: AudioFile) {
        guard let url = Bundle.main.url(forResource: audioFile.name, withExtension: audioFile.extension) else {
            return
        }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.play()
        } catch {
            print("Error playing audio: \(error)")
        }
    }
    
    private func getVoiceCueText(_ cue: VoiceCue, value: String?) -> String {
        switch cue {
        case .startRun:
            return "Run started. Good luck!"
        case .pauseRun:
            return "Run paused. Press resume to continue."
        case .resumeRun:
            return "Run resumed. Keep going!"
        case .finishRun:
            return "Run finished. Great job!"
        case .mileSplit:
            return "Mile \(value ?? \"0\") completed."
        case .kilometerSplit:
            return "Kilometer \(value ?? \"0\") completed."
        case .targetPace:
            return "Target pace is \(value ?? \"0:00\") minutes per kilometer."
        case .currentPace:
            return "Current pace is \(value ?? \"0:00\") minutes per kilometer."
        case .distance:
            return "Distance is \(value ?? \"0.0\") kilometers."
        case .duration:
            return "Duration is \(value ?? \"0:00\") minutes."
        case .heartRate:
            return "Heart rate is \(value ?? \"0\") beats per minute."
        case .elevation:
            return "Total elevation gain is \(value ?? \"0\") meters."
        }
    }
}
```

#### Cue Schedule
- Start run: "Run started. Good luck!"
- Mile/Kilometer splits: "Mile 1 completed."
- Target pace alerts: "Target pace is 5:30 minutes per kilometer."
- Current pace updates: "Current pace is 5:45 minutes per kilometer."
- Distance updates: "Distance is 3.5 kilometers."
- Duration updates: "Duration is 21 minutes."
- Heart rate alerts: "Heart rate is 145 beats per minute."
- Elevation updates: "Total elevation gain is 50 meters."
- Pause/Resume alerts: "Run paused. Press resume to continue."
- Finish run: "Run finished. Great job!"

### 7. Lock Screen Integration

#### Core Logic
```swift
class LockScreenManager {
    func updateLockScreenMetrics(session: WorkoutSession) {
        let content = CPInformationContent()
        
        // Distance
        let distanceText = String(format: "%.2f", session.distance)
        content.add(title: "Distance", text: distanceText)
        
        // Pace
        let paceText = String(format: "%.2f", session.pace)
        content.add(title: "Pace", text: paceText)
        
        // Duration
        let durationText = formatDuration(session.duration)
        content.add(title: "Duration", text: durationText)
        
        // Heart Rate
        if let heartRate = session.heartRateData.last?.heartRate {
            let heartRateText = String(format: "%.0f", heartRate)
            content.add(title: "Heart Rate", text: heartRateText)
        }
        
        // Update lock screen
        CPInformationController.shared.updateInformation(with: content)
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
```

#### Lock Screen Features
- Real-time display of key metrics (distance, pace, duration, heart rate)
- Swipe left/right to view different metrics
- Haptic feedback when metrics update
- Tap to open app and resume workout
- Battery-efficient updates (updates every 30 seconds)

### 8. Performance Optimization

#### Memory Management
- Use weak references for delegates
- Release unused resources promptly
- Implement proper cleanup in deinit methods
- Use autorelease pools for large data processing

#### Battery Optimization
- Use appropriate location accuracy (kCLLocationAccuracyBestForNavigation only when needed)
- Implement background task limits
- Use significant location change when appropriate
- Reduce update frequency when app is in background

#### Network Optimization
- Use HTTP/2 for better performance
- Implement caching strategies
- Use compression for large data transfers
- Implement retry logic with exponential backoff

### 9. Error Handling

#### Core Logic
```swift
enum WorkoutError: Error {
    case locationUnavailable
    case locationPermissionDenied
    case healthKitPermissionDenied
    case gpsSignalLost
    case heartRateSensorUnavailable
    case networkUnavailable
    case dataCorrupted
    case unknownError
}

class ErrorHandler {
    func handle(_ error: WorkoutError, for session: WorkoutSession) {
        switch error {
        case .locationUnavailable, .gpsSignalLost:
            showLocationError()
            pauseSession(session)
        case .locationPermissionDenied:
            showPermissionError()
            stopSession(session)
        case .healthKitPermissionDenied:
            showHealthKitError()
            continueWithoutHeartRate(session)
        case .heartRateSensorUnavailable:
            showHeartRateError()
            continueWithoutHeartRate(session)
        case .networkUnavailable:
            showNetworkError()
            continueOffline(session)
        case .dataCorrupted:
            showDataError()
            stopSession(session)
        case .unknownError:
            showGenericError()
            stopSession(session)
        }
    }
    
    private func showLocationError() {
        // Show user-friendly error message
        // Suggest checking location settings
    }
    
    private func showPermissionError() {
        // Show permission error message
        // Guide user to settings to enable location
    }
    
    private func showHealthKitError() {
        // Show HealthKit permission error
        // Guide user to settings to enable HealthKit
    }
    
    private func showHeartRateError() {
        // Show heart rate sensor error
        // Suggest checking sensor connection
    }
    
    private func showNetworkError() {
        // Show network error message
        // Suggest checking internet connection
    }
    
    private func showDataError() {
        // Show data corruption error
        // Suggest restarting app
    }
    
    private func showGenericError() {
        // Show generic error message
        // Suggest restarting app
    }
    
    private func pauseSession(_ session: WorkoutSession) {
        session.pause()
        // Update UI to show paused state
    }
    
    private func stopSession(_ session: WorkoutSession) {
        session.finish()
        // Save session data
        // Navigate to summary screen
    }
    
    private func continueWithoutHeartRate(_ session: WorkoutSession) {
        // Continue session without heart rate data
        // Show warning to user
    }
    
    private func continueOffline(_ session: WorkoutSession) {
        // Continue session offline
        // Save data locally for later sync
    }
}
```

#### Error Scenarios
- Location unavailable: Pause workout, show error, suggest checking settings
- Permission denied: Show error, guide to settings, stop workout
- HealthKit permission denied: Show error, continue without heart rate
- Heart rate sensor unavailable: Show error, continue without heart rate
- Network unavailable: Show error, continue offline, sync later
- Data corrupted: Show error, stop workout, suggest restart
- Unknown error: Show generic error, stop workout, suggest restart

### 10. Testing Strategy

#### Unit Tests
- GPS