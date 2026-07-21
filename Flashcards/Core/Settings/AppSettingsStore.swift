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

    // MARK: - Storage
    private enum DefaultValue {
        static let theme: AppTheme = .light
        static let allowNotifications = true
        static let repeatLearned = true
        static let repetition = RepetitionSettings()
        static let practiceModes = PracticeModesSettings()
    }
    
    private enum Key {
        static let theme = "theme"
        static let repeatLearned = "repeatLearned"
        static let allowNotifications = "allowNotifications"
        static let repetition = "repetitionSettings"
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
    
    var repetition: RepetitionSettings {
        didSet { saveRepetitionSettings() }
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

        repetition = Self.loadRepetitionSettings(from: defaults)
        practiceModes = Self.loadPracticeModesSettings(from: defaults)
    }
    
    
    // MARK: - Private Static Methods
    private static func loadRepetitionSettings(from defaults: UserDefaults) -> RepetitionSettings {
        guard
            let data = defaults.data(forKey: Key.repetition),
            let settings = try? JSONDecoder().decode(RepetitionSettings.self, from: data)
        else {
            return DefaultValue.repetition
        }
        
        return settings
    }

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
    private func saveRepetitionSettings() {
        do {
            let data = try JSONEncoder().encode(repetition)
            defaults.set(data, forKey: Key.repetition)
        } catch {
            assertionFailure("Failed to save repetition settings: \(error)")
        }
    }

    private func savePracticeModesSettings() {
        do {
            let data = try JSONEncoder().encode(practiceModes)
            defaults.set(data, forKey: Key.practiceModes)
        } catch {
            assertionFailure("Failed to save game settings: \(error)")
        }
    }
    
}
