import SwiftUI
import MapKit

struct MapHomeView: View {
    var body: some View {
        Map()
            .mapStyle(.standard(pointsOfInterest: .excludingAll))
            .ignoresSafeArea()
    }
}

