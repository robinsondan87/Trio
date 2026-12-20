import Foundation

/// Separate metadata: the top-level carbs key routes the message to the carb handler.
struct WatchMealReminder: Equatable {
    let minutes: Int
    let grams: Int

    init?(minutes: Int, grams: Int) {
        guard (1 ... 60).contains(minutes), grams > 0 else { return nil }
        self.minutes = minutes
        self.grams = grams
    }

    init?(message: [String: Any]) {
        guard let values = message[WatchMessageKeys.mealReminder] as? [String: Int],
              let minutes = values["minutes"], let grams = values["grams"] else { return nil }
        self.init(minutes: minutes, grams: grams)
    }

    var payload: [String: Int] { ["minutes": minutes, "grams": grams] }
}

enum WatchMealNote {
    static func normalized(_ text: String?) -> String? {
        guard let trimmed = text?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else { return nil }
        return String(trimmed.prefix(200))
    }

    static func carbsMessage(grams: Int, date: Date, note: String?) -> [String: Any] {
        var message: [String: Any] = [
            WatchMessageKeys.carbs: grams,
            WatchMessageKeys.date: date.timeIntervalSince1970
        ]
        if let note = normalized(note) {
            message[WatchMessageKeys.mealNote] = note
        }
        return message
    }

    static func storedNote(from message: [String: Any]) -> String {
        let source = String(localized: "Via Watch", comment: "Note added to carb entry when entered via watch")
        guard let note = normalized(message[WatchMessageKeys.mealNote] as? String) else { return source }
        return "\(source): \(note)"
    }
}

enum WatchMessageKeys {
    // Request/Response Keys
    static let date = "date"
    static let units = "units"
    static let requestWatchUpdate = "requestWatchUpdate"
    static let watchState = "watchState"
    static let acknowledged = "acknowledged"
    static let ackCode = "ackCode"
    static let message = "message"

    // Treatment Keys
    static let bolus = "bolus"
    static let carbs = "carbs"
    static let mealNote = "mealNote"
    static let mealReminder = "mealReminder"
    static let mealReminderEnabled = "mealReminderEnabled"
    static let mealReminderFireDate = "mealReminderFireDate"
    static let cancelBolus = "cancelBolus"
    static let bolusCanceled = "bolusCanceled"
    static let bolusProgress = "bolusProgress"
    static let activeBolusAmount = "activeBolusAmount"
    static let deliveredAmount = "deliveredAmount"
    static let bolusProgressTimestamp = "bolusProgressTimestamp"
    /// Bolus safety checks (`BolusSafetyCheck` raw values) the user confirmed on the Watch to bolus through
    static let overriddenBolusChecks = "overriddenBolusChecks"
    /// When the phone asked the Watch to confirm a bolus past a safety check, on the phone's clock, sent back unchanged
    static let bolusOverrideIssuedAt = "bolusOverrideIssuedAt"

    // Recommendation Keys
    static let requestBolusRecommendation = "requestBolusRecommendation"
    static let recommendedBolus = "recommendedBolus"

    // Override Keys
    static let cancelOverride = "cancelOverride"
    static let activateOverride = "activateOverride"

    // Temp Target Keys
    static let cancelTempTarget = "cancelTempTarget"
    static let activateTempTarget = "activateTempTarget"

    // Watch State Data Keys
    static let currentGlucose = "currentGlucose"
    static let currentGlucoseColorString = "currentGlucoseColorString"
    static let trend = "trend"
    static let delta = "delta"
    static let iob = "iob"
    static let cob = "cob"
    static let lastLoopTime = "lastLoopTime"
    static let lastLoopDate = "lastLoopDate"
    static let glucoseValues = "glucoseValues"
    static let minYAxisValue = "minYAxisValue"
    static let maxYAxisValue = "maxYAxisValue"
    static let overridePresets = "overridePresets"
    static let tempTargetPresets = "tempTargetPresets"

    // Limits and Settings Keys
    static let maxBolus = "maxBolus"
    static let maxCarbs = "maxCarbs"
    static let maxFat = "maxFat"
    static let maxProtein = "maxProtein"
    static let bolusIncrement = "bolusIncrement"
    static let confirmBolusFaster = "confirmBolusFaster"
    static let watchUsageMode = "watchUsageMode"

    static let lowGlucoseLimit = "lowGlucoseLimit"
    static let highGlucoseLimit = "highGlucoseLimit"

    static let complicationCornerValue = "complicationCornerValue"
    static let complicationSecondaryValue = "complicationSecondaryValue"
    static let complicationStaleMinutes = "complicationStaleMinutes"
    static let complicationColorMode = "complicationColorMode"
    static let complicationRingStops = "complicationRingStops"

    // Notification Actions
    static let snoozeDuration = "snoozeDuration"
    static let snoozeUntilDate = "snoozeUntilDate"

    // Forecast
    static let showForecastWatch = "showForecastWatch"
    /// Whether the watch's own urgent low alarm should use Critical Alerts.
    static let useCriticalAlertsWatch = "useCriticalAlertsWatch"
    /// Latest CGM export for the watch's own sensor link; can be absent while the phone is starting.
    static let watchSensorConfiguration = "watchSensorConfiguration"
    /// The CGM's Read on Apple Watch; independent of whether the phone's CGM manager is loaded yet.
    static let watchReadsSensor = "watchReadsSensor"
    static let watchNightscout = "watchNightscout"
    /// Watch to phone, as application context: the watch's battery for the device status.
    static let watchBattery = "watchBattery"
    /// Phone to watch: Settings › Apple Watch › Watch Battery to Nightscout.
    static let watchBatteryToNightscout = "watchBatteryToNightscout"
    /// mg/dL bounds, target and color scheme the watch colors its own readings by.
    static let glucoseRangeLow = "glucoseRangeLow"
    static let glucoseRangeHigh = "glucoseRangeHigh"
    static let glucoseRangeTarget = "glucoseRangeTarget"
    static let glucoseColorScheme = "glucoseColorScheme"
    /// mg/dL of the phone's glucose alarms that are on, the most cautious of each; 0: none.
    static let glucoseAlarmUrgentLow = "glucoseAlarmUrgentLow"
    static let glucoseAlarmLow = "glucoseAlarmLow"
    static let glucoseAlarmHigh = "glucoseAlarmHigh"
    static let isForecastCone = "isForecastCone"
    static let forecastData = "forecastData"
    static let forecastStartDate = "forecastStartDate"
    static let forecastConeMin = "forecastConeMin"
    static let forecastConeMax = "forecastConeMax"
    static let forecastLines = "forecastLines"
}
