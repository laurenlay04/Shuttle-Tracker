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
        VStack(spacing: 0) {
            summaryHeader
                .padding(.horizontal)
                .padding(.top, 16)
                .padding(.bottom, 12)

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(itinerary.legs.enumerated()), id: \.offset) { index, leg in
                        LegRow(leg: leg, isLast: index == itinerary.legs.count - 1)
                    }
                    ArriveRow (name: itinerary.legs.last?.to.name ?? "Destination")
                }
                .padding(.vertical, 8)
            }
        }
        .navigationTitle("Trip Details")
        .navigationBarTitleDisplayMode(.inline)
        .presentationDetents([.large])
    }

// Mark: Summary Header 

    private var summaryHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center) {
                RouteLegSummaryBar(legs: itinerary.legs)
                Spacer()
                Text(itinerary.start.durationString(to: itinerary.end))
                    .font(.subheadline)
                    .bold()
            }
            let busLegs = itinerary.legs.filter { $0.mode == "BUS" }
            let routeNames = busLegs.compactMap { $0.route?.shortName }.joined(separator: ", ")
            if !routeNames.isEmpty {
                Text("Via \(routeNames) - \(itinerary.start.asTimeString) - \(itinerary.end.asTimeString)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
    }
}
// Mark: Route Badge 

private struct RouteBadge: View{
    let shortName: String
    let color: Color

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "bus.fill")
                .font(.system(size:10, weight: .semibold))
            Text(shortName)
                .font(.system(size: 13, weight: .bold))        
        }
        .foregroundColor(.white)
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(color)
        .clipShape(RoundedRectangle(cornerRadius: 7))
    }
}

// Mark: Step View 

private struct LegRow: View {
    let leg: Leg
    let isLast: Bool

    @ViewBuilder
    private var legIcon: some View {
        if leg.mode == "BUS", let route = leg.route {
            Circle()
                .fill(route.color.asColor)
                .overlay(
                    Image(systemName: "bus.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                )
        }
        else {
            ZStack{
            Circle().fill(Color.clear)
            Image(systemName: "figure.walk")
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(.primary)
            }
        }
    }
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(spacing: 0) {
                legIcon
                    .frame(width:36, height: 36)
                if !isLast {
                    Rectangle()
                        .fill(Color.gray.opacity(0.35))
                        .frame(width: 1.5)
                        .frame(maxHeight: .infinity)
                        .padding(.vertical, 2)
                }
            }
            .frame(width: 36)

            VStack(alignment: .leading, spacing: 4) {
                if leg.mode == "BUS", let route = leg.route {
                    HStack(spacing: 8) {
                        RouteBadge(shortName: route.shortName, color: route.color.asColor)
                        Text(route.longName)
                            .font(.headline)
                    }
                    Text(leg.from.name)
                        .font(.subheadline)
                        .fontWeight(.semibold) 
                    Text(leg.to.name)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                } else {
                    Text("Walk from \(leg.from.name)")
                        .font(.headline)
                    Text("\(leg.from.name) to \(leg.to.name)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
            }
            .padding(.bottom,20)

            Spacer()
        }

    }
}

// Mark: ArriveRow
private struct ArriveRow: View{
    let name: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: "mappin.circle.fill")
                .font(.system(size: 28))
                .foregroundColor(.secondary)
                .frame(width: 36, height: 36)
            Text("Arrive at \(name)")
                .font(.headline)
                .foregroundColor(.secondary)
                .padding(.top, 6)
            Spacer()
        }
        .padding(.horizontal)
        .padding(.top, 4)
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
