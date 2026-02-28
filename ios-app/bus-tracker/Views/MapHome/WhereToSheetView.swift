import SwiftUI

struct WhereToSheetView: View {
    let onSearchTap: () -> Void

    var body: some View {
        VStack(spacing: 16) {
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
            }
            .padding(.horizontal, 16)

            Spacer()
        }
        .padding(.top, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
