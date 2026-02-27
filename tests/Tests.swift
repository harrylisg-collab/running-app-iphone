import XCTest
@testable import RunningApp

class RunTrackerTests: XCTestCase {
    var runTracker: RunTracker!

    override func setUp() {
        super.setUp()
        runTracker = RunTracker()
    }

    override func tearDown() {
        runTracker = nil
        super.tearDown()
    }

    func testRunTrackerInitialization() {
        XCTAssertNotNil(runTracker)
        XCTAssertEqual(runTracker.currentPace, 0.0)
        XCTAssertEqual(runTracker.distance, 0.0)
        XCTAssertEqual(runTracker.duration, 0.0)
        XCTAssertEqual(runTracker.heartRate, 0.0)
        XCTAssertFalse(runTracker.isRunning)
    }

    func testStartRun() {
        runTracker.startRun()
        XCTAssertTrue(runTracker.isRunning)
        XCTAssertNotNil(runTracker.startDate)
        XCTAssertEqual(runTracker.distance, 0.0)
        XCTAssertEqual(runTracker.duration, 0.0)
        XCTAssertEqual(runTracker.currentPace, 0.0)
    }

    func testPauseRun() {
        runTracker.startRun()
        runTracker.pauseRun()
        XCTAssertFalse(runTracker.isRunning)
    }

    func testResumeRun() {
        runTracker.startRun()
        runTracker.pauseRun()
        runTracker.resumeRun()
        XCTAssertTrue(runTracker.isRunning)
    }

    func testEndRun() {
        runTracker.startRun()
        
        // Simulate some distance
        let location1 = CLLocation(latitude: 0, longitude: 0)
        let location2 = CLLocation(latitude: 0, longitude: 0.001) // ~111m
        
        runTracker.locationManager(runTracker.locationManager, didUpdateLocations: [location1, location2])
        
        let summary = runTracker.endRun()
        
        XCTAssertFalse(runTracker.isRunning)
        XCTAssertNotNil(summary)
        XCTAssertEqual(summary.distance, 0.001) // ~1km
        XCTAssertGreaterThan(summary.duration, 0)
    }

    func testDistanceCalculation() {
        runTracker.startRun()
        
        let location1 = CLLocation(latitude: 0, longitude: 0)
        let location2 = CLLocation(latitude: 0, longitude: 0.001) // ~111m
        let location3 = CLLocation(latitude: 0, longitude: 0.002) // ~222m
        
        runTracker.locationManager(runTracker.locationManager, didUpdateLocations: [location1, location2, location3])
        
        let summary = runTracker.endRun()
        
        XCTAssertEqual(summary.distance, 0.002, accuracy: 0.0001) // ~2km
    }

    func testPaceCalculation() {
        runTracker.startRun()
        
        // Simulate 5 minutes of running
        for _ in 0..<300 {
            runTracker.locationManager(runTracker.locationManager, didUpdateLocations: [CLLocation(latitude: 0, longitude: 0.00001)])
            runTracker.calculateMetrics()
        }
        
        let summary = runTracker.endRun()
        
        XCTAssertGreaterThan(summary.avgPace, 0)
    }
}

class TrainingManagerTests: XCTestCase {
    var trainingManager: TrainingManager!

    override func setUp() {
        super.setUp()
        trainingManager = TrainingManager()
    }

    override func tearDown() {
        trainingManager = nil
        super.tearDown()
    }

    func testTrainingManagerInitialization() {
        XCTAssertNotNil(trainingManager)
        XCTAssertGreaterThan(trainingManager.plans.count, 0)
    }

    func testGetPlan() {
        let plan = trainingManager.getPlan(for: .couchTo5K)
        XCTAssertNotNil(plan)
        XCTAssertEqual(plan?.goal, .couchTo5K)
    }

    func testGetWorkout() {
        let plan = trainingManager.getPlan(for: .couchTo5K)
        XCTAssertNotNil(plan)
        
        let workout = trainingManager.getWorkout(for: plan!.id, week: 1, day: 1)
        XCTAssertNotNil(workout)
        XCTAssertEqual(workout?.day, 1)
    }
}

class DataSyncManagerTests: XCTestCase {
    var dataSyncManager: DataSyncManager!

    override func setUp() {
        super.setUp()
        dataSyncManager = DataSyncManager()
    }

    override func tearDown() {
        dataSyncManager = nil
        super.tearDown()
    }

    func testDataSyncManagerInitialization() {
        XCTAssertNotNil(dataSyncManager)
        XCTAssertNil(dataSyncManager.lastSyncDate)
        XCTAssertFalse(dataSyncManager.isSyncing)
        XCTAssertNil(dataSyncManager.syncError)
    }

    func testRequestHealthPermissions() async throws {
        let expectation = XCTestExpectation(description: "Health permissions granted")
        
        Task {
            do {
                try await dataSyncManager.requestHealthPermissions()
                expectation.fulfill()
            } catch {
                XCTFail("Health permissions request failed: \(error)")
            }
        }
        
        wait(for: [expectation], timeout: 5.0)
    }

    func testUploadRun() async throws {
        let run = RunSummary(
            date: Date(),
            distance: 5.0,
            duration: 1800,
            avgPace: 6.0,
            heartRateAvg: 140
        )

        let expectation = XCTestExpectation(description: "Run uploaded successfully")

        Task {
            do {
                try await dataSyncManager.uploadRun(run)
                expectation.fulfill()
            } catch {
                XCTFail("Run upload failed: \(error)")
            }
        }

        wait(for: [expectation], timeout: 10.0)
    }
}

class SocialManagerTests: XCTestCase {
    var socialManager: SocialManager!

    override func setUp() {
        super.setUp()
        socialManager = SocialManager()
    }

    override func tearDown() {
        socialManager = nil
        super.tearDown()
    }

    func testSocialManagerInitialization() {
        XCTAssertNotNil(socialManager)
        XCTAssertFalse(socialManager.isSharing)
        XCTAssertNil(socialManager.shareError)
    }

    func testFormatDuration() {
        let duration = 3661.0 // 1h 1m 1s
        let formatted = socialManager.formatDuration(duration)
        XCTAssertEqual(formatted, "01:01:01")

        let shortDuration = 65.0 // 1m 5s
        let shortFormatted = socialManager.formatDuration(shortDuration)
        XCTAssertEqual(shortFormatted, "01:05")
    }

    func testFormatPace() {
        let pace = 5.5
        let formatted = socialManager.formatPace(pace)
        XCTAssertEqual(formatted, "5.50 min/km")
    }
}