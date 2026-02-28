//
//  RouteLegSummaryBar.swift
//  bus-tracker
//
//  Visual summary bar showing trip legs (walk → bus → walk)
//  Similar to Google Maps transit card leg indicators
//

import SwiftUI

struct RouteLegSummaryBar: View {
    let legs: [Leg]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(legs.indices, id: \.self) { index in
                    if index > 0 {
                        // Arrow between legs
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(.secondary)
                    }

                    LegIndicator(leg: legs[index])
                }
            }
        }
    }
}

// MARK: - Leg Indicator

/// Individual leg indicator (walk icon or bus pill)
private struct LegIndicator: View {
    let leg: Leg

    var body: some View {
        switch leg.mode {
        case "WALK":
            // Walk icon
            Image(systemName: "figure.walk")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.secondary)
                .frame(minWidth: 24)

        case "BUS":
            // Bus route pill
            if let route = leg.route {
                Text(route.shortName)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(route.color.asColor)
                    .clipShape(Capsule())
            } else {
                // Fallback bus icon if route info is missing
                Image(systemName: "bus.fill")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.blue)
                    .frame(minWidth: 24)
            }

        default:
            // Generic transit icon for unknown modes
            Image(systemName: "arrow.triangle.turn.up.right.diamond.fill")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.purple)
                .frame(minWidth: 24)
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        // Example 1: Walk → Bus → Walk
        VStack(alignment: .leading, spacing: 8) {
            Text("Simple trip (1 bus)")
                .font(.caption)
                .foregroundColor(.secondary)
            RouteLegSummaryBar(legs: [
                Leg(
                    mode: "WALK",
                    from: Location(name: "Start", lat: 29.89, lon: -97.94),
                    to: Location(name: "Bus Stop", lat: 29.89, lon: -97.94),
                    route: nil,
                    legGeometry: nil
                ),
                Leg(
                    mode: "BUS",
                    from: Location(name: "Bus Stop", lat: 29.89, lon: -97.94),
                    to: Location(name: "Destination Stop", lat: 29.89, lon: -97.94),
                    route: Route(shortName: "12", longName: "Campus Loop", color: "FF5733"),
                    legGeometry: nil
                ),
                Leg(
                    mode: "WALK",
                    from: Location(name: "Destination Stop", lat: 29.89, lon: -97.94),
                    to: Location(name: "End", lat: 29.89, lon: -97.95),
                    route: nil,
                    legGeometry: nil
                )
            ])
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)

        // Example 2: Walk → Bus → Bus → Walk (with transfer)
        VStack(alignment: .leading, spacing: 8) {
            Text("Transfer trip (2 buses)")
                .font(.caption)
                .foregroundColor(.secondary)
            RouteLegSummaryBar(legs: [
                Leg(
                    mode: "WALK",
                    from: Location(name: "Start", lat: 29.89, lon: -97.94),
                    to: Location(name: "Bus Stop", lat: 29.89, lon: -97.94),
                    route: nil,
                    legGeometry: nil
                ),
                Leg(
                    mode: "BUS",
                    from: Location(name: "Bus Stop", lat: 29.89, lon: -97.94),
                    to: Location(name: "Transfer Stop", lat: 29.89, lon: -97.94),
                    route: Route(shortName: "12", longName: "Campus Loop", color: "FF5733"),
                    legGeometry: nil
                ),
                Leg(
                    mode: "BUS",
                    from: Location(name: "Transfer Stop", lat: 29.89, lon: -97.94),
                    to: Location(name: "Destination Stop", lat: 29.89, lon: -97.94),
                    route: Route(shortName: "A", longName: "Downtown", color: "3498DB"),
                    legGeometry: nil
                ),
                Leg(
                    mode: "WALK",
                    from: Location(name: "Destination Stop", lat: 29.89, lon: -97.94),
                    to: Location(name: "End", lat: 29.89, lon: -97.95),
                    route: nil,
                    legGeometry: nil
                )
            ])
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)

        // Example 3: Just walking
        VStack(alignment: .leading, spacing: 8) {
            Text("Walking only")
                .font(.caption)
                .foregroundColor(.secondary)
            RouteLegSummaryBar(legs: [
                Leg(
                    mode: "WALK",
                    from: Location(name: "Start", lat: 29.89, lon: -97.94),
                    to: Location(name: "End", lat: 29.89, lon: -97.95),
                    route: nil,
                    legGeometry: nil
                )
            ])
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
    .padding()
}
