//
//  CalculatorViewModel.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import Foundation
import Combine
import SwiftUI

class CalculatorViewModel: ObservableObject {
    @Published var selectedExercise: ExerciseType = .squat
    @Published var weight: String = ""
    @Published var velocity: String = ""
    @Published var height: String = ""
    @Published var time: String = ""
    @Published var bodyWeight: String = ""
    @Published var calculatedPower: Double?
    @Published var calculatedRelativePower: Double?
    @Published var calculatedHorsepower: Double?
    @Published var showComparison: Bool = false
    
    private let dataManager = DataManager.shared
    
    var measurements: [PowerMeasurement] {
        dataManager.measurements
    }
    
    var previousResults: [PowerMeasurement] {
        measurements.filter { $0.exercise == selectedExercise }
            .sorted { $0.date > $1.date }
            .prefix(5)
            .map { $0 }
    }
    
    func calculate() {
        guard let weightValue = Double(weight), weightValue > 0 else {
            calculatedPower = nil
            calculatedRelativePower = nil
            calculatedHorsepower = nil
            return
        }
        
        var power: Double?
        
        let ideal = selectedExercise.idealMeasurement
        
        if ideal.hasVelocity, let velocityValue = Double(velocity), velocityValue > 0 {
            power = PowerCalculator.calculatePower(weight: weightValue, velocity: velocityValue)
        } else if ideal.hasHeight, let heightValue = Double(height), let timeValue = Double(time), timeValue > 0 {
            power = PowerCalculator.calculateJumpPower(weight: weightValue, jumpHeight: heightValue, contactTime: timeValue)
        } else if ideal.hasTime, let timeValue = Double(time), timeValue > 0 {
            let work = weightValue * 9.81 * 0.5
            power = work / timeValue
        }
        
        calculatedPower = power
        
        if let power = power {
            if let bodyWeightValue = Double(bodyWeight), bodyWeightValue > 0 {
                calculatedRelativePower = PowerCalculator.calculateRelativePower(absolutePower: power, bodyWeight: bodyWeightValue)
            }
            calculatedHorsepower = PowerCalculator.wattsToHorsepower(watts: power)
        } else {
            calculatedRelativePower = nil
            calculatedHorsepower = nil
        }
    }
    
    func getPowerNorms(for level: PowerClass) -> (min: Double, max: Double) {
        return PowerCalculator.powerNorms(for: selectedExercise, level: level)
    }
    
    func compareWithPrevious() -> (average: Double?, max: Double?, min: Double?) {
        let powers = previousResults.compactMap { $0.powerInWatts }
        guard !powers.isEmpty else { return (nil, nil, nil) }
        return (
            average: powers.reduce(0, +) / Double(powers.count),
            max: powers.max(),
            min: powers.min()
        )
    }
}


