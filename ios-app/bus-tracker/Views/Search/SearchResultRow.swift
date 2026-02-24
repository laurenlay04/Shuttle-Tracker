//
//  SearchResultRow.swift
//  bus-tracker
//
//  Created on 2/24/26.
//

import SwiftUI

struct SearchResultRow: View {
    let title: String

    var body: some View {
        HStack {
            Image(systemName: "mappin.circle.fill")
                .foregroundColor(.blue)
                .font(.title3)

            Text(title)
                .font(.body)

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
                .font(.caption)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(Color(.systemBackground))
        .contentShape(Rectangle())
    }
}

#Preview {
    VStack {
        SearchResultRow(title: "Downtown Station")
        SearchResultRow(title: "Central Library")
        SearchResultRow(title: "University Campus")
    }
}
