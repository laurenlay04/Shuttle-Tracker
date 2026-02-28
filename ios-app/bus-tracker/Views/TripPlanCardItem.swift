//
//  TripPlanCardItem.swift
//  bus-tracker
//
//  MOCKUP - Card component displaying a single trip itinerary option
//  TODO: Expand with full trip details
//

import SwiftUI

struct TripPlanCardItem: View {
    let itinerary: Itinerary

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(itinerary.start.asTimeString)
                        .font(.headline)
                    Text(itinerary.start.durationString(to: itinerary.end))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(itinerary.start.relativeTimeString)
                        .font(.caption)
                        .foregroundColor(.blue)
                }

                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    // Create dates relative to now for realistic preview
    let now = Date()
    let startDate = now.addingTimeInterval(8 * 60) // 8 minutes from now
    let endDate = startDate.addingTimeInterval(27 * 60) // 27 minutes after start

    let formatter = ISO8601DateFormatter()

    return VStack {
        TripPlanCardItem(itinerary: Itinerary(
            start: formatter.string(from: startDate),
            end: formatter.string(from: endDate),
            numberOfTransfers: 0,
            walkDistance: 250.0,
            legs: []
        ))
        .padding()
    }
}
