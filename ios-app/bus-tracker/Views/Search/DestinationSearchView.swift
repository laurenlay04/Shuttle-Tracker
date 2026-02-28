//
//  DestinationSearchView.swift
//  bus-tracker
//
//  Search screen for selecting a destination
//

import SwiftUI
import MapKit
import CoreLocation

struct DestinationSearchView: View {
    @State private var searchText: String = ""
    @FocusState private var isSearchFieldFocused: Bool
    @Environment(\.dismiss) private var dismiss
    @State private var nearestPlaceName: String?

    @StateObject private var locationManager = LocationManager()
    @StateObject private var viewModel = SearchViewModel()

    /// Callback executed when user selects a destination
    let onDestinationSelected: (MKMapItem) -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Header with start/destination (similar to TripPlansView)
            VStack(alignment: .leading, spacing: 12) {
                // Start location
                HStack {
                    Image(systemName: "circle.fill")
                        .font(.system(size: 8))
                        .foregroundColor(.blue)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Start")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        if let location = locationManager.location {
                            if let placeName = nearestPlaceName {
                                Text("Current Position (\(placeName))")
                                    .font(.subheadline)
                            } else {
                                Text("Current Position")
                                    .font(.subheadline)
                            }
                        } else {
                            Text("Locating...")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                    }
                }

                // Destination search field
                HStack {
                    Image(systemName: "mappin.circle.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Destination")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        HStack {
                            TextField("Search for a place", text: $searchText)
                                .focused($isSearchFieldFocused)
                                .textFieldStyle(.plain)
                                .font(.subheadline)

                            if !searchText.isEmpty {
                                Button(action: {
                                    searchText = ""
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.gray)
                                        .font(.system(size: 16))
                                }
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color.gray.opacity(0.05))

            Divider()

            // Search results
            if searchText.isEmpty {
                // Empty state
                VStack(spacing: 16) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 48))
                        .foregroundColor(.gray)
                    Text("Search for a destination")
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    if viewModel.isSearching {
                        ProgressView()
                            .padding()
                            .frame(maxWidth: .infinity)
                    } else if viewModel.searchResults.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 48))
                                .foregroundColor(.gray)
                            Text("No results found")
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                    } else {
                        LazyVStack(spacing: 0) {
                            ForEach(viewModel.searchResults, id: \.self) { result in
                                SearchResultRow(
                                    title: result.name ?? "Unknown",
                                    subtitle: viewModel.formatAddress(result)
                                )
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    onDestinationSelected(result)
                                }

                                Divider()
                                    .padding(.leading, 16)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Plan Trip")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "arrow.left")
                        .foregroundColor(.primary)
                }
            }
        }
        .onAppear {
            locationManager.requestPermission()
            isSearchFieldFocused = true
        }
        .onChange(of: searchText) { _, newValue in
            viewModel.search(query: newValue, userLocation: locationManager.location)
        }
        .onChange(of: locationManager.location) { _, newLocation in
            if let location = newLocation {
                fetchNearestPlace(for: location)
            }
        }
    }

    // MARK: - Helper Methods

    /// Fetches the nearest place name using reverse geocoding
    private func fetchNearestPlace(for location: CLLocation) {
        Task {
            let poi = await LocationUtilities.fetchNearestPOI(for: location)
            await MainActor.run {
                nearestPlaceName = poi
            }
        }
    }
}

#Preview {
    DestinationSearchView(
        onDestinationSelected: { destination in
            print("Selected: \(destination.name ?? "Unknown")")
        }
    )
}
