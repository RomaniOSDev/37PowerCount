//
//  ExerciseStatisticsViewModel.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import Foundation
import Combine
import SwiftUI

class ExerciseStatisticsViewModel: ObservableObject {
    private let dataManager = DataManager.shared
    
    func getStatistics(for exercise: ExerciseType) -> ExerciseStatistics {
        let measurements = dataManager.measurements.filter { $0.exercise == exercise }
        return ExerciseStatistics(exercise: exercise, measurements: measurements)
    }
    
    func getAllExerciseStatistics() -> [ExerciseStatistics] {
        return ExerciseType.allCases.map { exercise in
            getStatistics(for: exercise)
        }.filter { $0.totalMeasurements > 0 }
    }
    
    func getPowerByDate(for exercise: ExerciseType) -> [(date: Date, power: Double)] {
        let measurements = dataManager.measurements
            .filter { $0.exercise == exercise }
            .sorted { $0.date < $1.date }
        
        return measurements.compactMap { measurement in
            guard let power = measurement.powerInWatts else { return nil }
            return (date: measurement.date, power: power)
        }
    }
    
    func getComparisonWithNorms(for exercise: ExerciseType) -> (current: Double?, min: Double, max: Double, level: PowerClass)? {
        let stats = getStatistics(for: exercise)
        return stats.comparisonWithNorms
    }
}


