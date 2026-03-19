//
//  CharacterRowView.swift
//  RickAndMorty
//
//  Created by Mugrosito on 18/03/26.
//

import SwiftUI

struct CharacterRowView: View {
  let character: Character
  
  var body: some View {
    HStack(spacing: 12) {
      AsyncImage(url: URL(string: character.imageURL)) { phase in
        switch phase {
          case .empty:
            ProgressView()
              .frame(width: 72, height: 72)
          case .success(let image):
            image
              .resizable()
              .scaledToFill()
              .frame(width: 72, height: 72)
              .clipShape(RoundedRectangle(cornerRadius: 10))
          case .failure:
            Image(systemName: "photo")
              .frame(width: 72, height: 72)
              .background(Color.gray.opacity(0.2))
              .clipShape(RoundedRectangle(cornerRadius: 10))
          @unknown default:
            EmptyView()
        }
      }
      
      VStack(alignment: .leading, spacing: 6) {
        Text(character.name)
          .font(.headline)
        
        Text("\(character.status.title) • \(character.species)")
          .font(.subheadline)
          .foregroundStyle(.secondary)
      }
    }
    .padding(.vertical, 6)
  }
}
