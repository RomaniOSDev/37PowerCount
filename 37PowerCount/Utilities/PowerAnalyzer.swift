//
//  PowerAnalyzer.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import Foundation

struct PowerAnalyzer {
    static func analyzeTrend(measurements: [PowerMeasurement]) -> PowerAnalysis {
        let sortedMeasurements = measurements.sorted { $0.date < $1.date }
        
        // Calculate trend
        let trend = calculateTrend(from: sortedMeasurements)
        
        // Identify strengths and weaknesses
        let strengths = identifyStrengths(measurements: measurements)
        let weaknesses = identifyWeaknesses(measurements: measurements)
        
        // Generate recommendations
        let recommendations = generateRecommendations(
            trend: trend,
            strengths: strengths,
            weaknesses: weaknesses
        )
        
        // Predict peak
        let predictedPeak = predictPeakPower(measurements: sortedMeasurements)
        
        let dateRange = DateInterval(
            start: sortedMeasurements.first?.date ?? Date(),
            end: sortedMeasurements.last?.date ?? Date()
        )
        
        return PowerAnalysis(
            dateRange: dateRange,
            trend: trend,
            strengths: strengths,
            weaknesses: weaknesses,
            recommendations: recommendations,
            predictedPeak: predictedPeak
        )
    }
    
    private static func calculateTrend(from measurements: [PowerMeasurement]) -> PowerTrend {
        guard measurements.count >= 3 else { return .stable }
        
        let powers = measurements.compactMap { $0.powerInWatts }
        guard powers.count >= 3 else { return .stable }
        
        // Simple linear regression analysis
        let xValues = Array(0..<powers.count).map { Double($0) }
        let yValues = powers
        
        let sumX = xValues.reduce(0, +)
        let sumY = yValues.reduce(0, +)
        let sumXY = zip(xValues, yValues).map(*).reduce(0, +)
        let sumX2 = xValues.map { $0 * $0 }.reduce(0, +)
        
        let n = Double(powers.count)
        let slope = (n * sumXY - sumX * sumY) / (n * sumX2 - sumX * sumX)
        
        // Coefficient of variation to determine stability
        let mean = sumY / n
        let variance = yValues.map { pow($0 - mean, 2) }.reduce(0, +) / n
        let coefficientOfVariation = sqrt(variance) / mean
        
        if coefficientOfVariation > 0.2 {
            return .volatile
        } else if slope > 10 {
            return .increasing
        } else if slope < -10 {
            return .decreasing
        } else {
            return .stable
        }
    }
    
    private static func identifyStrengths(measurements: [PowerMeasurement]) -> [ExerciseType] {
        // Exercises with power above average
        var exerciseAverages: [ExerciseType: Double] = [:]
        
        for exercise in ExerciseType.allCases {
            let exerciseMeasurements = measurements.filter { $0.exercise == exercise }
            let powers = exerciseMeasurements.compactMap { $0.powerInWatts }
            if !powers.isEmpty {
                exerciseAverages[exercise] = powers.reduce(0, +) / Double(powers.count)
            }
        }
        
        guard !exerciseAverages.isEmpty else { return [] }
        let overallAverage = exerciseAverages.values.reduce(0, +) / Double(exerciseAverages.count)
        
        return exerciseAverages.filter { $0.value > overallAverage * 1.1 }
                              .map { $0.key }
                              .sorted(by: { $0.rawValue < $1.rawValue })
    }
    
    private static func identifyWeaknesses(measurements: [PowerMeasurement]) -> [ExerciseType] {
        var exerciseAverages: [ExerciseType: Double] = [:]
        
        for exercise in ExerciseType.allCases {
            let exerciseMeasurements = measurements.filter { $0.exercise == exercise }
            let powers = exerciseMeasurements.compactMap { $0.powerInWatts }
            if !powers.isEmpty {
                exerciseAverages[exercise] = powers.reduce(0, +) / Double(powers.count)
            }
        }
        
        guard !exerciseAverages.isEmpty else { return [] }
        let overallAverage = exerciseAverages.values.reduce(0, +) / Double(exerciseAverages.count)
        
        return exerciseAverages.filter { $0.value < overallAverage * 0.9 }
                              .map { $0.key }
                              .sorted(by: { $0.rawValue < $1.rawValue })
    }
    
    private static func generateRecommendations(trend: PowerTrend, strengths: [ExerciseType], weaknesses: [ExerciseType]) -> [String] {
        var recommendations: [String] = []
        
        switch trend {
        case .increasing:
            recommendations.append("Great progress! Continue current training approach.")
        case .decreasing:
            recommendations.append("Consider reducing training volume or increasing recovery time.")
        case .volatile:
            recommendations.append("Power output is inconsistent. Focus on technique and consistency.")
        case .stable:
            recommendations.append("Power is stable. Consider progressive overload to continue improvement.")
        }
        
        if !weaknesses.isEmpty {
            let weaknessNames = weaknesses.map { $0.rawValue }.joined(separator: ", ")
            recommendations.append("Focus on improving: \(weaknessNames)")
        }
        
        if !strengths.isEmpty {
            let strengthNames = strengths.map { $0.rawValue }.joined(separator: ", ")
            recommendations.append("Maintain strength in: \(strengthNames)")
        }
        
        return recommendations
    }
    
    private static func predictPeakPower(measurements: [PowerMeasurement]) -> Double? {
        guard measurements.count >= 3 else { return nil }
        
        let sortedMeasurements = measurements.sorted { $0.date < $1.date }
        let powers = sortedMeasurements.compactMap { $0.powerInWatts }
        guard powers.count >= 3 else { return nil }
        
        // Simple linear extrapolation
        let xValues = Array(0..<powers.count).map { Double($0) }
        let yValues = powers
        
        let sumX = xValues.reduce(0, +)
        let sumY = yValues.reduce(0, +)
        let sumXY = zip(xValues, yValues).map(*).reduce(0, +)
        let sumX2 = xValues.map { $0 * $0 }.reduce(0, +)
        
        let n = Double(powers.count)
        let slope = (n * sumXY - sumX * sumY) / (n * sumX2 - sumX * sumX)
        let intercept = (sumY - slope * sumX) / n
        
        // Predict 30 days ahead
        let futureX = Double(powers.count + 30)
        return slope * futureX + intercept
    }
}


