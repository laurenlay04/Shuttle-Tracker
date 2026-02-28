//
//  TripDetailView.swift
//  bus-tracker
//
//  MOCKUP - Detailed view of a single trip itinerary
//  TODO: Implement full trip details with map and step-by-step instructions
//

import SwiftUI

struct TripDetailView: View {
    let itinerary: Itinerary

    var body: some View {
        VStack(spacing: 20) {
            Text("Trip Detail Mock")
                .font(.largeTitle)
                .bold()

            Text("This screen will show detailed step-by-step directions")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Spacer()
        }
        .padding()
        .navigationTitle("Trip Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    let now = Date()
    let startDate = now.addingTimeInterval(8 * 60)
    let endDate = startDate.addingTimeInterval(27 * 60)
    let formatter = ISO8601DateFormatter()

    return NavigationStack {
        TripDetailView(itinerary: Itinerary(
            start: formatter.string(from: startDate),
            end: formatter.string(from: endDate),
            numberOfTransfers: 1,
            walkDistance: 250.0,
            legs: []
        ))
    }
}
