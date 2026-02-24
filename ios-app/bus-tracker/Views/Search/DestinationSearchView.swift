//
//  DestinationSearchView.swift
//  bus-tracker
//
//  Created on 2/24/26.
//

import SwiftUI

struct DestinationSearchView: View {
    @State private var searchText: String = ""
    @FocusState private var isSearchFieldFocused: Bool
    @Environment(\.dismiss) private var dismiss

    // Mock search results, replace later with destination query
    private let mockResults = [
        "Downtown Station",
        "Central Library",
        "University Campus",
        "City Hall",
        "Shopping Mall"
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
                            ForEach(filteredResults, id: \.self) { result in
                                SearchResultRow(title: result)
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

    private var filteredResults: [String] {
        if searchText.isEmpty {
            return mockResults
        } else {
            return mockResults.filter { $0.localizedCaseInsensitiveContains(searchText) }
        }
    }

    //Later, use this to set as destination in route plan
    private func handleDestinationSelected(_ destination: String) {
        print("Selected destination: \(destination)")
    }
}

#Preview {
    DestinationSearchView()
}
