//
//  PowerCalculator.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import Foundation

struct PowerCalculator {
    // Main formula: Power (W) = Force (N) × Velocity (m/s)
    static func calculatePower(weight: Double, velocity: Double) -> Double {
        let force = weight * 9.81 // Newtons (mass × gravitational acceleration)
        return force * velocity
    }
    
    // For vertical jumps: P = (m * g * h) / t
    static func calculateJumpPower(weight: Double, jumpHeight: Double, contactTime: TimeInterval) -> Double {
        guard contactTime > 0 else { return 0 }
        return (weight * 9.81 * jumpHeight) / contactTime
    }
    
    // Relative power (W/kg) - important for explosive exercises
    static func calculateRelativePower(absolutePower: Double, bodyWeight: Double) -> Double {
        guard bodyWeight > 0 else { return 0 }
        return absolutePower / bodyWeight
    }
    
    // Peak power estimation using Sayers formula
    static func estimatePeakPower(bodyWeight: Double, jumpHeight: Double) -> Double {
        // Empirical formula for peak power estimation
        return 60.7 * jumpHeight + 45.3 * bodyWeight - 2055
    }
    
    // Conversion to horsepower
    static func wattsToHorsepower(watts: Double) -> Double {
        return watts / 745.7
    }
    
    // Power norms for different levels (W/kg for vertical jump)
    static func powerNorms(for exercise: ExerciseType, level: PowerClass) -> (min: Double, max: Double) {
        switch (exercise, level) {
        case (.verticalJump, .beginner):
            return (15, 25) // W/kg
        case (.verticalJump, .intermediate):
            return (25, 35)
        case (.verticalJump, .advanced):
            return (35, 45)
        case (.verticalJump, .elite):
            return (45, 55)
        case (.verticalJump, .worldClass):
            return (55, 70)
        case (.squat, .beginner):
            return (800, 1200) // W
        case (.squat, .intermediate):
            return (1200, 1800)
        case (.squat, .advanced):
            return (1800, 2500)
        case (.squat, .elite):
            return (2500, 3200)
        case (.squat, .worldClass):
            return (3200, 4000)
        case (.deadlift, .beginner):
            return (1000, 1500)
        case (.deadlift, .intermediate):
            return (1500, 2200)
        case (.deadlift, .advanced):
            return (2200, 3000)
        case (.deadlift, .elite):
            return (3000, 3800)
        case (.deadlift, .worldClass):
            return (3800, 4500)
        case (.benchPress, .beginner):
            return (600, 900)
        case (.benchPress, .intermediate):
            return (900, 1300)
        case (.benchPress, .advanced):
            return (1300, 1800)
        case (.benchPress, .elite):
            return (1800, 2300)
        case (.benchPress, .worldClass):
            return (2300, 2800)
        default:
            return (0, 0)
        }
    }
}

let powerStandards: [ExerciseType: [(PowerClass, min: Double, max: Double)]] = [
    .verticalJump: [
        (.beginner, 15, 25),
        (.intermediate, 25, 35),
        (.advanced, 35, 45),
        (.elite, 45, 55),
        (.worldClass, 55, 70)
    ],
    .squat: [
        (.beginner, 800, 1200),
        (.intermediate, 1200, 1800),
        (.advanced, 1800, 2500),
        (.elite, 2500, 3200),
        (.worldClass, 3200, 4000)
    ],
    .deadlift: [
        (.beginner, 1000, 1500),
        (.intermediate, 1500, 2200),
        (.advanced, 2200, 3000),
        (.elite, 3000, 3800),
        (.worldClass, 3800, 4500)
    ],
    .benchPress: [
        (.beginner, 600, 900),
        (.intermediate, 900, 1300),
        (.advanced, 1300, 1800),
        (.elite, 1800, 2300),
        (.worldClass, 2300, 2800)
    ]
]


