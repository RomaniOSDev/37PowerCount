//
//  AnalysisViewModel.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import Foundation
import Combine
import SwiftUI

class AnalysisViewModel: ObservableObject {
    @Published var selectedExercise: ExerciseType?
    @Published var dateRange: DateInterval?
    @Published var analysis: PowerAnalysis?
    
    private let dataManager = DataManager.shared
    
    var measurements: [PowerMeasurement] {
        dataManager.measurements
    }
    
    var filteredMeasurements: [PowerMeasurement] {
        var filtered = measurements
        
        if let exercise = selectedExercise {
            filtered = filtered.filter { $0.exercise == exercise }
        }
        
        if let range = dateRange {
            filtered = filtered.filter { range.contains($0.date) }
        }
        
        return filtered.sorted { $0.date < $1.date }
    }
    
    func performAnalysis() {
        let measurementsToAnalyze = filteredMeasurements
        guard !measurementsToAnalyze.isEmpty else {
            analysis = nil
            return
        }
        
        analysis = PowerAnalyzer.analyzeTrend(measurements: measurementsToAnalyze)
    }
    
    func getPowerByExercise() -> [ExerciseType: [Double]] {
        var result: [ExerciseType: [Double]] = [:]
        
        for exercise in ExerciseType.allCases {
            let exerciseMeasurements = measurements.filter { $0.exercise == exercise }
            let powers = exerciseMeasurements.compactMap { $0.powerInWatts }
            if !powers.isEmpty {
                result[exercise] = powers
            }
        }
        
        return result
    }
    
    func getPowerByDate() -> [(date: Date, power: Double)] {
        filteredMeasurements.compactMap { measurement in
            guard let power = measurement.powerInWatts else { return nil }
            return (date: measurement.date, power: power)
        }
    }
    
    func getTrendPercentage() -> Double? {
        guard let analysis = analysis else { return nil }
        
        let measurements = filteredMeasurements
        guard measurements.count >= 2 else { return nil }
        
        let sorted = measurements.sorted { $0.date < $1.date }
        let firstPower = sorted.first?.powerInWatts ?? 0
        let lastPower = sorted.last?.powerInWatts ?? 0
        
        guard firstPower > 0 else { return nil }
        
        return ((lastPower - firstPower) / firstPower) * 100
    }
}


