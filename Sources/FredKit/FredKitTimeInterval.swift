//
//  FredKitTimeInterval.swift
//  FredKit
//
//  Created by Frederik Riedel on 11/1/18.
//  Copyright © 2018 Frederik Riedel. All rights reserved.
//

import Foundation
import StoreKit

private func localizedDurationUnit(_ key: String, amount: Double) -> String {
    // Keep unit-only plural rules separate from the plain localization keys.
    // The bundle language, rather than the region, determines the grammar.
    let format = Bundle.module.localizedString(forKey: key, value: nil, table: "DurationUnits")
    if format != key {
        let language = Bundle.module.preferredLocalizations.first ?? "en"
        return String(format: format, locale: Locale(identifier: language), arguments: [amount])
    }
    return FredKitLocalizedString(string: key, bundle: .module)
}

public extension TimeInterval {
    static let nanosecond = TimeInterval.millisecond / 1000.0
    static let millisecond = TimeInterval.second / 1000.0
    static let second = 1.0
    static let minute = 60.0 * TimeInterval.second
    static let hour = 60.0 * TimeInterval.minute
    static let day = 24.0 * TimeInterval.hour
    static let week = 7.0 * TimeInterval.day
    static let month = 30.0 * TimeInterval.day
    static let year = 365.0 * TimeInterval.day
    static let decade = TimeInterval.year * 10.0
    static let century = TimeInterval.year * 100.0
    static let millenium = TimeInterval.year * 1000.0
    
#if os(iOS)
    var localizedValue: LocalizedValue {
        let availableTimeIntervalOptions = [TimeInterval.year, .month, .week, .day, .hour, .minute, .second, .millisecond, .nanosecond]
        
        let numberFormatter = NumberFormatter()
        numberFormatter.maximumFractionDigits = 1
        
        let biggestTimeIntervalOption = availableTimeIntervalOptions.first { timeIntervalOption in
            return self >= timeIntervalOption
        }
        
        guard let biggestTimeIntervalOption = biggestTimeIntervalOption else {
            return LocalizedValue(value: "0", unit: localizedDurationUnit("s", amount: 0))
        }
        
        let amountOfTimeinterval = NSNumber(value: self / biggestTimeIntervalOption)
        
        if amountOfTimeinterval.doubleValue >= 5 || amountOfTimeinterval.doubleValue == Double(amountOfTimeinterval.intValue) || self < .second || self > .day {
            return LocalizedValue(value: numberFormatter.string(from: amountOfTimeinterval)!, unit: self.localizedUnitForTimeInterval)
        } else {
            let fullAmountOfTimeIntervalOption = amountOfTimeinterval.intValue
            let representedTimeInterval = (Double(fullAmountOfTimeIntervalOption) * biggestTimeIntervalOption)
            return LocalizedValue(value: "\(fullAmountOfTimeIntervalOption)", unit: representedTimeInterval.localizedUnitForTimeInterval)
        }
    }
#endif
    
    var localizedComponents: [LocalizedValue] {
        
        var localizedComponents = [LocalizedValue]()
        
        var timeIntervalInSeconds = Int(self)
        let numberOfHours = Int(Double(timeIntervalInSeconds) / TimeInterval.hour)
        timeIntervalInSeconds -= numberOfHours * Int(TimeInterval.hour)
        let numberOfMinutes = Int(Double(timeIntervalInSeconds) / TimeInterval.minute)
        
        if numberOfHours > 0 {
            localizedComponents.append(LocalizedValue(value: "\(numberOfHours)", unit: localizedDurationUnit(numberOfHours == 1 ? "hr" : "hrs", amount: Double(numberOfHours))))
        }
        
        if numberOfMinutes > 0 {
            localizedComponents.append(LocalizedValue(value: "\(numberOfMinutes)", unit: localizedDurationUnit(numberOfMinutes == 1 ? "min" : "mins", amount: Double(numberOfMinutes))))
        }
        
        if numberOfHours <= 0 && numberOfMinutes <= 0 {
            localizedComponents.append(LocalizedValue(value: "\(timeIntervalInSeconds)", unit: localizedDurationUnit("sec", amount: Double(timeIntervalInSeconds))))
        }
        
        return localizedComponents
    }
    
    var humanReadableTimeIntervalMaximumDays: String {
        if self < TimeInterval.hour {
            return self.simpleTimeIntervalString
        }
        
        if self < TimeInterval.day {
            let hourCount = Int(self / TimeInterval.hour)
            if hourCount == 1 {
                return "1 \(localizedDurationUnit("hr", amount: 1))"
            }
            
            return "\(hourCount) \(localizedDurationUnit("hrs", amount: Double(hourCount)))"
        }
        
        let dayCount = Int(self / TimeInterval.day)
        if dayCount == 1 {
            return "1 \(localizedDurationUnit("day", amount: 1))"
        }
        
        return "\(dayCount) \(localizedDurationUnit("days", amount: Double(dayCount)))"
    }
    
    var humanReadableTimeInterval: String {
        if self < 3 * TimeInterval.day && self > TimeInterval.second {
            return self.simpleTimeIntervalString
        }
        
        return self.humanReadableTimeInterval(fillRemainingTimeWithSmallerUnitsIfFeasable: false)
    }
    
    func veryShortHumanReadableTimeInterval(leadingZeros: Bool) -> String {
        if Int(self) % Int(TimeInterval.day) == 0 {
            return self.humanReadableTimeInterval(fillRemainingTimeWithSmallerUnitsIfFeasable: false)
        }
        
        var timeIntervalInSeconds = Int(self)
        let numberOfHours = Int(Double(timeIntervalInSeconds) / TimeInterval.hour)
        timeIntervalInSeconds -= numberOfHours * Int(TimeInterval.hour)
        let numberOfMinutes = Int(Double(timeIntervalInSeconds) / TimeInterval.minute)
        timeIntervalInSeconds -= numberOfMinutes * Int(TimeInterval.minute)
        let numberOfSeconds = Int(timeIntervalInSeconds)
        
        if numberOfHours == 0 && numberOfMinutes == 0 {
            return String(format: "%d", numberOfSeconds) + localizedDurationUnit("s", amount: Double(numberOfSeconds))
        }
        
        if numberOfHours == 0 && numberOfSeconds == 0 {
            return String(format: "%d", numberOfMinutes) + " " + localizedDurationUnit(numberOfMinutes == 1 ? "min" : "mins", amount: Double(numberOfMinutes))
        }
        
        if leadingZeros {
            if numberOfHours == 0 {
                return String(format: "%0.2d", numberOfMinutes) + " " + localizedDurationUnit(numberOfMinutes == 1 ? "min" : "mins", amount: Double(numberOfMinutes))
            }
            
            return String(format: "%0.2d", numberOfHours) + " " + localizedDurationUnit(numberOfHours == 1 ? "hr" : "hrs", amount: Double(numberOfHours))
        }
        
        if numberOfHours == 0 {
            return String(format: "%d", numberOfMinutes) + " " + localizedDurationUnit(numberOfMinutes == 1 ? "min" : "mins", amount: Double(numberOfMinutes))
        }
        
        return String(format: "%d", numberOfHours) + " " + localizedDurationUnit(numberOfHours == 1 ? "hr" : "hrs", amount: Double(numberOfHours))
    }
    
    private var localizedUnitForTimeInterval: String {
        let units: [(interval: TimeInterval, singular: String, plural: String)] = [
            (.year, "year", "years"), (.month, "month", "months"),
            (.week, "week", "weeks"), (.day, "day", "days"),
            (.hour, "hr", "hrs"), (.minute, "min", "mins"),
            (.second, "s", "s"), (.millisecond, "ms", "ms"),
            (.nanosecond, "ns", "ns")
        ]
        if let unit = units.first(where: { self >= $0.interval }) {
            let amount = self / unit.interval
            return localizedDurationUnit(amount == 1 ? unit.singular : unit.plural, amount: amount)
        }
        
        return ""
    }
    
    private var simpleTimeIntervalString: String {
        
        if Int(self) % Int(TimeInterval.day) == 0 {
            return self.humanReadableTimeInterval(fillRemainingTimeWithSmallerUnitsIfFeasable: false)
        }
        
        var timeIntervalInSeconds = Int(self)
        let numberOfHours = Int(Double(timeIntervalInSeconds) / TimeInterval.hour)
        timeIntervalInSeconds -= numberOfHours * Int(TimeInterval.hour)
        let numberOfMinutes = Int(Double(timeIntervalInSeconds) / TimeInterval.minute)
        timeIntervalInSeconds -= numberOfMinutes * Int(TimeInterval.minute)
        let numberOfSeconds = Int(timeIntervalInSeconds)
        
        if numberOfHours == 0 && numberOfMinutes == 0 {
            return String(format: "%d", numberOfSeconds) + localizedDurationUnit("s", amount: Double(numberOfSeconds))
        }
        
        if numberOfHours == 0 && numberOfSeconds == 0 {
            return String(format: "%d", numberOfMinutes) + " " + localizedDurationUnit(numberOfMinutes == 1 ? "min" : "mins", amount: Double(numberOfMinutes))
        }
        
        if numberOfHours == 0 {
            return String(format: "%0.2d:%0.2d", numberOfMinutes, numberOfSeconds) + " " + localizedDurationUnit(numberOfMinutes == 1 ? "min" : "mins", amount: Double(numberOfMinutes))
        }
        
        if numberOfSeconds == 0 {
            return String(format: "%0.2d:%0.2d", numberOfHours, numberOfMinutes) + " " + localizedDurationUnit(numberOfHours == 1 ? "hr" : "hrs", amount: Double(numberOfHours))
        }
        return String(format: "%0.2d:%0.2d:%0.2d", numberOfHours, numberOfMinutes, numberOfSeconds) + " " + localizedDurationUnit(numberOfHours == 1 ? "hr" : "hrs", amount: Double(numberOfHours))
    }
    
    private func humanReadableTimeInterval(fillRemainingTimeWithSmallerUnitsIfFeasable: Bool) -> String {
        let availableTimeIntervalOptions = [TimeInterval.year, .month, .week, .day, .hour, .minute, .second, .millisecond, .nanosecond]
        
        let numberFormatter = NumberFormatter()
        numberFormatter.maximumFractionDigits = 1
        
        let biggestTimeIntervalOption = availableTimeIntervalOptions.first { timeIntervalOption in
            return self >= timeIntervalOption
        }
        
        guard let biggestTimeIntervalOption = biggestTimeIntervalOption else {
            return "0" + localizedDurationUnit("s", amount: 0)
        }
        
        let amountOfTimeinterval = NSNumber(value: self / biggestTimeIntervalOption)
        
        if amountOfTimeinterval.doubleValue >= 5 || amountOfTimeinterval.doubleValue == Double(amountOfTimeinterval.intValue) || self < .second || !fillRemainingTimeWithSmallerUnitsIfFeasable {
            return "\(numberFormatter.string(from: amountOfTimeinterval)!) \(self.localizedUnitForTimeInterval)"
        } else {
            let fullAmountOfTimeIntervalOption = amountOfTimeinterval.intValue
            let representedTimeInterval = (Double(fullAmountOfTimeIntervalOption) * biggestTimeIntervalOption)
            var timeIntervalString = "\(fullAmountOfTimeIntervalOption) \(representedTimeInterval.localizedUnitForTimeInterval)"
            let remainingTimeInterval = self - representedTimeInterval
            if fillRemainingTimeWithSmallerUnitsIfFeasable {
                timeIntervalString = "\(timeIntervalString), \(remainingTimeInterval.humanReadableTimeInterval(fillRemainingTimeWithSmallerUnitsIfFeasable: false))"
            }
            
            return timeIntervalString
        }
    }
}
