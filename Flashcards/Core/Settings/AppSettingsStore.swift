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
    }
    
    private enum Key {
        static let theme = "theme"
        static let repeatLearned = "repeatLearned"
        static let allowNotifications = "allowNotifications"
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
    
    
    // MARK: - Initialization
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        
        theme = defaults
            .string(forKey: Key.theme)
            .flatMap(AppTheme.init(rawValue:)) ?? DefaultValue.theme
        
        allowNotifications = defaults.object(forKey: Key.allowNotifications) as? Bool ?? DefaultValue.allowNotifications
        
        repeatLearned = defaults.object(forKey: Key.repeatLearned) as? Bool ?? DefaultValue.repeatLearned
    }
    
}

