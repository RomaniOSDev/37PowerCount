//
//  DataManager.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import Foundation
import Combine

class DataManager: ObservableObject {
    static let shared = DataManager()
    
    @Published var measurements: [PowerMeasurement] = []
    @Published var sessions: [PowerSession] = []
    @Published var profile: PowerProfile = PowerProfile()
    @Published var goals: [PowerGoal] = []
    
    private let measurementsKey = "powerMeasurements"
    private let sessionsKey = "powerSessions"
    private let profileKey = "powerProfile"
    private let goalsKey = "powerGoals"
    
    private init() {
        loadData()
    }
    
    func saveMeasurement(_ measurement: PowerMeasurement) {
        measurements.append(measurement)
        saveData()
    }
    
    func deleteMeasurement(_ measurement: PowerMeasurement) {
        measurements.removeAll { $0.id == measurement.id }
        saveData()
    }
    
    func updateMeasurement(_ measurement: PowerMeasurement) {
        if let index = measurements.firstIndex(where: { $0.id == measurement.id }) {
            measurements[index] = measurement
            saveData()
        }
    }
    
    func saveSession(_ session: PowerSession) {
        sessions.append(session)
        saveData()
    }
    
    func updateProfile(_ profile: PowerProfile) {
        self.profile = profile
        saveData()
    }
    
    func saveGoal(_ goal: PowerGoal) {
        if let index = goals.firstIndex(where: { $0.id == goal.id }) {
            goals[index] = goal
        } else {
            goals.append(goal)
        }
        saveData()
    }
    
    func deleteGoal(_ goal: PowerGoal) {
        goals.removeAll { $0.id == goal.id }
        saveData()
    }
    
    func updateGoal(_ goal: PowerGoal) {
        if let index = goals.firstIndex(where: { $0.id == goal.id }) {
            goals[index] = goal
            saveData()
        }
    }
    
    private func saveData() {
        if let measurementsData = try? JSONEncoder().encode(measurements) {
            UserDefaults.standard.set(measurementsData, forKey: measurementsKey)
        }
        if let sessionsData = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(sessionsData, forKey: sessionsKey)
        }
        if let profileData = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(profileData, forKey: profileKey)
        }
        if let goalsData = try? JSONEncoder().encode(goals) {
            UserDefaults.standard.set(goalsData, forKey: goalsKey)
        }
    }
    
    private func loadData() {
        if let measurementsData = UserDefaults.standard.data(forKey: measurementsKey),
           let decoded = try? JSONDecoder().decode([PowerMeasurement].self, from: measurementsData) {
            measurements = decoded
        }
        if let sessionsData = UserDefaults.standard.data(forKey: sessionsKey),
           let decoded = try? JSONDecoder().decode([PowerSession].self, from: sessionsData) {
            sessions = decoded
        }
        if let profileData = UserDefaults.standard.data(forKey: profileKey),
           let decoded = try? JSONDecoder().decode(PowerProfile.self, from: profileData) {
            profile = decoded
        }
        if let goalsData = UserDefaults.standard.data(forKey: goalsKey),
           let decoded = try? JSONDecoder().decode([PowerGoal].self, from: goalsData) {
            goals = decoded
        }
    }
}

