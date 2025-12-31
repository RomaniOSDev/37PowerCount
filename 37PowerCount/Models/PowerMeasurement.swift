//
//  PowerMeasurement.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import Foundation
import SwiftUI

struct PowerMeasurement: Identifiable, Codable {
    let id: UUID
    var exercise: ExerciseType
    var weight: Double // kg
    var velocity: Double? // m/s (if measured)
    var height: Double? // meters (for jumps, throws)
    var time: TimeInterval? // seconds (for execution time)
    var date: Date
    var calculatedPower: Double? // W or W/kg
    var reps: Int?
    
    init(id: UUID = UUID(), exercise: ExerciseType, weight: Double, velocity: Double? = nil, height: Double? = nil, time: TimeInterval? = nil, date: Date = Date(), calculatedPower: Double? = nil, reps: Int? = nil) {
        self.id = id
        self.exercise = exercise
        self.weight = weight
        self.velocity = velocity
        self.height = height
        self.time = time
        self.date = date
        self.calculatedPower = calculatedPower
        self.reps = reps
    }
    
    var powerInWatts: Double? {
        if let velocity = velocity {
            // Power = Force × Velocity
            // Force = mass × acceleration (g = 9.81 m/s² for vertical movements)
            return weight * 9.81 * velocity
        } else if let height = height, let time = time, time > 0 {
            // For vertical jumps: P = m * g * h / t
            return weight * 9.81 * height / time
        } else if let time = time, time > 0 {
            // For strength exercises with known time
            let work = weight * 9.81 * 0.5 // Approximate distance 0.5m
            return work / time
        }
        return nil
    }
    
    var powerToWeightRatio: Double? {
        guard let power = powerInWatts, weight > 0 else { return nil }
        return power / weight // W/kg
    }
}

enum ExerciseType: String, CaseIterable, Codable {
    // Strength exercises
    case squat = "Squat"
    case deadlift = "Deadlift"
    case benchPress = "Bench Press"
    case overheadPress = "Overhead Press"
    case powerClean = "Power Clean"
    
    // Explosive/Plyometric
    case verticalJump = "Vertical Jump"
    case broadJump = "Broad Jump"
    case medicineBallThrow = "Medicine Ball Throw"
    case boxJump = "Box Jump"
    case sprint = "Sprint"
    
    // Other
    case cycling = "Cycling"
    case rowing = "Rowing"
    case other = "Other"
    
    var powerUnit: String {
        switch self {
        case .verticalJump, .broadJump, .boxJump, .sprint:
            return "W/kg" // Relative power is more important
        default:
            return "W" // Absolute power
        }
    }
    
    var idealMeasurement: (hasVelocity: Bool, hasHeight: Bool, hasTime: Bool) {
        switch self {
        case .squat, .deadlift, .benchPress, .overheadPress:
            return (true, false, true) // velocity and time
        case .verticalJump, .boxJump:
            return (false, true, true) // height and time
        case .broadJump:
            return (false, true, false) // only distance
        case .medicineBallThrow:
            return (true, false, false) // throw velocity
        case .sprint:
            return (true, false, true) // velocity and time
        default:
            return (false, false, true) // only time
        }
    }
}

struct PowerSession: Identifiable, Codable {
    let id: UUID
    var date: Date
    var measurements: [PowerMeasurement]
    var focusArea: FocusArea
    var fatigueLevel: Int? // 1-10
    var notes: String?
    
    init(id: UUID = UUID(), date: Date = Date(), measurements: [PowerMeasurement] = [], focusArea: FocusArea = .testing, fatigueLevel: Int? = nil, notes: String? = nil) {
        self.id = id
        self.date = date
        self.measurements = measurements
        self.focusArea = focusArea
        self.fatigueLevel = fatigueLevel
        self.notes = notes
    }
    
    var peakPower: Double? {
        measurements.compactMap { $0.powerInWatts }.max()
    }
    
    var averagePower: Double? {
        let powers = measurements.compactMap { $0.powerInWatts }
        guard !powers.isEmpty else { return nil }
        return powers.reduce(0, +) / Double(powers.count)
    }
    
    var totalVolume: Double {
        measurements.reduce(0) { $0 + ($1.weight * Double($1.reps ?? 1)) }
    }
}

enum FocusArea: String, CaseIterable, Codable {
    case maxPower = "Max Power"
    case powerEndurance = "Power Endurance"
    case explosiveStrength = "Explosive Strength"
    case speedStrength = "Speed Strength"
    case testing = "Testing"
}

struct PowerProfile: Codable {
    var baselineMeasurements: [String: Double] // baseline power indicators by exercise type
    var personalBests: [String: PowerMeasurement] // key is exercise rawValue
    var strengthImbalance: [String: Double] // left/right imbalances
    var powerDecayRate: Double? // % power drop per set
    var optimalRecoveryTime: TimeInterval? // optimal recovery time
    
    init() {
        self.baselineMeasurements = [:]
        self.personalBests = [:]
        self.strengthImbalance = [:]
        self.powerDecayRate = nil
        self.optimalRecoveryTime = nil
    }
    
    var overallPowerScore: Double {
        let scores = baselineMeasurements.values
        guard !scores.isEmpty else { return 0 }
        return scores.reduce(0, +) / Double(scores.count)
    }
    
    var powerClassification: PowerClass {
        switch overallPowerScore {
        case ..<1000: return .beginner
        case 1000..<2000: return .intermediate
        case 2000..<3000: return .advanced
        case 3000..<4000: return .elite
        default: return .worldClass
        }
    }
}

enum PowerClass: String {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
    case elite = "Elite"
    case worldClass = "World Class"
    
    var color: Color {
        switch self {
        case .beginner: return Color(hex: "2196F3")
        case .intermediate: return Color(hex: "00C853")
        case .advanced: return Color(hex: "FF9800")
        case .elite: return Color(hex: "FF3C00")
        case .worldClass: return Color(hex: "9C27B0")
        }
    }
}

struct PowerAnalysis: Identifiable {
    let id: UUID
    var dateRange: DateInterval
    var trend: PowerTrend
    var strengths: [ExerciseType]
    var weaknesses: [ExerciseType]
    var recommendations: [String]
    var predictedPeak: Double?
    
    init(id: UUID = UUID(), dateRange: DateInterval, trend: PowerTrend, strengths: [ExerciseType] = [], weaknesses: [ExerciseType] = [], recommendations: [String] = [], predictedPeak: Double? = nil) {
        self.id = id
        self.dateRange = dateRange
        self.trend = trend
        self.strengths = strengths
        self.weaknesses = weaknesses
        self.recommendations = recommendations
        self.predictedPeak = predictedPeak
    }
}

enum PowerTrend: String {
    case increasing = "Increasing"
    case stable = "Stable"
    case decreasing = "Decreasing"
    case volatile = "Volatile"
    
    var color: Color {
        switch self {
        case .increasing: return Color(hex: "00C853")
        case .stable: return Color(hex: "2196F3")
        case .decreasing: return Color(hex: "FF1744")
        case .volatile: return Color.yellow
        }
    }
}

