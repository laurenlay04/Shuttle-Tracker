//
//  SearchResultRow.swift
//  bus-tracker
//
//  Created on 2/24/26.
//

import SwiftUI

struct SearchResultRow: View {
    let title: String
    let subtitle: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "mappin.circle.fill")
                .foregroundColor(.blue)
                .font(.title3)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.body)
                    .fontWeight(.bold)

                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }

            Spacer()
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(Color(.systemBackground))
        .contentShape(Rectangle())
    }
}

#Preview {
    VStack {
        SearchResultRow(title: "Downtown Station", subtitle: "123 Main St, Downtown")
        SearchResultRow(title: "Central Library", subtitle: "456 Library Ave, City Center")
        SearchResultRow(title: "University Campus", subtitle: "789 College Rd, University District")
    }
}
