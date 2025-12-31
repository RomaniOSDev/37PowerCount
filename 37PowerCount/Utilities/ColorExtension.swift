//
//  ColorExtension.swift
//  37PowerCount
//
//  Created by Роман Главацкий on 24.12.2025.
//

import SwiftUI

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    // App color palette
    static let appBackground = Color(hex: "FFFFFF")
    static let appAccent = Color(hex: "FF3C00")
    static let appTextPrimary = Color(hex: "000000")
    static let appTextSecondary = Color(hex: "666666")
    static let appElementBackground = Color(hex: "F5F5F5")
    static let appPositive = Color(hex: "00C853")
    static let appNegative = Color(hex: "FF1744")
    static let appNeutral = Color(hex: "2196F3")
}


