//
//  TripPlansView.swift
//  bus-tracker
//
//  Shows trip plan options from origin to destination
//

import SwiftUI
import CoreLocation

struct TripPlansView: View {
    @StateObject private var viewModel: TripPlansViewModel
    let destinationName: String
    @State private var nearestPlaceName: String?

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
            // Header with start/destination
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "circle.fill")
                        .font(.system(size: 8))
                        .foregroundColor(.blue)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Start")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        if let placeName = nearestPlaceName {
                            Text("Current Position (\(placeName))")
                                .font(.subheadline)
                        } else {
                            Text("Current Position")
                                .font(.subheadline)
                        }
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
                            NavigationLink(destination: TripDetailView(itinerary: itinerary)) {
                                TripPlanCardItem(itinerary: itinerary)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Route Options")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            fetchNearestPlace()
        }
    }

    // MARK: - Helper Methods

    /// Fetches the nearest place name using reverse geocoding
    private func fetchNearestPlace() {
        Task {
            let poi = await LocationUtilities.fetchNearestPOI(
                latitude: viewModel.originLat,
                longitude: viewModel.originLon
            )
            await MainActor.run {
                nearestPlaceName = poi
            }
        }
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
