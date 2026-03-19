//
//  CharacterRepository.swift
//  RickAndMorty
//
//  Created by Mugrosito on 18/03/26.
//

import Foundation

final class CharacterRepository: FetchCharacterRepository {
  private let apiClient: any APIClient
  private let decoder: JSONDecoder
  
  init(apiClient: any APIClient, decoder: JSONDecoder = JSONDecoder()) {
    self.apiClient = apiClient
    self.decoder = decoder
  }
  
  func fetchCharacters(query: CharactersQuery) async throws -> CharacterPage {
    var queryItems = [URLQueryItem(name: "page", value: String(query.page))]
    
    if let name = query.name?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty {
      queryItems.append(URLQueryItem(name: "name", value: name))
    }
    
    if let status = query.status.apiValue {
      queryItems.append(URLQueryItem(name: "status", value: status))
    }
    
    let endpoint = Endpoint(path: "character", queryItems: queryItems)
    
    do {
      let data = try await apiClient.request(endpoint)
      let response = try decode(CharacterListDTO.self, from: data)
      
      return CharacterPage(
        characters: response.results.map { $0.toDomain() },
        hasMorePages: response.info.next != nil
      )
    } catch APIError.httpCode(let code, let data) where code == 404 {
      if let payload = try? decoder.decode(APIErrorDTO.self, from: data), payload.error.localizedCaseInsensitiveContains("nothing") {
        return CharacterPage(characters: [], hasMorePages: false)
      }
      
      throw APIError.httpCode(code, data)
    }
  }
  
  func fetchCharacterDetail(id: Int) async throws -> Character {
    let endpoint = Endpoint(path: "character/\(id)")
    let data = try await apiClient.request(endpoint)
    let response = try decode(CharacterDTO.self, from: data)
    return response.toDomain()
  }
  
  private func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
    do {
      return try decoder.decode(T.self, from: data)
    } catch {
      throw APIError.decoding(error)
    }
  }
}
