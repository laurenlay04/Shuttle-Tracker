//
//  DestinationSearchView.swift
//  bus-tracker
//
//  Created on 2/24/26.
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

    /// Optional binding to control sheet expansion
    var sheetDetent: Binding<PresentationDetent>?

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 0) {
                // Start destination (non-interactive)
                HStack(spacing: 12) {
                    Image(systemName: "location.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.blue)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Start")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        if let location = locationManager.location {
                            if let placeName = nearestPlaceName {
                                Text("Current Position (\(placeName))")
                                    .font(.body)
                                    .foregroundColor(.primary)
                            } else {
                                Text("Current Position")
                                    .font(.body)
                                    .foregroundColor(.primary)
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
                .background(Color(.systemBackground))
                .cornerRadius(10)
                .shadow(radius: 5)
                .padding(.horizontal)
                .padding(.top, 12)

                // Destination search bar
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.primary)
                    }

                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)

                    TextField("Search destination", text: $searchText)
                        .focused($isSearchFieldFocused)
                        .textFieldStyle(.plain)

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
                .background(Color(.systemBackground))
                .cornerRadius(10)
                .shadow(radius: 5)
                .padding(.horizontal)
                .padding(.top, 8)

                // Search results list
                if !searchText.isEmpty {
                    ScrollView {
                        if viewModel.isSearching {
                            ProgressView()
                                .padding()
                                .frame(maxWidth: .infinity)
                        } else if viewModel.searchResults.isEmpty {
                            Text("No results found")
                                .foregroundColor(.gray)
                                .padding()
                                .frame(maxWidth: .infinity)
                        } else {
                            LazyVStack(spacing: 0) {
                                ForEach(viewModel.searchResults, id: \.self) { result in
                                    SearchResultRow(
                                        title: result.name ?? "Unknown",
                                        subtitle: viewModel.formatAddress(result)
                                    )
                                    .onTapGesture {
                                        // Call the callback to notify parent
                                        onDestinationSelected(result)
                                        dismiss()
                                    }
                                }
                            }
                        }
                    }
                    .frame(maxHeight: 300)
                    .background(Color(.systemBackground))
                    .cornerRadius(10)
                    .shadow(radius: 5)
                    .padding(.horizontal)
                    .padding(.top, 8)
                }

                Spacer()
                    .frame(height: 20)
            }
            .background(Color(.systemGray6))
        }
        .onAppear {
            locationManager.requestPermission()
        }
        .onChange(of: searchText) { _, newValue in
            viewModel.search(query: newValue, userLocation: locationManager.location)
        }
        .onChange(of: isSearchFieldFocused) { _, isFocused in
            if isFocused, let detent = sheetDetent {
                // Expand sheet to large when search is focused
                detent.wrappedValue = .large
            }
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
    @Previewable @State var detent: PresentationDetent = .large

    DestinationSearchView(
        onDestinationSelected: { destination in
            print("Selected: \(destination.name ?? "Unknown")")
        },
        sheetDetent: $detent
    )
}
