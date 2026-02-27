import Foundation

struct TrainingPlan: Identifiable, Codable {
    let id: UUID
    var name: String
    var description: String
    var weeks: [Week]
    var goal: Goal

    enum Goal: String, Codable {
        case couchTo5K = "5K"
        case tenK = "10K"
        case halfMarathon = "Half Marathon"
        case marathon = "Marathon"
        case custom = "Custom"
    }
}

struct Week: Identifiable, Codable {
    let id: UUID
    var number: Int
    var workouts: [Workout]
}

struct Workout: Identifiable, Codable {
    let id: UUID
    var day: Int // 1-7
    var type: WorkoutType
    var description: String
    var targetPaceMin: Double? // min/km
    var targetPaceMax: Double?
    var targetDistance: Double? // km
    var targetDuration: TimeInterval? // seconds
    var notes: String?
}

enum WorkoutType: String, Codable {
    case easy = "Easy Run"
    case tempo = "Tempo Run"
    case interval = "Intervals"
    case longRun = "Long Run"
    case rest = "Rest"
    case crossTraining = "Cross Training"
}

class TrainingManager {
    private(set) var plans: [UUID: TrainingPlan]

    init() {
        plans = [:]
        seedDefaultPlans()
    }

    private func seedDefaultPlans() {
        // Couch to 5K - 9 weeks
        let c25k = TrainingPlan(
            id: UUID(),
            name: "Couch to 5K",
            description: "From zero to 5K in 9 weeks, 3 runs per week",
            goal: .couchTo5K,
            weeks: generateC25KWeeks()
        )
        plans[c25k.id] = c25k

        // Marathon Prep - 16 weeks
        let marathon = TrainingPlan(
            id: UUID(),
            name: "Marathon Prep",
            description: "16-week marathon training plan with long runs, speed work, and recovery",
            goal: .marathon,
            weeks: generateMarathonWeeks()
        )
        plans[marathon.id] = marathon
    }

    private func generateC25KWeeks() -> [Week] {
        var weeks = [Week]()
        for weekNum in 1...9 {
            let workouts = c25kWorkouts(for: weekNum)
            weeks.append(Week(id: UUID(), number: weekNum, workouts: workouts))
        }
        return weeks
    }

    private func c25kWorkouts(for week: Int) -> [Workout] {
        // Simplified: each week has 3 workouts
        let workoutTypes: [WorkoutType] = [.easy, .interval, .longRun]
        return (1...3).map { i in
            Workout(
                id: UUID(),
                day: i * 2 - 1, // Mon, Wed, Sat
                type: workoutTypes[i-1],
                description: c25kDescription(week: week, type: workoutTypes[i-1]),
                targetDistance: Double(week) * 0.5,
                notes: "Walk as needed"
            )
        }
    }

    private func c25kDescription(week: Int, type: WorkoutType) -> String {
        switch type {
        case .easy: return "Easy run/walk"
        case .interval: return "Interval training"
        case .longRun: return "Longer run"
        default: return "Workout"
        }
    }

    private func generateMarathonWeeks() -> [Week] {
        var weeks = [Week]()
        for weekNum in 1...16 {
            let workouts = marathonWorkouts(for: weekNum)
            weeks.append(Week(id: UUID(), number: weekNum, workouts: workouts))
        }
        return weeks
    }

    private func marathonWorkouts(for week: Int) -> [Workout] {
        var list = [Workout]()
        // Mon: rest
        list.append(Workout(id: UUID(), day: 1, type: .rest, description: "Rest day", notes: "Recovery"))
        // Tue: easy
        list.append(Workout(id: UUID(), day: 2, type: .easy, description: "Easy run 8km", targetDistance: 8))
        // Wed: tempo
        list.append(Workout(id: UUID(), day: 3, type: .tempo, description: "Tempo run 6km at marathon pace", targetDistance: 6, notes: "Warm up and cool down included"))
        // Thu: cross training or rest
        list.append(Workout(id: UUID(), day: 4, type: .crossTraining, description: "Cross training 45min", targetDuration: 2700))
        // Fri: rest
        list.append(Workout(id: UUID(), day: 5, type: .rest, description: "Rest day", notes: "Hydrate"))
        // Sat: easy
        list.append(Workout(id: UUID(), day: 6, type: .easy, description: "Easy run 8km", targetDistance: 8))
        // Sun: long run (increasing)
        let longDist = 16.0 + Double(week) * 0.75
        list.append(Workout(id: UUID(), day: 7, type: .longRun, description: "Long run \(String(format: "%.1f", longDist))km", targetDistance: longDist, notes: "Slow pace, practice nutrition"))
        return list
    }

    func getPlan(for goal: TrainingPlan.Goal) -> TrainingPlan? {
        return plans.values.first { $0.goal == goal }
    }

    func getWorkout(for planId: UUID, week: Int, day: Int) -> Workout? {
        guard let plan = plans[planId],
              let weekObj = plan.weeks.first(where: { $0.number == week }) else {
            return nil
        }
        return weekObj.workouts.first { $0.day == day }
    }
}
