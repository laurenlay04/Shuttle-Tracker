//
//  TripPlansView.swift
//  bus-tracker
//
//  Shows trip plan options from origin to destination
//

import SwiftUI

struct TripPlansView: View {
    @StateObject private var viewModel: TripPlansViewModel
    let destinationName: String

    init(originLat: Double, originLon: Double, destinationLat: Double, destinationLon: Double, destinationName: String) {
        self.destinationName = destinationName
        _viewModel = StateObject(wrappedValue: TripPlansViewModel(
            originLat: originLat,
            originLon: originLon,
            destinationLat: destinationLat,
            destinationLon: destinationLon
        ))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header with origin/destination
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "circle.fill")
                        .font(.system(size: 8))
                        .foregroundColor(.blue)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Origin")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("Current Location")
                            .font(.subheadline)
                    }
                }

                HStack {
                    Image(systemName: "mappin.circle.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Destination")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(destinationName)
                            .font(.subheadline)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color.gray.opacity(0.05))

            Divider()

            // Content area
            if viewModel.isLoading {
                VStack(spacing: 16) {
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("Finding routes...")
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = viewModel.error {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 48))
                        .foregroundColor(.orange)
                    Text("Error")
                        .font(.headline)
                    Text(error)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if viewModel.itineraries.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "map")
                        .font(.system(size: 48))
                        .foregroundColor(.gray)
                    Text("No trips found")
                        .font(.headline)
                    Text("Try adjusting your origin or destination")
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(Array(viewModel.itineraries.enumerated()), id: \.offset) { index, itinerary in
                            TripPlanCardItem(itinerary: itinerary)
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Route Options")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        TripPlansView(
            originLat: 29.890191,
            originLon: -97.941246,
            destinationLat: 29.890971,
            destinationLon: -97.952682,
            destinationName: "Texas State University"
        )
    }
}
