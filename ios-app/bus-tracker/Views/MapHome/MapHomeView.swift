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
    @StateObject private var locationManager = LocationManager()
    @State private var position: MapCameraPosition = .userLocation(fallback: .automatic)

    var body: some View {
        ZStack {
            Map(position: $position) {
                UserAnnotation()
            }
            .mapStyle(.standard(pointsOfInterest: .excludingAll))
            .mapControls {
                MapUserLocationButton()
                MapCompass()
                MapScaleView()
            }
            .ignoresSafeArea()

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
        .onAppear {
            locationManager.requestPermission()
        }
    }
}

#Preview {
    MapHomeView()
}
