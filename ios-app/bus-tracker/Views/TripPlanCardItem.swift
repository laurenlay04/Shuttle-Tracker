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
                    Text("Trip Option")
                        .font(.headline)
                    Text("Duration: \(duration)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }

    // MARK: - Computed Properties

    private var duration: String {
        guard let start = ISO8601DateFormatter().date(from: itinerary.start),
              let end = ISO8601DateFormatter().date(from: itinerary.end) else {
            return "N/A"
        }

        let minutes = Int(end.timeIntervalSince(start) / 60)
        if minutes < 60 {
            return "\(minutes) min"
        } else {
            let hours = minutes / 60
            let mins = minutes % 60
            return "\(hours)h \(mins)m"
        }
    }
}

#Preview {
    VStack {
        TripPlanCardItem(itinerary: Itinerary(
            start: "2024-02-26T14:30:00-06:00",
            end: "2024-02-26T14:45:00-06:00",
            numberOfTransfers: 0,
            walkDistance: 250.0,
            legs: []
        ))
        .padding()
    }
}
