import Foundation
import CloudKit
import HealthKit

class DataSyncManager: ObservableObject {
    private let healthStore = HKHealthStore()
    private let privateDB = CKContainer.default().privateCloudDatabase

    @Published var lastSyncDate: Date?
    @Published var isSyncing = false
    @Published var syncError: String?

    func requestHealthPermissions() async throws {
        try await withCheckedThrowingContinuation { cont in
            let typesToRead: Set<HKObjectType> = [
                HKObjectType.quantityType(forIdentifier: .heartRate)!,
                HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
                HKObjectType.workoutType()
            ]
            healthStore.requestAuthorization(toShare: nil, read: typesToRead) { success, error in
                if let error = error {
                    cont.resume(throwing: error)
                } else if success {
                    cont.resume(returning: ())
                } else {
                    cont.resume(throwing: NSError(domain: "DataSync", code: 1, userInfo: [NSLocalizedDescriptionKey: "HealthKit authorization denied"]))
                }
            }
        }
    }

    func uploadRun(_ run: RunSummary) async throws {
        let record = CKRecord(recordType: "Run")
        record["date"] = run.date as CKRecordValue
        record["distance"] = run.distance as CKRecordValue
        record["duration"] = run.duration as CKRecordValue
        record["avgPace"] = run.avgPace as CKRecordValue
        record["heartRateAvg"] = run.heartRateAvg as CKRecordValue

        try await withCheckedThrowingContinuation { cont in
            privateDB.save(record) { savedRecord, error in
                if let error = error {
                    cont.resume(throwing: error)
                } else {
                    DispatchQueue.main.async {
                        self.lastSyncDate = Date()
                    }
                    cont.resume(returning: ())
                }
            }
        }
    }

    func fetchAllRuns() async throws -> [RunSummary] {
        let query = CKQuery(recordType: "Run", predicate: NSPredicate(value: true))
        var results: [RunSummary] = []

        return try await withCheckedThrowingContinuation { cont in
            let operation = CKQueryOperation(query: query)
            var fetchedRecords: [CKRecord] = []

            operation.recordFetchedBlock = { record in
                fetchedRecords.append(record)
            }
            operation.queryCompletionBlock = { cursor, error in
                if let error = error {
                    cont.resume(throwing: error)
                    return
                }
                results = fetchedRecords.map { record in
                    RunSummary(
                        id: UUID(), // CKRecord ID not used directly
                        date: record["date"] as? Date ?? Date(),
                        distance: record["distance"] as? Double ?? 0,
                        duration: record["duration"] as? Double ?? 0,
                        avgPace: record["avgPace"] as? Double ?? 0,
                        heartRateAvg: record["heartRateAvg"] as? Double ?? 0
                    )
                }
                cont.resume(returning: results)
            }
            privateDB.add(operation)
        }
    }

    func backupToCloud(completion: ((Error?) -> Void)? = nil) {
        Task {
            do {
                try await uploadRunsToCloud()
                DispatchQueue.main.async {
                    self.lastSyncDate = Date()
                    completion?(nil)
                }
            } catch {
                DispatchQueue.main.async {
                    self.syncError = error.localizedDescription
                    completion?(error)
                }
            }
        }
    }

    private func uploadRunsToCloud() async throws {
        // In a real app, fetch unsynced runs and upload them
        // This is a placeholder implementation
        try await Task.sleep(nanoseconds: 500_000_000) // simulate network delay
    }

    func restoreFromCloud(completion: ((Error?) -> Void)? = nil) {
        Task {
            do {
                let runs = try await fetchAllRuns()
                // Save to local storage (Core Data/Realm)
                DispatchQueue.main.async {
                    completion?(nil)
                }
            } catch {
                DispatchQueue.main.async {
                    self.syncError = error.localizedDescription
                    completion?(error)
                }
            }
        }
    }
}
