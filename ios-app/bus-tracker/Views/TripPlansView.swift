//
//  TripPlansView.swift
//  bus-tracker
//
//  TEMPORARY MOCKUP - Shows route options
//  TODO: Implement full view with real data
//

import SwiftUI

struct TripPlansView: View {
    let originLat: Double
    let originLon: Double
    let destinationLat: Double
    let destinationLon: Double

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            Text("Trip Plans")
                .font(.largeTitle)
                .bold()

            Text("TEMPORARY MOCKUP")
                .font(.caption)
                .foregroundColor(.gray)

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                Text("Origin:")
                    .font(.headline)
                Text("Lat: \(originLat), Lon: \(originLon)")
                    .font(.body)
                    .foregroundColor(.secondary)

                Text("Destination:")
                    .font(.headline)
                Text("Lat: \(destinationLat), Lon: \(destinationLon)")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(10)

            Text("Route options will appear here")
                .foregroundColor(.gray)
                .italic()

            Spacer()
        }
        .padding()
        .navigationTitle("Route Options")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    dismiss()
                }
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
            destinationLon: -97.952682
        )
    }
}
