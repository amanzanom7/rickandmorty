//
//  FetchCharacterRepository.swift
//  RickAndMorty
//
//  Created by Mugrosito on 18/03/26.
//

import Foundation

protocol FetchCharacterRepository {
  func fetchCharacters(query: CharactersQuery) async throws -> CharacterPage
  func fetchCharacterDetail(id: Int) async throws -> Character
}
