//
//  AppModeConfig.swift
//  PasswordMonitorCore
//
//  Created by Kamil Popowicz on 28/12/2026.
//

import Foundation

/// Configuration keys and defaults for Simple vs Advanced UI mode parity across platforms.
public enum AppModeConfig {
    public static let advancedModeKey = "advanced_mode_enabled"
    public static let defaultAdvancedMode = false

    public static func isAdvancedModeEnabled(in defaults: UserDefaults = .standard) -> Bool {
        guard defaults.object(forKey: advancedModeKey) != nil else {
            return defaultAdvancedMode
        }
        return defaults.bool(forKey: advancedModeKey)
    }

    public static func visibleSettingsSectionIDs(advancedModeEnabled: Bool) -> [String] {
        if advancedModeEnabled {
            return ["general", "notifications", "directory", "advanced"]
        }
        return ["general", "notifications"]
    }
}
