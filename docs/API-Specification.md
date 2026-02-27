# Running App iPhone — API Specification

## Overview
This document defines the API specification for internal modules, data models, and third-party integrations (Apple Health, social APIs).

## Data Models

### 1. Run
```swift
struct Run: Codable {
    let id: UUID
    let userId: UUID
    let startTime: Date
    let endTime: Date
    let duration: TimeInterval
    let distance: Double // in kilometers
    let pace: Double // min/km
    let calories: Double
    let heartRate: HeartRateData?
    let route: [CLLocationCoordinate2D]
    let elevation: ElevationData
    let weather: WeatherData?
    let notes: String?
    let isFavorite: Bool
    let isShared: Bool
    let createdAt: Date
    let updatedAt: Date
}
```

### 2. HeartRateData
```swift
struct HeartRateData: Codable {
    let average: Double // bpm
    let max: Double // bpm
    let min: Double // bpm
    let zones: [HeartRateZone]
    let timeSeries: [HeartRateSample]
}
```

### 3. HeartRateZone
```swift
struct HeartRateZone: Codable {
    let zone: Int // 1-5
    let minHeartRate: Double
    let maxHeartRate: Double
    let timeInZone: TimeInterval // seconds
    let percentage: Double // 0-1
}
```

### 4. HeartRateSample
```swift
struct HeartRateSample: Codable {
    let timestamp: Date
    let heartRate: Double // bpm
    let location: CLLocationCoordinate2D?
}
```

### 5. ElevationData
```swift
struct ElevationData: Codable {
    let totalAscent: Double // meters
    let totalDescent: Double // meters
    let minElevation: Double // meters
    let maxElevation: Double // meters
    let timeSeries: [ElevationSample]
}
```

### 6. ElevationSample
```swift
struct ElevationSample: Codable {
    let timestamp: Date
    let elevation: Double // meters
    let location: CLLocationCoordinate2D?
}
```

### 7. WeatherData
```swift
struct WeatherData: Codable {
    let temperature: Double // Celsius
    let humidity: Double // 0-1
    let windSpeed: Double // m/s
    let windDirection: Double // degrees
    let condition: String // "Clear", "Rain", "Cloudy", etc.
    let icon: String // weather icon code
    let timestamp: Date
}
```

### 8. TrainingPlan
```swift
struct TrainingPlan: Codable {
    let id: UUID
    let userId: UUID
    let name: String
    let description: String?
    let type: TrainingPlanType
    let startDate: Date
    let endDate: Date
    let totalWeeks: Int
    let weeklySchedule: [WeeklySchedule]
    let progress: TrainingProgress
    let isActive: Bool
    let isCompleted: Bool
    let createdAt: Date
    let updatedAt: Date
}
```

### 9. TrainingPlanType
```swift
enum TrainingPlanType: String, Codable {
    case couchTo5K = "CouchTo5K"
    case tenK = "10K"
    case halfMarathon = "HalfMarathon"
    case marathon = "Marathon"
    case custom = "Custom"
}
```

### 10. WeeklySchedule
```swift
struct WeeklySchedule: Codable {
    let weekNumber: Int
    let days: [DaySchedule]
}
```

### 11. DaySchedule
```swift
struct DaySchedule: Codable {
    let dayOfWeek: DayOfWeek
    let workout: Workout?
    let isRestDay: Bool
    let notes: String?
}
```

### 12. DayOfWeek
```swift
enum DayOfWeek: Int, Codable {
    case sunday = 0
    case monday = 1
    case tuesday = 2
    case wednesday = 3
    case thursday = 4
    case friday = 5
    case saturday = 6
}
```

### 13. Workout
```swift
struct Workout: Codable {
    let type: WorkoutType
    let distance: Double // target distance in km
    let duration: TimeInterval // target duration in seconds
    let pace: Double? // target pace in min/km
    let intensity: WorkoutIntensity
    let description: String?
    let notes: String?
}
```

### 14. WorkoutType
```swift
enum WorkoutType: String, Codable {
    case easyRun = "EasyRun"
    case longRun = "LongRun"
    case tempoRun = "TempoRun"
    case intervalRun = "IntervalRun"
    case recoveryRun = "RecoveryRun"
    case crossTraining = "CrossTraining"
    case rest = "Rest"
}
```

### 15. WorkoutIntensity
```swift
enum WorkoutIntensity: String, Codable {
    case easy = "Easy"
    case moderate = "Moderate"
    case hard = "Hard"
    case veryHard = "VeryHard"
}
```

### 16. TrainingProgress
```swift
struct TrainingProgress: Codable {
    let currentWeek: Int
    let totalWeeksCompleted: Int
    let workoutsCompleted: Int
    let totalWorkouts: Int
    let percentageComplete: Double // 0-1
    let isOnTrack: Bool
}
```

### 17. User
```swift
struct User: Codable {
    let id: UUID
    let email: String
    let firstName: String
    let lastName: String
    let displayName: String
    let avatar: String? // URL to avatar image
    let dateOfBirth: Date?
    let gender: Gender?
    let height: Double? // in cm
    let weight: Double? // in kg
    let units: Units
    let preferredPace: PaceUnit
    let preferredDistance: DistanceUnit
    let preferredTemperature: TemperatureUnit
    let preferredElevation: ElevationUnit
    let isMetric: Bool
    let isPremium: Bool
    let createdAt: Date
    let updatedAt: Date
}
```

### 18. Gender
```swift
enum Gender: String, Codable {
    case male = "Male"
    case female = "Female"
    case other = "Other"
    case notSpecified = "NotSpecified"
}
```

### 19. Units
```swift
struct Units: Codable {
    let distance: DistanceUnit
    let pace: PaceUnit
    let temperature: TemperatureUnit
    let elevation: ElevationUnit
    let weight: WeightUnit
    let height: HeightUnit
}
```

### 20. DistanceUnit
```swift
enum DistanceUnit: String, Codable {
    case kilometers = "Kilometers"
    case miles = "Miles"
}
```

### 21. PaceUnit
```swift
enum PaceUnit: String, Codable {
    case minPerKm = "MinPerKm"
    case minPerMile = "MinPerMile"
}
```

### 22. TemperatureUnit
```swift
enum TemperatureUnit: String, Codable {
    case celsius = "Celsius"
    case fahrenheit = "Fahrenheit"
}
```

### 23. ElevationUnit
```swift
enum ElevationUnit: String, Codable {
    case meters = "Meters"
    case feet = "Feet"
}
```

### 24. WeightUnit
```swift
enum WeightUnit: String, Codable {
    case kilograms = "Kilograms"
    case pounds = "Pounds"
}
```

### 25. HeightUnit
```swift
enum HeightUnit: String, Codable {
    case centimeters = "Centimeters"
    case feetInches = "FeetInches"
}
```

## Third-Party Integrations

### 1. Apple Health
```swift
protocol AppleHealthService {
    func requestAuthorization()
    func readHeartRateData(from startDate: Date, to endDate: Date) -> [HeartRateSample]
    func readWorkoutData(from startDate: Date, to endDate: Date) -> [HKWorkout]
    func readStepCount(from startDate: Date, to endDate: Date) -> [StepCount]
    func readSleepData(from startDate: Date, to endDate: Date) -> [SleepData]
    func writeWorkoutData(_ workout: HKWorkout)
    func writeHeartRateData(_ heartRate: HeartRateSample)
}
```

### 2. Social APIs
```swift
protocol SocialAPI {
    func fetchFriends() -> [User]
    func fetchFriendRuns(friendId: UUID) -> [Run]
    func fetchChallenges() -> [Challenge]
    func createChallenge(_ challenge: Challenge) -> Challenge
    func joinChallenge(_ challengeId: UUID)
    func leaveChallenge(_ challengeId: UUID)
    func shareRun(_ runId: UUID, message: String, platforms: [SocialPlatform])
    func reactToRun(_ runId: UUID, reaction: Reaction)
    func commentOnRun(_ runId: UUID, comment: String)
}
```

### 3. Weather API
```swift
protocol WeatherAPI {
    func getCurrentWeather(latitude: Double, longitude: Double) -> WeatherData
    func getForecast(latitude: Double, longitude: Double, days: Int) -> [WeatherData]
    func getHistoricalWeather(latitude: Double, longitude: Double, date: Date) -> WeatherData
}
```

### 4. GPS/Location Services
```swift
protocol LocationService {
    func requestLocationAuthorization()
    func startLocationUpdates()
    func stopLocationUpdates()
    func getCurrentLocation() -> CLLocation?
    func getRoute(from start: CLLocation, to end: CLLocation) -> [CLLocation]
    func calculateDistance(from start: CLLocation, to end: CLLocation) -> Double
    func calculatePace(distance: Double, duration: TimeInterval) -> Double
}
```

## Internal Modules

### 1. Database Service
```swift
protocol DatabaseService {
    func saveRun(_ run: Run)
    func getRun(id: UUID) -> Run?
    func getRuns(for userId: UUID, limit: Int, offset: Int) -> [Run]
    func getRuns(for userId: UUID, fromDate: Date, toDate: Date) -> [Run]
    func deleteRun(id: UUID)
    func updateRun(_ run: Run)
    func saveTrainingPlan(_ plan: TrainingPlan)
    func getTrainingPlan(id: UUID) -> TrainingPlan?
    func getTrainingPlans(for userId: UUID) -> [TrainingPlan]
    func deleteTrainingPlan(id: UUID)
    func updateTrainingPlan(_ plan: TrainingPlan)
    func saveUser(_ user: User)
    func getUser(id: UUID) -> User?
    func getUserByEmail(_ email: String) -> User?
    func updateUser(_ user: User)
}
```

### 2. Sync Service
```swift
protocol SyncService {
    func syncRuns(to cloud: Bool)
    func syncRuns(from cloud: Bool)
    func syncTrainingPlans(to cloud: Bool)
    func syncTrainingPlans(from cloud: Bool)
    func syncUserData(to cloud: Bool)
    func syncUserData(from cloud: Bool)
    func syncAll()
    func isSyncing() -> Bool
    func getSyncStatus() -> SyncStatus
}
```

### 3. Analytics Service
```swift
protocol AnalyticsService {
    func trackEvent(_ event: String, parameters: [String: Any]?)
    func trackScreen(_ screen: String)
    func trackRun(_ run: Run)
    func trackWorkout(_ workout: Workout)
    func trackTrainingPlan(_ plan: TrainingPlan)
    func trackError(_ error: Error)
    func trackCrash(_ crash: Crash)
}
```

### 4. Notification Service
```swift
protocol NotificationService {
    func requestNotificationAuthorization()
    func scheduleWorkoutReminder(_ workout: Workout, date: Date)
    func scheduleTrainingPlanReminder(_ plan: TrainingPlan)
    func scheduleWeeklySummary()
    func scheduleMonthlySummary()
    func cancelNotification(_ identifier: String)
    func cancelAllNotifications()
}
```

### 5. Audio Service
```swift
protocol AudioService {
    func playAudio(_ audio: AudioFile)
    func playVoiceCue(_ cue: VoiceCue)
    func stopAudio()
    func pauseAudio()
    func resumeAudio()
    func setVolume(_ volume: Float)
}
```

### 6. Voice Cue
```swift
enum VoiceCue: String {
    case startRun = "StartRun"
    case pauseRun = "PauseRun"
    case resumeRun = "ResumeRun"
    case finishRun = "FinishRun"
    case mileSplit = "MileSplit"
    case kilometerSplit = "KilometerSplit"
    case targetPace = "TargetPace"
    case currentPace = "CurrentPace"
    case distance = "Distance"
    case duration = "Duration"
    case heartRate = "HeartRate"
    case elevation = "Elevation"
}
```

## API Endpoints

### 1. User Management
```swift
// POST /api/users
// Create a new user
// Request body: User
// Response: User with ID

// GET /api/users/{userId}
// Get user details
// Response: User

// PUT /api/users/{userId}
// Update user details
// Request body: User
// Response: Updated User

// DELETE /api/users/{userId}
// Delete user account
// Response: Success/Failure
```

### 2. Run Management
```swift
// POST /api/users/{userId}/runs
// Create a new run
// Request body: Run
// Response: Created Run

// GET /api/users/{userId}/runs
// Get user runs
// Query parameters: limit, offset, fromDate, toDate
// Response: [Run]

// GET /api/users/{userId}/runs/{runId}
// Get specific run details
// Response: Run

// PUT /api/users/{userId}/runs/{runId}
// Update run details
// Request body: Run
// Response: Updated Run

// DELETE /api/users/{userId}/runs/{runId}
// Delete a run
// Response: Success/Failure
```

### 3. Training Plan Management
```swift
// POST /api/users/{userId}/training-plans
// Create a new training plan
// Request body: TrainingPlan
// Response: Created TrainingPlan

// GET /api/users/{userId}/training-plans
// Get user training plans
// Response: [TrainingPlan]

// GET /api/users/{userId}/training-plans/{planId}
// Get specific training plan details
// Response: TrainingPlan

// PUT /api/users/{userId}/training-plans/{planId}
// Update training plan
// Request body: TrainingPlan
// Response: Updated TrainingPlan

// DELETE /api/users/{userId}/training-plans/{planId}
// Delete training plan
// Response: Success/Failure
```

### 4. Social Features
```swift
// GET /api/users/{userId}/friends
// Get user's friends
// Response: [User]

// POST /api/users/{userId}/friends
// Add a friend
// Request body: FriendRequest
// Response: Success/Failure

// GET /api/users/{userId}/friend-requests
// Get friend requests
// Response: [FriendRequest]

// POST /api/users/{userId}/friend-requests/{requestId}/accept
// Accept friend request
// Response: Success/Failure

// POST /api/users/{userId}/friend-requests/{requestId}/decline
// Decline friend request
// Response: Success/Failure

// GET /api/users/{userId}/runs/shared
// Get shared runs from friends
// Response: [Run]

// POST /api/users/{userId}/runs/{runId}/share
// Share a run
// Request body: ShareRequest
// Response: Success/Failure

// POST /api/users/{userId}/runs/{runId}/reactions
// Add reaction to run
// Request body: Reaction
// Response: Success/Failure

// POST /api/users/{userId}/runs/{runId}/comments
// Add comment to run
// Request body: Comment
// Response: Success/Failure
```

### 5. Challenges
```swift
// GET /api/challenges
// Get available challenges
// Response: [Challenge]

// GET /api/users/{userId}/challenges
// Get user's challenges
// Response: [Challenge]

// POST /api/users/{userId}/challenges
// Join a challenge
// Request body: ChallengeJoinRequest
// Response: Success/Failure

// POST /api/users/{userId}/challenges/{challengeId}/leave
// Leave a challenge
// Response: Success/Failure

// GET /api/challenges/{challengeId}/leaderboard
// Get challenge leaderboard
// Response: [LeaderboardEntry]
```

## Error Handling

### 1. Error Codes
```swift
enum ErrorCode: String {
    case invalidRequest = "INVALID_REQUEST"
    case resourceNotFound = "RESOURCE_NOT_FOUND"
    case authenticationFailed = "AUTHENTICATION_FAILED"
    case authorizationFailed = "AUTHORIZATION_FAILED"
    case validationFailed = "VALIDATION_FAILED"
    case conflict = "CONFLICT"
    case serverError = "SERVER_ERROR"
    case networkError = "NETWORK_ERROR"
    case timeout = "TIMEOUT"
}
```

### 2. Error Response
```swift
struct ErrorResponse: Codable {
    let code: ErrorCode
    let message: String
    let details: [String: Any]?
    let timestamp: Date
}
```

## Security

### 1. Authentication
- JWT tokens for API authentication
- OAuth 2.