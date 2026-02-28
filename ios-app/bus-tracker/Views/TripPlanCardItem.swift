//
//  TripPlanCardItem.swift
//  bus-tracker
//
//  Card component displaying a single trip itinerary option
//

import SwiftUI

struct TripPlanCardItem: View {
    let itinerary: Itinerary

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Top row: Departure time and duration
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(itinerary.start.asTimeString)
                        .font(.title2)
                        .bold()
                    Text(itinerary.start.relativeTimeString)
                        .font(.caption)
                        .foregroundColor(.blue)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(itinerary.start.durationString(to: itinerary.end))
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text("arrives \(itinerary.end.asTimeString)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Divider()

            // Middle row: Route pills and transfers
            HStack(spacing: 8) {
                // Route pills
                HStack(spacing: 6) {
                    ForEach(busLegs, id: \.from.name) { leg in
                        if let route = leg.route {
                            Text(route.shortName)
                                .font(.caption)
                                .bold()
                                .foregroundColor(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(route.color.asColor)
                                .clipShape(Capsule())
                        }
                    }
                }

                if itinerary.numberOfTransfers > 0 {
                    Text("• \(itinerary.numberOfTransfers) transfer\(itinerary.numberOfTransfers == 1 ? "" : "s")")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()
            }

            // Bottom row: Walking distance
            if itinerary.walkDistance > 0 {
                HStack(spacing: 4) {
                    Image(systemName: "figure.walk")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(formatWalkDistance(itinerary.walkDistance))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }

    // MARK: - Computed Properties

    /// Returns only the bus legs (excludes walking legs)
    private var busLegs: [Leg] {
        itinerary.legs.filter { $0.mode == "BUS" }
    }

    // MARK: - Helper Methods

    private func formatWalkDistance(_ meters: Double) -> String {
        let feet = Int(meters * 3.28084)
        if feet < 528 { // Less than 0.1 miles
            return "\(feet) ft walk"
        } else {
            let miles = Double(feet) / 5280.0
            return String(format: "%.1f mi walk", miles)
        }
    }
}

// MARK: - Color Extension

extension String {
    /// Converts hex color string (without #) to SwiftUI Color
    var asColor: Color {
        let hex = self.hasPrefix("#") ? String(self.dropFirst()) : self
        let scanner = Scanner(string: hex)
        var rgbValue: UInt64 = 0
        scanner.scanHexInt64(&rgbValue)

        let r = Double((rgbValue & 0xFF0000) >> 16) / 255.0
        let g = Double((rgbValue & 0x00FF00) >> 8) / 255.0
        let b = Double(rgbValue & 0x0000FF) / 255.0

        return Color(red: r, green: g, blue: b)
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
            numberOfTransfers: 1,
            walkDistance: 250.0,
            legs: [
                Leg(
                    mode: "WALK",
                    from: Location(name: "Start", lat: 29.89, lon: -97.94),
                    to: Location(name: "Quad Bus Loop", lat: 29.89, lon: -97.94),
                    route: nil,
                    legGeometry: nil
                ),
                Leg(
                    mode: "BUS",
                    from: Location(name: "Quad Bus Loop", lat: 29.89, lon: -97.94),
                    to: Location(name: "LBJ Student Center", lat: 29.89, lon: -97.94),
                    route: Route(shortName: "12", longName: "Campus Loop", color: "FF5733"),
                    legGeometry: nil
                ),
                Leg(
                    mode: "BUS",
                    from: Location(name: "LBJ Student Center", lat: 29.89, lon: -97.94),
                    to: Location(name: "Speck Garage", lat: 29.89, lon: -97.95),
                    route: Route(shortName: "A", longName: "Downtown", color: "3498DB"),
                    legGeometry: nil
                )
            ]
        ))
        .padding()
    }
}
