//
//  ContentView.swift
//  RickAndMorty
//
//

import SwiftUI

struct ContentView: View {
  private let container: AppContainer
  @State private var listViewModel: CharacterListViewModel
  
  init(container: AppContainer) {
    self.container = container
    _listViewModel = State(initialValue: container.makeCharacterListViewModel())
  }
  
  var body: some View {
    NavigationStack {
      CharacterListView(viewModel: listViewModel)
        .navigationDestination(for: Int.self) { id in
          CharacterDetailView(viewModel: container.makeCharacterDetailViewModel(id: id))
        }
    }
  }
}
