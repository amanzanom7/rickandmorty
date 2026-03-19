//
//  CharacterDetailViewModel.swift
//  RickAndMorty
//
//  Created by Mugrosito on 18/03/26.
//

import Foundation

@Observable
final class CharacterDetailViewModel {
  enum State: Equatable {
    case loading
    case loaded(Character)
    case error(String)
  }
  
  private(set) var state: State = .loading
  
  @ObservationIgnored
  private let characterID: Int
  
  @ObservationIgnored
  private let fetchCharacterDetailUseCase: any FetchCharacterDetailUseCase
  
  @ObservationIgnored
  private var task: Task<Void, Never>?
  
  init(characterID: Int, fetchCharacterDetailUseCase: any FetchCharacterDetailUseCase) {
    self.characterID = characterID
    self.fetchCharacterDetailUseCase = fetchCharacterDetailUseCase
  }
  
  deinit {
    task?.cancel()
  }
  
  @MainActor
  func onAppear() {
    if case .loaded = state {
      return
    }
    
    loadCharacter()
  }
  
  @MainActor
  func retry() {
    loadCharacter()
  }
  
  @MainActor
  private func loadCharacter() {
    task?.cancel()
    state = .loading
    
    task = Task { @MainActor [weak self] in
      guard let self else { return }
      
      do {
        let character = try await fetchCharacterDetailUseCase.execute(id: characterID)
        guard !Task.isCancelled else { return }
        state = .loaded(character)
      } catch is CancellationError {
        return
      } catch {
        guard !Task.isCancelled else { return }
        state = .error(message(from: error))
      }
    }
  }
  
  private func message(from error: Error) -> String {
    if let localized = error as? LocalizedError,
       let description = localized.errorDescription {
      return description
    }
    
    return "Could not load character details."
  }
}
