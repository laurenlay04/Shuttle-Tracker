import SwiftUI

struct WhereToSheetView: View {
    let onSearchTap: () -> Void

    var body: some View {
        Button(action: onSearchTap) {
            HStack(spacing: 16) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.black)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Where to?")
                        .font(.headline)
                        .foregroundStyle(.black)
                    Text("Find route")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
        }
        .padding(.horizontal, 16)
    }
}
