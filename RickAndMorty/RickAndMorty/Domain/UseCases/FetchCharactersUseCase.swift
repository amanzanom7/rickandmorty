//
//  FetchCharactersUseCase.swift
//  RickAndMorty
//
//  Created by Mugrosito on 18/03/26.
//

import Foundation

protocol FetchCharactersUseCase {
  func execute(query: CharactersQuery) async throws -> CharacterPage
}

struct DefaultFetchCharactersUseCase: FetchCharactersUseCase {
  private let repository: any FetchCharacterRepository
  
  init(repository: any FetchCharacterRepository) {
    self.repository = repository
  }
  
  func execute(query: CharactersQuery) async throws -> CharacterPage {
    try await repository.fetchCharacters(query: query)
  }
}
