//
//  PowerGoal.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import Foundation

struct PowerGoal: Identifiable, Codable {
    let id: UUID
    var exercise: ExerciseType
    var targetPower: Double // Target power in watts
    var targetDate: Date
    var isCompleted: Bool
    var completedDate: Date?
    var notes: String?
    
    init(id: UUID = UUID(), exercise: ExerciseType, targetPower: Double, targetDate: Date, isCompleted: Bool = false, completedDate: Date? = nil, notes: String? = nil) {
        self.id = id
        self.exercise = exercise
        self.targetPower = targetPower
        self.targetDate = targetDate
        self.isCompleted = isCompleted
        self.completedDate = completedDate
        self.notes = notes
    }
    
    var progress: Double {
        // Progress from 0.0 to 1.0
        return min(currentProgress, 1.0)
    }
    
    var currentProgress: Double {
        // This will be calculated based on current measurements
        // For now, return 0, will be updated by ViewModel
        return 0.0
    }
    
    var progressPercentage: Int {
        return Int(progress * 100)
    }
    
    var daysRemaining: Int {
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: Date(), to: targetDate).day ?? 0
        return max(0, days)
    }
    
    var isOverdue: Bool {
        return !isCompleted && Date() > targetDate
    }
}

struct ExerciseStatistics: Identifiable {
    let id: UUID
    let exercise: ExerciseType
    var measurements: [PowerMeasurement]
    
    var bestPower: Double? {
        measurements.compactMap { $0.powerInWatts }.max()
    }
    
    var averagePower: Double? {
        let powers = measurements.compactMap { $0.powerInWatts }
        guard !powers.isEmpty else { return nil }
        return powers.reduce(0, +) / Double(powers.count)
    }
    
    var minPower: Double? {
        measurements.compactMap { $0.powerInWatts }.min()
    }
    
    var totalMeasurements: Int {
        measurements.count
    }
    
    var trend: PowerTrend {
        guard measurements.count >= 3 else { return .stable }
        let sorted = measurements.sorted { $0.date < $1.date }
        let powers = sorted.compactMap { $0.powerInWatts }
        guard powers.count >= 3 else { return .stable }
        
        let firstHalf = Array(powers.prefix(powers.count / 2))
        let secondHalf = Array(powers.suffix(powers.count / 2))
        
        let firstAvg = firstHalf.reduce(0, +) / Double(firstHalf.count)
        let secondAvg = secondHalf.reduce(0, +) / Double(secondHalf.count)
        
        let change = ((secondAvg - firstAvg) / firstAvg) * 100
        
        if abs(change) < 5 {
            return .stable
        } else if change > 0 {
            return .increasing
        } else {
            return .decreasing
        }
    }
    
    var powerClass: PowerClass {
        guard let avg = averagePower else { return .beginner }
        switch avg {
        case ..<1000: return .beginner
        case 1000..<2000: return .intermediate
        case 2000..<3000: return .advanced
        case 3000..<4000: return .elite
        default: return .worldClass
        }
    }
    
    var comparisonWithNorms: (current: Double?, min: Double, max: Double, level: PowerClass)? {
        guard let avg = averagePower else { return nil }
        let norms = PowerCalculator.powerNorms(for: exercise, level: powerClass)
        return (current: avg, min: norms.min, max: norms.max, level: powerClass)
    }
    
    init(id: UUID = UUID(), exercise: ExerciseType, measurements: [PowerMeasurement]) {
        self.id = id
        self.exercise = exercise
        self.measurements = measurements
    }
}

