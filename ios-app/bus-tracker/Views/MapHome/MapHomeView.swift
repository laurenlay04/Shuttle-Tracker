//
//  MapHomeView.swift
//  bus-tracker
//
//  Created on 2/24/26.
//

import SwiftUI
import MapKit

struct MapHomeView: View {
    @State private var showSearch = false

    var body: some View {
        ZStack {
            // Map placeholder (will be replaced with actual map later)
            Map()
                .ignoresSafeArea()

            // Search button to trigger search view
            VStack {
                Spacer()

                Button(action: {
                    showSearch = true
                }) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                        Text("Where to?")
                            .fontWeight(.medium)
                        Spacer()
                    }
                    .padding()
                    .background(.white)
                    .cornerRadius(10)
                    .shadow(radius: 5)
                    .padding(.horizontal)
                }
                .foregroundColor(.primary)

                Spacer()
                    .frame(height: 20)
            }
        }
        .sheet(isPresented: $showSearch) {
            DestinationSearchView()
        }
    }
}

#Preview {
    MapHomeView()
}
