//
//  CharacterRepositoryTests.swift
//  RickAndMortyTests
//
//  Created by Mugrosito on 18/03/26.
//

import XCTest
@testable import RickAndMorty

final class CharacterRepositoryTests: XCTestCase {
  func testFetchCharactersDecodesResponse() async throws {
    let apiClient = APIClientSpy(
      responses: [
        .success(
                    """
                    {
                      "info": { "next": "https://rickandmortyapi.com/api/character?page=2" },
                      "results": [
                        {
                          "id": 1,
                          "name": "Rick Sanchez",
                          "status": "Alive",
                          "species": "Human",
                          "gender": "Male",
                          "origin": { "name": "Earth" },
                          "location": { "name": "Citadel of Ricks" },
                          "image": "https://example.com/rick.png",
                          "episode": ["https://rickandmortyapi.com/api/episode/1"]
                        }
                      ]
                    }
                    """.data(using: .utf8)!
        )
      ]
    )
    
    let repository = await CharacterRepository(apiClient: apiClient)
    
    let page = try await repository.fetchCharacters(
      query: CharactersQuery(page: 1, name: "rick", status: .alive)
    )
    let count = await MainActor.run { page.characters.count }
    XCTAssertEqual(count, 1)
    
    let name: String? = await MainActor.run { page.characters.first?.name }
    XCTAssertEqual(name, "Rick Sanchez")
    
    let status = await MainActor.run { page.characters.first?.status }
    XCTAssertEqual(status, .alive)
    
    let hasMorePages = await MainActor.run { page.hasMorePages }
    XCTAssertTrue(hasMorePages)
    
    let endpoint = await apiClient.recordedEndpoints().first
    let path = await MainActor.run { endpoint?.path }
    XCTAssertEqual(path, "character")
    
    let queryMap = await Dictionary(uniqueKeysWithValues: endpoint?.queryItems.map { ($0.name, $0.value ?? "") } ?? [])
    XCTAssertEqual(queryMap["page"], "1")
    XCTAssertEqual(queryMap["name"], "rick")
    XCTAssertEqual(queryMap["status"], "alive")
  }
  
  func testFetchCharactersReturnsEmptyOnNotFoundNothingPayload() async throws {
    let payload = "{\"error\":\"There is nothing here\"}".data(using: .utf8)!
    
    let apiClient = APIClientSpy(
      responses: [
        .failure(APIError.httpCode(404, payload))
      ]
    )
    
    let repository = await CharacterRepository(apiClient: apiClient)
    
    let page = try await repository.fetchCharacters(
      query: CharactersQuery(page: 1, name: "unknown", status: .all)
    )
    
    let characters = await MainActor.run { page.characters }
    XCTAssertEqual(characters, [])
    
    let hasMorePages = await MainActor.run { page.hasMorePages }
    XCTAssertFalse(hasMorePages)
  }
  
  func testFetchCharactersThrowsDecodingErrorOnMalformedPayload() async {
    let apiClient = APIClientSpy(
      responses: [
        .success(Data("{\"unexpected\":true}".utf8))
      ]
    )
    
    let repository = await CharacterRepository(apiClient: apiClient)
    
    do {
      _ = try await repository.fetchCharacters(
        query: CharactersQuery(page: 1, name: nil, status: .all)
      )
      XCTFail("Expected decoding error")
    } catch let error as APIError {
      if case .decoding = error {
        XCTAssertTrue(true)
      } else {
        XCTFail("Expected APIError.decoding, got \(error)")
      }
    } catch {
      XCTFail("Expected APIError.decoding, got \(error)")
    }
  }
}

private actor APIClientSpy: APIClient {
  private var responses: [Result<Data, Error>]
  private var endpoints: [Endpoint] = []
  
  init(responses: [Result<Data, Error>]) {
    self.responses = responses
  }
  
  func request(_ endpoint: Endpoint) async throws -> Data {
    endpoints.append(endpoint)
    
    guard !responses.isEmpty else {
      throw NSError(domain: "test", code: -1)
    }
    
    return try responses.removeFirst().get()
  }
  
  func recordedEndpoints() -> [Endpoint] {
    endpoints
  }
}
