//
//  Date+OTP.swift
//  bus-tracker
//
//  Date formatting utilities for OpenTripPlanner ISO8601 dates
//

import Foundation

extension Date {

    /// Parses an ISO8601 date string from OTP
    /// - Parameter isoString: ISO8601 string (e.g., "2024-02-26T14:30:00-06:00")
    /// - Returns: Date object or nil if parsing fails
    static func fromOTPString(_ isoString: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        return formatter.date(from: isoString)
    }

    /// Formats the date as a time string (e.g., "2:35 PM")
    var asTimeString: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }

    /// Returns duration from this date to another as a formatted string
    /// - Parameter endDate: The end date
    /// - Returns: Formatted duration (e.g., "27 min", "1h 15m")
    func durationString(to endDate: Date) -> String {
        let minutes = Int(endDate.timeIntervalSince(self) / 60)

        if minutes < 60 {
            return "\(minutes) min"
        } else {
            let hours = minutes / 60
            let mins = minutes % 60
            if mins == 0 {
                return "\(hours)h"
            }
            return "\(hours)h \(mins)m"
        }
    }

    /// Returns a relative time string from now (e.g., "leaves in 8 minutes", "left 5 minutes ago")
    var relativeTimeString: String {
        let now = Date()
        let interval = self.timeIntervalSince(now)
        let minutes = Int(abs(interval) / 60)

        if interval > 0 {
            // Future
            if minutes < 1 {
                return "leaves now"
            } else if minutes == 1 {
                return "leaves in 1 minute"
            } else if minutes < 60 {
                return "leaves in \(minutes) minutes"
            } else {
                let hours = minutes / 60
                if hours == 1 {
                    return "leaves in 1 hour"
                }
                return "leaves in \(hours) hours"
            }
        } else {
            // Past
            if minutes < 1 {
                return "left just now"
            } else if minutes == 1 {
                return "left 1 minute ago"
            } else if minutes < 60 {
                return "left \(minutes) minutes ago"
            } else {
                let hours = minutes / 60
                if hours == 1 {
                    return "left 1 hour ago"
                }
                return "left \(hours) hours ago"
            }
        }
    }
}

// MARK: - String Extension for OTP Dates

extension String {

    /// Parses this ISO8601 string into a Date
    var asOTPDate: Date? {
        Date.fromOTPString(self)
    }

    /// Formats this ISO8601 string as a time (e.g., "2:35 PM")
    var asTimeString: String {
        guard let date = asOTPDate else { return "N/A" }
        return date.asTimeString
    }

    /// Returns duration from this ISO8601 string to another
    /// - Parameter endString: The end ISO8601 string
    /// - Returns: Formatted duration (e.g., "27 min")
    func durationString(to endString: String) -> String {
        guard let startDate = asOTPDate,
              let endDate = endString.asOTPDate else {
            return "N/A"
        }
        return startDate.durationString(to: endDate)
    }

    /// Returns relative time string from now for this ISO8601 string
    var relativeTimeString: String {
        guard let date = asOTPDate else { return "N/A" }
        return date.relativeTimeString
    }
}
