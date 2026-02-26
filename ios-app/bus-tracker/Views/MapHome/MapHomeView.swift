import SwiftUI
import MapKit

struct MapHomeView: View {
    private enum Modal: String, Identifiable {
        case destinationSearch

        var id: String { rawValue }
    }

    private static let minimumSheetHeight: CGFloat = 120
    private let compactDetent: PresentationDetent = .height(Self.minimumSheetHeight)
    @State private var selectedDetent: PresentationDetent = .height(Self.minimumSheetHeight)
    @State private var activeModal: Modal?
    @State private var position: MapCameraPosition = .userLocation(fallback: .automatic)

    var body: some View {
        Map(position: $position)
            .mapStyle(.standard(pointsOfInterest: .excludingAll))
            .ignoresSafeArea()
            .sheet(isPresented: .constant(true)) {
                WhereToSheetView {
                    activeModal = .destinationSearch
                }
                    .presentationDetents([compactDetent, .large], selection: $selectedDetent)
                    .presentationDragIndicator(.visible)
                    .presentationBackground(.white)
                    .presentationBackgroundInteraction(.enabled(upThrough: compactDetent))
                    .interactiveDismissDisabled()
                    .fullScreenCover(item: $activeModal) { modal in
                        switch modal {
                        case .destinationSearch:
                            DestinationSearchView()
                        }
                    }
            }
    }
}
