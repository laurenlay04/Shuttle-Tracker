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
            // Header
            HStack {
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "xmark")
                        .foregroundColor(.primary)
                        .font(.system(size: 18))
                }

                Spacer()

                Text("Plan Trip")
                    .font(.headline)

                Spacer()

                // Invisible spacer for centering
                Color.clear
                    .frame(width: 44)
            }
            .padding()
            .background(Color.white)

            // Start location (non-editable)
            HStack(spacing: 12) {
                Image(systemName: "location.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.blue)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Start")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if let location = locationManager.location {
                        if let placeName = nearestPlaceName {
                            Text("Current Position (\(placeName))")
                                .font(.body)
                        } else {
                            Text("Current Position")
                                .font(.body)
                        }
                    } else {
                        Text("Locating...")
                            .font(.body)
                            .foregroundColor(.gray)
                    }
                }

                Spacer()
            }
            .padding()
            .background(Color.gray.opacity(0.05))

            // Destination search field
            HStack(spacing: 12) {
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.red)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Destination")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    TextField("Search for a place", text: $searchText)
                        .focused($isSearchFieldFocused)
                        .textFieldStyle(.plain)
                        .font(.body)
                }

                if !searchText.isEmpty {
                    Button(action: {
                        searchText = ""
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding()
            .background(Color.gray.opacity(0.05))

            Divider()

            // Search results
            if searchText.isEmpty {
                // Empty state
                Spacer()
                VStack(spacing: 16) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 48))
                        .foregroundColor(.gray)
                    Text("Search for a destination")
                        .foregroundColor(.secondary)
                }
                Spacer()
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
        .background(Color.white)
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
