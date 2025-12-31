//
//  GoalsViewModel.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import Foundation
import Combine
import SwiftUI

class GoalsViewModel: ObservableObject {
    @Published var goals: [PowerGoal] = []
    
    private let dataManager = DataManager.shared
    
    init() {
        goals = dataManager.goals
    }
    
    var activeGoals: [PowerGoal] {
        goals.filter { !$0.isCompleted }
    }
    
    var completedGoals: [PowerGoal] {
        goals.filter { $0.isCompleted }
    }
    
    func addGoal(exercise: ExerciseType, targetPower: Double, targetDate: Date, notes: String? = nil) {
        let goal = PowerGoal(
            exercise: exercise,
            targetPower: targetPower,
            targetDate: targetDate,
            notes: notes
        )
        dataManager.saveGoal(goal)
        goals = dataManager.goals
    }
    
    func updateGoal(_ goal: PowerGoal) {
        dataManager.updateGoal(goal)
        goals = dataManager.goals
    }
    
    func deleteGoal(_ goal: PowerGoal) {
        dataManager.deleteGoal(goal)
        goals = dataManager.goals
    }
    
    func completeGoal(_ goal: PowerGoal) {
        var updatedGoal = goal
        updatedGoal.isCompleted = true
        updatedGoal.completedDate = Date()
        updateGoal(updatedGoal)
    }
    
    func getProgress(for goal: PowerGoal) -> Double {
        let exerciseMeasurements = dataManager.measurements.filter { $0.exercise == goal.exercise }
        guard let bestPower = exerciseMeasurements.compactMap({ $0.powerInWatts }).max() else {
            return 0.0
        }
        
        let progress = bestPower / goal.targetPower
        return min(progress, 1.0)
    }
    
    func getCurrentPower(for goal: PowerGoal) -> Double? {
        let exerciseMeasurements = dataManager.measurements.filter { $0.exercise == goal.exercise }
        return exerciseMeasurements.compactMap { $0.powerInWatts }.max()
    }
    
    func checkAndCompleteGoals() {
        for goal in activeGoals {
            if let currentPower = getCurrentPower(for: goal), currentPower >= goal.targetPower {
                completeGoal(goal)
            }
        }
    }
}


