//
//  MeasurementViewModel.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import Foundation
import Combine
import SwiftUI

class MeasurementViewModel: ObservableObject {
    @Published var currentMeasurement: PowerMeasurement?
    @Published var exerciseType: ExerciseType = .squat
    @Published var weight: String = ""
    @Published var velocity: String = ""
    @Published var height: String = ""
    @Published var time: String = ""
    @Published var reps: String = ""
    @Published var notes: String = ""
    @Published var calculatedPower: Double?
    @Published var calculatedPowerToWeight: Double?
    
    private let dataManager = DataManager.shared
    
    var measurements: [PowerMeasurement] {
        dataManager.measurements
    }
    
    var peakPower: Double? {
        measurements.compactMap { $0.powerInWatts }.max()
    }
    
    var averagePower: Double? {
        let powers = measurements.compactMap { $0.powerInWatts }
        guard !powers.isEmpty else { return nil }
        return powers.reduce(0, +) / Double(powers.count)
    }
    
    func calculatePower() {
        guard let weightValue = Double(weight), weightValue > 0 else {
            calculatedPower = nil
            calculatedPowerToWeight = nil
            return
        }
        
        var power: Double?
        
        if let velocityValue = Double(velocity), velocityValue > 0 {
            power = PowerCalculator.calculatePower(weight: weightValue, velocity: velocityValue)
        } else if let heightValue = Double(height), let timeValue = Double(time), timeValue > 0 {
            power = PowerCalculator.calculateJumpPower(weight: weightValue, jumpHeight: heightValue, contactTime: timeValue)
        } else if let timeValue = Double(time), timeValue > 0 {
            let work = weightValue * 9.81 * 0.5
            power = work / timeValue
        }
        
        calculatedPower = power
        if let power = power, weightValue > 0 {
            calculatedPowerToWeight = power / weightValue
        } else {
            calculatedPowerToWeight = nil
        }
    }
    
    func saveMeasurement() {
        guard let weightValue = Double(weight), weightValue > 0 else { return }
        
        let velocityValue = Double(velocity)
        let heightValue = Double(height)
        let timeValue = Double(time)
        let repsValue = Int(reps)
        
        var measurement = PowerMeasurement(
            exercise: exerciseType,
            weight: weightValue,
            velocity: velocityValue,
            height: heightValue,
            time: timeValue,
            date: Date(),
            calculatedPower: calculatedPower,
            reps: repsValue
        )
        
        dataManager.saveMeasurement(measurement)
        
        // Reset form
        resetForm()
    }
    
    func resetForm() {
        weight = ""
        velocity = ""
        height = ""
        time = ""
        reps = ""
        notes = ""
        calculatedPower = nil
        calculatedPowerToWeight = nil
    }
    
    func deleteMeasurement(_ measurement: PowerMeasurement) {
        dataManager.deleteMeasurement(measurement)
    }
    
    func getMeasurements(for exercise: ExerciseType) -> [PowerMeasurement] {
        measurements.filter { $0.exercise == exercise }
    }
    
    func getRecentMeasurements(limit: Int = 5) -> [PowerMeasurement] {
        Array(measurements.sorted { $0.date > $1.date }.prefix(limit))
    }
}


