//
//  FetchCharacterDetailUseCase.swift
//  RickAndMorty
//
//  Created by Mugrosito on 18/03/26.
//

import Foundation

protocol FetchCharacterDetailUseCase {
  func execute(id: Int) async throws -> Character
}

struct DefaultFetchCharacterDetailUseCase: FetchCharacterDetailUseCase {
  private let repository: any FetchCharacterRepository
  
  init(repository: any FetchCharacterRepository) {
    self.repository = repository
  }
  
  func execute(id: Int) async throws -> Character {
    try await repository.fetchCharacterDetail(id: id)
  }
}
