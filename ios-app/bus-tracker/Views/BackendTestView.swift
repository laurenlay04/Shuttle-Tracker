//
//  BackendTestView.swift
//  bus-tracker
//
//  Debug view to test all 3 backend queries
//

import SwiftUI

struct BackendTestView: View {

    @State private var isLoading = false
    @State private var planResult: String = "Not tested yet"
    @State private var stopsResult: String = "Not tested yet"
    @State private var vehiclesResult: String = "Not tested yet"

    // Test coordinates (San Marcos area)
    let testOriginLat = 29.890191
    let testOriginLon = -97.941246
    let testDestLat = 29.890971
    let testDestLon = -97.952682

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                Text("Backend API Test")
                    .font(.largeTitle)
                    .bold()
                    .padding(.bottom)

                // Test button
                Button(action: testAllQueries) {
                    HStack {
                        if isLoading {
                            ProgressView()
                                .tint(.white)
                        }
                        Text(isLoading ? "Testing..." : "Run All Tests")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(isLoading ? Color.gray : Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                .disabled(isLoading)

                Divider()

                // Test 1: Plan Connection
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "map")
                        Text("1. Plan Connection (OTP)")
                            .font(.headline)
                    }

                    Text(planResult)
                        .font(.system(.caption, design: .monospaced))
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }

                // Test 2: Nearby Stops
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "mappin.circle")
                        Text("2. Nearby Stops (OTP)")
                            .font(.headline)
                    }

                    Text(stopsResult)
                        .font(.system(.caption, design: .monospaced))
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }

                // Test 3: Active Vehicles
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "bus")
                        Text("3. Active Vehicles")
                            .font(.headline)
                    }

                    Text(vehiclesResult)
                        .font(.system(.caption, design: .monospaced))
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }
            }
            .padding()
        }
        .navigationTitle("Backend Tests")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Test Functions

    func testAllQueries() {
        isLoading = true

        Task {
            await testPlanConnection()
            await testNearbyStops()
            await testActiveVehicles()

            await MainActor.run {
                isLoading = false
            }
        }
    }

    func testPlanConnection() async {
        await MainActor.run {
            planResult = "Testing..."
        }

        do {
            let result = try await OTPService.shared.fetchPlanConnection(
                originLat: testOriginLat,
                originLon: testOriginLon,
                destinationLat: testDestLat,
                destinationLon: testDestLon
            )

            let summary = """
            ✅ SUCCESS
            Itineraries: \(result.edges.count)
            First route:
              Start: \(result.edges.first?.node.start ?? "N/A")
              Transfers: \(result.edges.first?.node.numberOfTransfers ?? 0)
              Legs: \(result.edges.first?.node.legs.count ?? 0)
              Walk distance: \(result.edges.first?.node.walkDistance ?? 0)m
            """

            await MainActor.run {
                planResult = summary
            }

        } catch {
            await MainActor.run {
                planResult = "❌ ERROR: \(error.localizedDescription)"
            }
        }
    }

    func testNearbyStops() async {
        await MainActor.run {
            stopsResult = "Testing..."
        }

        do {
            let result = try await OTPService.shared.fetchNearbyStops(
                latitude: testOriginLat,
                longitude: testOriginLon
            )

            let summary = """
            ✅ SUCCESS
            Nearby stops (300m): \(result.nearby.edges.count)
            Expanded stops (800m): \(result.expanded.edges.count)
            First stop: \(result.nearby.edges.first?.node.stop.name ?? "N/A")
            Distance: \(result.nearby.edges.first?.node.distance ?? 0)m
            """

            await MainActor.run {
                stopsResult = summary
            }

        } catch {
            await MainActor.run {
                stopsResult = "❌ ERROR: \(error.localizedDescription)"
            }
        }
    }

    func testActiveVehicles() async {
        await MainActor.run {
            vehiclesResult = "Testing..."
        }

        do {
            let result = try await VehicleService.shared.fetchActiveVehicles()

            let summary = """
            ✅ SUCCESS
            Active vehicles: \(result.count)
            Last updated: \(result.lastUpdated)
            First vehicle:
              Name: \(result.vehicles.first?.vehicleName ?? "N/A")
              Route: \(result.vehicles.first?.routeName ?? "N/A")
              Position: (\(result.vehicles.first?.latitude ?? 0), \(result.vehicles.first?.longitude ?? 0))
              Status: \(result.vehicles.first?.status ?? "N/A")
            """

            await MainActor.run {
                vehiclesResult = summary
            }

        } catch {
            await MainActor.run {
                vehiclesResult = "❌ ERROR: \(error.localizedDescription)"
            }
        }
    }
}

#Preview {
    NavigationStack {
        BackendTestView()
    }
}
