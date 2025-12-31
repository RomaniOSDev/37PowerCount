//
//  ProfileViewModel.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import Foundation
import Combine
import SwiftUI

class ProfileViewModel: ObservableObject {
    @Published var profile: PowerProfile
    
    private let dataManager = DataManager.shared
    
    var measurements: [PowerMeasurement] {
        dataManager.measurements
    }
    
    init() {
        self.profile = dataManager.profile
    }
    
    var powerClassification: PowerClass {
        profile.powerClassification
    }
    
    var overallPowerScore: Double {
        profile.overallPowerScore
    }
    
    func updateBaselineMeasurements() {
        var baseline: [String: Double] = [:]
        
        for exercise in ExerciseType.allCases {
            let exerciseMeasurements = measurements.filter { $0.exercise == exercise }
            let powers = exerciseMeasurements.compactMap { $0.powerInWatts }
            if !powers.isEmpty {
                let average = powers.reduce(0, +) / Double(powers.count)
                baseline[exercise.rawValue] = average
            }
        }
        
        profile.baselineMeasurements = baseline
        dataManager.updateProfile(profile)
    }
    
    func updatePersonalBests() {
        var bests: [String: PowerMeasurement] = [:]
        
        for exercise in ExerciseType.allCases {
            let exerciseMeasurements = measurements.filter { $0.exercise == exercise }
            if let best = exerciseMeasurements.max(by: { ($0.powerInWatts ?? 0) < ($1.powerInWatts ?? 0) }) {
                bests[exercise.rawValue] = best
            }
        }
        
        profile.personalBests = bests
        dataManager.updateProfile(profile)
    }
    
    func getPowerByExercise() -> [(exercise: ExerciseType, power: Double)] {
        var result: [(exercise: ExerciseType, power: Double)] = []
        
        for exercise in ExerciseType.allCases {
            let exerciseMeasurements = measurements.filter { $0.exercise == exercise }
            let powers = exerciseMeasurements.compactMap { $0.powerInWatts }
            if let average = powers.isEmpty ? nil : powers.reduce(0, +) / Double(powers.count) {
                result.append((exercise: exercise, power: average))
            }
        }
        
        return result.sorted { $0.power > $1.power }
    }
    
    func getRecommendations() -> [String] {
        var recommendations: [String] = []
        
        let powerByExercise = getPowerByExercise()
        guard !powerByExercise.isEmpty else {
            return ["Start tracking your power measurements to get personalized recommendations."]
        }
        
        let topExercise = powerByExercise.first?.exercise
        let bottomExercise = powerByExercise.last?.exercise
        
        if let top = topExercise {
            recommendations.append("Your strongest exercise is \(top.rawValue). Maintain this strength.")
        }
        
        if let bottom = bottomExercise, bottom != topExercise {
            recommendations.append("Focus on improving \(bottom.rawValue) to balance your power profile.")
        }
        
        let classification = powerClassification
        recommendations.append("Your current power classification: \(classification.rawValue)")
        
        if classification == .beginner || classification == .intermediate {
            recommendations.append("Continue progressive overload training to reach the next level.")
        }
        
        return recommendations
    }
}


