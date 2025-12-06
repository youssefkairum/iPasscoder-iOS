//
//  PasswordGenerator.swift
//  iPasscoder
//
//  Created by Youssef Keram on 5/30/25.
//
// iPasscoder/Core_Generator/PasswordGenerator.swift

import Foundation
import SwiftUI
import Security

// MARK: - Password Strength Logic
enum PasswordStrength: String {
    case veryWeak    // gray
    case weak        // green
    case moderate    // yellow
    case veryStrong  // red

    var color: Color {
        switch self {
        case .veryWeak:   return .gray
        case .weak:       return .green
        case .moderate:   return .yellow
        case .veryStrong: return .red
        }
    }
}

struct PasswordStrengthEvaluator {
    static func evaluate(password: String) -> PasswordStrength {
        let lengthOK = password.count >= 12
        let hasUpper = password.rangeOfCharacter(from: .uppercaseLetters) != nil
        let hasDigit = password.rangeOfCharacter(from: .decimalDigits) != nil
        let hasSymbol = password.rangeOfCharacter(from: CharacterSet(charactersIn: "!@#$%^&*()_+-=[]{}|;:,.<>?")) != nil // Expanded symbol set for evaluation

        let passedChecks = [lengthOK, hasUpper, hasDigit, hasSymbol].filter { $0 }.count

        switch passedChecks {
        case 4: return .veryStrong   // red
        case 3: return .moderate     // yellow
        case 2: return .weak         // green
        default: return .veryWeak    // gray
        }
    }
}

struct PasswordGenerator {
    let includeSymbols: Bool
    let includeUppercase: Bool
    let length: Int
    
    // --- IMPROVEMENT: Expanded character sets ---
    private let lowercase = "abcdefghijklmnopqrstuvwxyz"
    private let uppercase = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    private let numbers = "0123456789"
    // Expanded symbol set for better security
    private let symbols = "!@#$%^&*()_+-=[]{}|;:,.<>?"
    
    // --- IMPROVEMENT: Logic to guarantee character types ---
    func generate() -> String {
        guard length > 0 else { return "" }
        
        var password: [Character] = []
        var characterPool = lowercase
        var requiredCharacters: [String] = [lowercase, numbers] // Lowercase and numbers are always required
        
        // Build the full character pool and list of required types
        if includeUppercase {
            characterPool += uppercase
            requiredCharacters.append(uppercase)
        }
        if includeSymbols {
            characterPool += symbols
            requiredCharacters.append(symbols)
        }
        
        // 1. Add at least one character from each required type
        for requiredSet in requiredCharacters {
            if let randomChar = requiredSet.randomElement() {
                password.append(randomChar)
            }
        }
        
        // 2. Fill the rest of the password length with random characters from the full pool
        let remainingLength = length - password.count
        if remainingLength > 0 {
            for _ in 0..<remainingLength {
                if let randomChar = characterPool.randomElement() {
                    password.append(randomChar)
                }
            }
        }
        
        // 3. Shuffle the password to ensure the required characters are not always at the beginning
        password.shuffle()
        
        return String(password)
    }
}
