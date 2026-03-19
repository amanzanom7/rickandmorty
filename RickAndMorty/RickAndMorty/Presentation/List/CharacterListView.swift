//
//  CharacterListView.swift
//  RickAndMorty
//
//  Created by Mugrosito on 18/03/26.
//

import SwiftUI

struct CharacterListView: View {
  @State private var viewModel: CharacterListViewModel
  
  init(viewModel: CharacterListViewModel) {
    _viewModel = State(initialValue: viewModel)
  }
  
  var body: some View {
    VStack {
      Picker("Status", selection: $viewModel.selectedStatus) {
        ForEach(CharacterStatusFilter.allCases) { filter in
          Text(filter.title)
            .tag(filter)
        }
      }
      .pickerStyle(.segmented)
      .padding(.horizontal)
      .padding(.vertical, 8)
      
      Divider()
      
      content
    }
    .navigationTitle("Characters")
    .searchable(text: $viewModel.searchText, prompt: "Search by name")
    .task {
      viewModel.onAppear()
    }
  }
  
  @ViewBuilder
  private var content: some View {
    switch viewModel.state {
      case .idle, .loading:
        if viewModel.characters.isEmpty {
          VStack {
            Spacer()
            
            ProgressView("Loading characters...")
            
            Spacer()
          }
        } else {
          characterList
        }
      case .loaded:
        characterList
      case .empty:
        ContentUnavailableView(
          "No characters found",
          systemImage: "magnifyingglass",
          description: Text("Try changing your search or status filter."))
      case .error(let message):
        VStack(spacing: 12) {
          Image(systemName: "exclamationmark.triangle")
            .font(.title2)
          Text("Could not load characters")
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
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
  }
  
  private var characterList: some View {
    List {
      ForEach(viewModel.characters) { character in
        NavigationLink(value: character.id) {
          CharacterRowView(character: character)
        }
        .onAppear {
          viewModel.loadNextPageIfNeeded(currentItem: character)
        }
      }
      
      if viewModel.isLoadingNextPage {
        HStack {
          Spacer()
          ProgressView()
          Spacer()
        }
      }
      
      if let loadMoreErrorMessage = viewModel.loadMoreErrorMessage {
        VStack(spacing: 8) {
          Text(loadMoreErrorMessage)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
          Button("Retry") {
            viewModel.retryLoadMore()
          }
          .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
      }
    }
    .scrollDismissesKeyboard(.immediately)
    .listStyle(.plain)
    .refreshable {
      await viewModel.pullToRefresh()
    }
  }
}
