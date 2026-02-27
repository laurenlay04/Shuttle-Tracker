//
//  Config.swift
//  bus-tracker
//
//  Configuration file for app-wide settings
//

import Foundation

enum Config {

    // MARK: - OpenTripPlanner Configuration

    /// Base URL for OpenTripPlanner GraphQL API
    /// Currently set as localhost, update to OTP cloud when implemented
    static let otpBaseURL = "http://localhost:8080/otp/routers/default/index/graphql"

    // MARK: - Vehicle Tracking Configuration

    /// Base URL for live vehicle tracking server
    /// Python Flask server providing real-time bus positions
    static let vehicleServerURL = "http://127.0.0.1:5001"

    // MARK: - Environment

    #if DEBUG
    static let isDebug = true
    #else
    static let isDebug = false
    #endif
}
