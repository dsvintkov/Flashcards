//
//  AppSettingsStore.swift
//  Flashcards
//
//  Created by Denis Svintkov on 16.07.2026.
//

import Foundation
import Observation

@Observable
final class AppSettingsStore {
    
    // MARK: - Constraints
    static let repetitionStageCountRange = 5...7

    static let repetitionIntervalOptionsInMinutes = [
        Array(stride(from: 10, through: 60, by: 10)),
        Array(1...4).map { $0 * 60 },
        Array(5...8).map { $0 * 60 },
        Array(16...24).map { $0 * 60 },
        Array(2...3).map { $0 * 1_440 },
        Array(4...7).map { $0 * 1_440 },
        Array(14...30).map { $0 * 1_440 }
    ]
    
    
    // MARK: - Storage
    private enum DefaultValue {
        static let theme: AppTheme = .light
        static let allowNotifications = true
        static let repeatLearned = true
        static let repetitionStageCount = 7
        static let intervalsInMinutes = [
            20,     // 20 minutes
            120,    // 2 hours
            480,    // 8 hours
            1_440,  // 1 day
            4_320,  // 3 days
            10_080, // 7 days
            30_240  // 21 days
        ]
        static let practiceModes = PracticeModesSettings()
    }
    
    private enum Key {
        static let theme = "theme"
        static let repeatLearned = "repeatLearned"
        static let allowNotifications = "allowNotifications"
        static let repetitionStageCount = "repetitionStageCount"
        static let intervalsInMinutes = "intervalsInMinutes"
        static let practiceModes = "practiceModes"
    }
    
    
    // MARK: - Settings
    private let defaults: UserDefaults
    
    var theme: AppTheme {
        didSet { defaults.set(theme.rawValue, forKey: Key.theme) }
    }
    
    var allowNotifications: Bool {
        didSet { defaults.set(allowNotifications, forKey: Key.allowNotifications) }
    }
    
    var repeatLearned: Bool {
        didSet { defaults.set(repeatLearned, forKey: Key.repeatLearned) }
    }
    
    var repetitionStageCount: Int {
        didSet { defaults.set(repetitionStageCount, forKey: Key.repetitionStageCount) }
    }

    var intervalsInMinutes: [Int] {
        didSet { defaults.set(intervalsInMinutes, forKey: Key.intervalsInMinutes) }
    }
    
    var practiceModes: PracticeModesSettings {
        didSet { savePracticeModesSettings() }
    }
    
    
    // MARK: - Initialization
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        
        theme = defaults
            .string(forKey: Key.theme)
            .flatMap(AppTheme.init(rawValue:)) ?? DefaultValue.theme
        
        allowNotifications = defaults.object(forKey: Key.allowNotifications) as? Bool ?? DefaultValue.allowNotifications
        
        repeatLearned = defaults.object(forKey: Key.repeatLearned) as? Bool ?? DefaultValue.repeatLearned
        
        let storedStageCount = defaults.object(forKey: Key.repetitionStageCount) as? Int ?? DefaultValue.repetitionStageCount
        repetitionStageCount = min(
            max(storedStageCount, Self.repetitionStageCountRange.lowerBound),
            Self.repetitionStageCountRange.upperBound
        )

        let storedIntervals = defaults.array(forKey: Key.intervalsInMinutes) as? [Int]
        if let storedIntervals,
           storedIntervals.count == DefaultValue.intervalsInMinutes.count {
            intervalsInMinutes = storedIntervals
        } else {
            intervalsInMinutes = DefaultValue.intervalsInMinutes
        }
        
        practiceModes = Self.loadPracticeModesSettings(from: defaults)
    }
    
    
    // MARK: - Private Static Methods
    private static func loadPracticeModesSettings(from defaults: UserDefaults) -> PracticeModesSettings {
        guard
            let data = defaults.data(forKey: Key.practiceModes),
            let settings = try? JSONDecoder().decode(PracticeModesSettings.self, from: data)
        else {
            return DefaultValue.practiceModes
        }

        return settings
    }
    
    
    // MARK: - Private Methods
    private func savePracticeModesSettings() {
        do {
            let data = try JSONEncoder().encode(practiceModes)
            defaults.set(data, forKey: Key.practiceModes)
        } catch {
            assertionFailure("Failed to save game settings: \(error)")
        }
    }
    
}
