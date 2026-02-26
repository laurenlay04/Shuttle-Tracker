import SwiftUI

struct WhereToSheetView: View {
    let onSearchTap: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Button(action: onSearchTap) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.black)
                    Text("Where to?")
                        .foregroundStyle(.black.opacity(0.4))
                    Spacer()
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 14)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.black, lineWidth: 1.5)
                )
            }
            .padding(.horizontal, 16)

            Spacer()
        }
        .padding(.top, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
