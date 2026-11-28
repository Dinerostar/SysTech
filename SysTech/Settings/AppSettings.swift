//
//  AppSettings.swift
//  SysTech
//

import Foundation
import Observation
import ServiceManagement
import SwiftUI

enum Metric: String, CaseIterable, Identifiable {
    case cpu
    case cpuTemperature
    case memory
    case gpu
    case gpuTemperature
    case network
    case disk
    case battery
    case fan

    var id: String { rawValue }

    func title(in language: AppLanguage) -> String {
        switch self {
        case .cpu: language.localized("CPU")
        case .cpuTemperature: language.localized("CPU Temperature")
        case .memory: language.localized("Memory")
        case .gpu: language.localized("GPU")
        case .gpuTemperature: language.localized("GPU Temperature")
        case .network: language.localized("Network")
        case .disk: language.localized("Disk")
        case .battery: language.localized("Battery")
        case .fan: language.localized("Fans")
        }
    }

    /// Caption used by the stacked "Labels" menu bar style.
    func shortLabel(in language: AppLanguage) -> String {
        switch self {
        case .cpu: "CPU"
        case .cpuTemperature: "CPU°"
        case .memory: "RAM"
        case .gpu: "GPU"
        case .gpuTemperature: "GPU°"
        case .network: language.localized(.init("NET", comment: "Short menu bar label for network."))
        case .disk: "SSD"
        case .battery: language.localized(.init("BAT", comment: "Short menu bar label for battery."))
        case .fan: language.localized(.init("FAN", comment: "Short menu bar label for fans."))
        }
    }

    var symbol: String {
        switch self {
        case .cpu: "cpu"
        case .cpuTemperature: "thermometer.medium"
        case .memory: "memorychip"
        case .gpu: "square.stack.3d.up"
        case .gpuTemperature: "thermometer.variable"
        case .network: "arrow.up.arrow.down"
        case .disk: "internaldrive"
        case .battery: "battery.100percent"
        case .fan: "fan"
        }
    }

    var tint: Color {
        switch self {
        case .cpu: .blue
        case .cpuTemperature: .orange
        case .memory: .purple
        case .gpu: .teal
        case .gpuTemperature: .pink
        case .network: .indigo
        case .disk: .gray
        case .battery: .green
        case .fan: .cyan
        }
    }

    static let defaultMenuBarMetrics: Set<Metric> = [.cpu, .cpuTemperature, .memory]
}

enum MenuBarStyle: String, CaseIterable, Identifiable {
    case icons
    case labels

    var id: String { rawValue }
    func title(in language: AppLanguage) -> String {
        self == .icons ? language.localized("Icons") : language.localized("Labels")
    }
}

enum TemperatureUnit: String, CaseIterable, Identifiable {
    case celsius
    case fahrenheit

    var id: String { rawValue }
    var symbol: String { self == .celsius ? "°C" : "°F" }

    func convert(_ celsius: Double) -> Double {
        self == .celsius ? celsius : celsius * 9 / 5 + 32
    }
}

enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case english = "en"
    case slovenian = "sl"
    case german = "de"
    case spanish = "es"
    case italian = "it"
    case french = "fr"
    case croatian = "hr"

    var id: String { rawValue }

    func title(in language: AppLanguage) -> String {
        switch self {
        case .system: language.localized("System Language")
        case .english: "English"
        case .slovenian: "Slovenščina"
        case .german: "Deutsch"
        case .spanish: "Español"
        case .italian: "Italiano"
        case .french: "Français"
        case .croatian: "Hrvatski"
        }
    }

    func localized(_ resource: LocalizedStringResource) -> String {
        guard self != .system else { return String(localized: resource) }
        var resource = resource
        resource.locale = Locale(identifier: rawValue)
        return String(localized: resource)
    }
}

/// User preferences, persisted in `UserDefaults`.
@Observable
final class AppSettings {
    private enum Keys {
        static let menuBarMetrics = "menuBarMetrics"
        static let refreshInterval = "refreshInterval"
        static let menuBarStyle = "menuBarStyle"
        static let temperatureUnit = "temperatureUnit"
        static let language = "language"
    }

    static let refreshIntervals: [Double] = [1, 2, 5]

    @ObservationIgnored private let defaults: UserDefaults

    var menuBarMetrics: Set<Metric> {
        didSet { defaults.set(menuBarMetrics.map(\.rawValue), forKey: Keys.menuBarMetrics) }
    }

    var refreshInterval: Double {
        didSet { defaults.set(refreshInterval, forKey: Keys.refreshInterval) }
    }

    var menuBarStyle: MenuBarStyle {
        didSet { defaults.set(menuBarStyle.rawValue, forKey: Keys.menuBarStyle) }
    }

    var temperatureUnit: TemperatureUnit {
        didSet { defaults.set(temperatureUnit.rawValue, forKey: Keys.temperatureUnit) }
    }

    var language: AppLanguage {
        didSet { defaults.set(language.rawValue, forKey: Keys.language) }
    }

    var launchAtLogin: Bool {
        get {
            access(keyPath: \.launchAtLogin)
            return SMAppService.mainApp.status == .enabled
        }
        set {
            withMutation(keyPath: \.launchAtLogin) {
                do {
                    if newValue {
                        try SMAppService.mainApp.register()
                    } else {
                        try SMAppService.mainApp.unregister()
                    }
                } catch {
                    NSLog("SysTech: failed to update login item: \(error)")
                }
            }
        }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        if let stored = defaults.stringArray(forKey: Keys.menuBarMetrics) {
            menuBarMetrics = Set(stored.compactMap(Metric.init(rawValue:)))
        } else {
            menuBarMetrics = Metric.defaultMenuBarMetrics
        }

        let interval = defaults.double(forKey: Keys.refreshInterval)
        refreshInterval = Self.refreshIntervals.contains(interval) ? interval : 2
        menuBarStyle = defaults.string(forKey: Keys.menuBarStyle).flatMap(MenuBarStyle.init(rawValue:)) ?? .icons
        temperatureUnit = defaults.string(forKey: Keys.temperatureUnit).flatMap(TemperatureUnit.init(rawValue:)) ?? .celsius
        language = defaults.string(forKey: Keys.language).flatMap(AppLanguage.init(rawValue:)) ?? .system
    }

    func isInMenuBar(_ metric: Metric) -> Binding<Bool> {
        Binding(
            get: { self.menuBarMetrics.contains(metric) },
            set: { isOn in
                if isOn {
                    self.menuBarMetrics.insert(metric)
                } else {
                    self.menuBarMetrics.remove(metric)
                }
            }
        )
    }
}
