//
//  DestinationSearchView.swift
//  bus-tracker
//
//  Created on 2/24/26.
//

import SwiftUI

struct MockDestination: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let address: String
}

struct DestinationSearchView: View {
    @State private var searchText: String = ""
    @FocusState private var isSearchFieldFocused: Bool
    @Environment(\.dismiss) private var dismiss

    // Mock search results, replace later with destination query
    private let mockResults = [
        MockDestination(name: "Downtown Station", address: "123 Main St, Downtown"),
        MockDestination(name: "Central Library", address: "456 Library Ave, City Center"),
        MockDestination(name: "University Campus", address: "789 College Rd, University District"),
        MockDestination(name: "City Hall", address: "101 Government Plaza, Downtown"),
        MockDestination(name: "Shopping Mall", address: "555 Commerce Blvd, West End")
    ]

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
                        VStack(spacing: 0) {
                            ForEach(filteredResults) { result in
                                SearchResultRow(title: result.name, subtitle: result.address)
                                    .onTapGesture {
                                        handleDestinationSelected(result)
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
        }
    }

    private var filteredResults: [MockDestination] {
        if searchText.isEmpty {
            return mockResults
        } else {
            return mockResults.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.address.localizedCaseInsensitiveContains(searchText)
            }
        }
    }

    //Later, use this to set as destination in route plan
    private func handleDestinationSelected(_ destination: MockDestination) {
        print("Selected destination: \(destination.name) at \(destination.address)")
    }
}

#Preview {
    DestinationSearchView()
}
