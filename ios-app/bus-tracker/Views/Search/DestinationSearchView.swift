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

    @StateObject private var locationManager = LocationManager()
    @StateObject private var viewModel = SearchViewModel()

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 0) {
                //Search bar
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
                .padding(.top, 12)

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
                                        handleDestinationSelected(result)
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
            isSearchFieldFocused = true
            locationManager.requestPermission()
        }
        .onChange(of: searchText) { _, newValue in
            viewModel.search(query: newValue, userLocation: locationManager.location)
        }
    }

    // Later, use this to set as destination in route plan
    private func handleDestinationSelected(_ destination: MKMapItem) {
        let address = viewModel.formatAddress(destination)
        let coordinate = destination.placemark.coordinate

        print("Selected destination: \(destination.name ?? "Unknown") at \(address)")
        print("Coordinates: \(coordinate.latitude), \(coordinate.longitude)")
    }
}

#Preview {
    DestinationSearchView()
}
