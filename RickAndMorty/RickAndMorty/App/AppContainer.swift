//
//  AppContainer.swift
//  RickAndMorty
//
//  Created by Mugrosito on 18/03/26.
//

import Foundation

final class AppContainer {
  private let fetchCharactersUseCase: any FetchCharactersUseCase
  private let fetchCharacterDetailUseCase: any FetchCharacterDetailUseCase
  
  init(configuration: any AppConfigProvider = AppConfigManager()) {
    let baseURL: URL
    
    do {
      baseURL = try configuration.url(for: .apiBaseURL)
    } catch {
      preconditionFailure(error.localizedDescription)
    }
    
    let apiClient = NetworkAPI(baseURL: baseURL)
    let repository = CharacterRepository(apiClient: apiClient)
    
    self.fetchCharactersUseCase = DefaultFetchCharactersUseCase(repository: repository)
    self.fetchCharacterDetailUseCase = DefaultFetchCharacterDetailUseCase(repository: repository)
  }
  
  func makeCharacterListViewModel() -> CharacterListViewModel {
    CharacterListViewModel(fetchCharactersUseCase: fetchCharactersUseCase)
  }
  
  func makeCharacterDetailViewModel(id: Int) -> CharacterDetailViewModel {
    CharacterDetailViewModel(
      characterID: id,
      fetchCharacterDetailUseCase: fetchCharacterDetailUseCase
    )
  }
}
