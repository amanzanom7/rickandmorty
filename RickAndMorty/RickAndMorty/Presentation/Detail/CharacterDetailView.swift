//
//  CharacterDetailView.swift
//  RickAndMorty
//
//  Created by Mugrosito on 18/03/26.
//

import SwiftUI

struct CharacterDetailView: View {
  @State private var viewModel: CharacterDetailViewModel
  
  init(viewModel: CharacterDetailViewModel) {
    _viewModel = State(initialValue: viewModel)
  }
  
  var body: some View {
    Group {
      switch viewModel.state {
        case .loading:
          VStack {
            Spacer()
            ProgressView("Loading details...")
            Spacer()
          }
        case .error(let message):
          VStack(spacing: 12) {
            Image(systemName: "xmark.octagon")
              .font(.title2)
            Text("Could not load character")
              .font(.headline)
            Text(message)
              .font(.subheadline)
              .foregroundStyle(.secondary)
              .multilineTextAlignment(.center)
            Button("Retry") {
              viewModel.retry()
            }
            .buttonStyle(.borderedProminent)
          }
          .padding()
        case .loaded(let character):
          ScrollView {
            VStack(alignment: .leading, spacing: 16) {
              AsyncImage(url: URL(string: character.imageURL)) { phase in
                switch phase {
                  case .empty:
                    ProgressView()
                      .frame(maxWidth: .infinity, minHeight: 260)
                  case .success(let image):
                    image
                      .resizable()
                      .scaledToFill()
                      .frame(maxWidth: .infinity, minHeight: 260, maxHeight: 320)
                      .clipShape(RoundedRectangle(cornerRadius: 12))
                  case .failure:
                    Image(systemName: "photo")
                      .frame(maxWidth: .infinity, minHeight: 260)
                      .background(Color.gray.opacity(0.2))
                      .clipShape(RoundedRectangle(cornerRadius: 12))
                  @unknown default:
                    EmptyView()
                }
              }
              
              Text(character.name)
                .font(.title.bold())
              
              detailRow(title: "Status", value: character.status.title)
              detailRow(title: "Species", value: character.species)
              detailRow(title: "Gender", value: character.gender)
              detailRow(title: "Origin", value: character.originName)
              detailRow(title: "Location", value: character.locationName)
              detailRow(title: "Episodes", value: String(character.episodeURLs.count))
            }
            .padding()
          }
      }
    }
    .navigationTitle("Character")
    .navigationBarTitleDisplayMode(.inline)
    .task {
      viewModel.onAppear()
    }
  }
  
  private func detailRow(title: String, value: String) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(title)
        .font(.caption)
        .foregroundStyle(.secondary)
      Text(value)
        .font(.body)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}
