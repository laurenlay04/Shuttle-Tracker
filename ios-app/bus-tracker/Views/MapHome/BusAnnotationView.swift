import SwiftUI

/// A map annotation icon representing a live bus on the map.
/// Displays a black circle with a white bus SF Symbol inside.

struct BusAnnotationView: View 
{
    var body: some View 
    {
        ZStack 
        {
            // Black circle background
            Circle()
                .fill(Color.black)
                .frame(width: 36, height: 36)
                .shadow(color: .black.opacity(0.25), radius: 3, x: 0, y: 2)

            // White bus icon
            Image(systemName: "bus.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
        }
    }
}

#Preview 
{
    BusAnnotationView()
}