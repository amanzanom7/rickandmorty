//
//  CharacterDetailViewModelTests.swift
//  RickAndMortyTests
//
//  Created by Mugrosito on 18/03/26.
//

import XCTest
@testable import RickAndMorty

@MainActor
final class CharacterDetailViewModelTests: XCTestCase {
  func testOnAppearLoadsCharacterAndDoesNotReloadWhenAlreadyLoaded() async {
    let spy = FetchCharacterDetailUseCaseSpy(
      results: [.success(makeCharacter(id: 42, name: "Birdperson"))]
    )
    
    let viewModel = CharacterDetailViewModel(
      characterID: 42,
      fetchCharacterDetailUseCase: spy
    )
    
    viewModel.onAppear()
    
    await waitUntil("character should load") {
      if case .loaded(let character) = viewModel.state {
        return character.id == 42
      }
      return false
    }
    
    viewModel.onAppear()
    
    let requestedIDs = await spy.recordedIDs()
    XCTAssertEqual(requestedIDs, [42])
  }
  
  func testRetryAfterFailureLoadsCharacter() async {
    let spy = FetchCharacterDetailUseCaseSpy(
      results: [
        .failure(TestLocalizedError("Network unavailable")),
        .success(makeCharacter(id: 7, name: "Squanchy"))
      ]
    )
    
    let viewModel = CharacterDetailViewModel(
      characterID: 7,
      fetchCharacterDetailUseCase: spy
    )
    
    viewModel.onAppear()
    
    await waitUntil("error state should be shown") {
      if case .error(let message) = viewModel.state {
        return message == "Network unavailable"
      }
      return false
    }
    
    viewModel.retry()
    
    await waitUntil("retry should recover and load") {
      if case .loaded(let character) = viewModel.state {
        return character.id == 7
      }
      return false
    }
    
    let requestedIDs = await spy.recordedIDs()
    XCTAssertEqual(requestedIDs, [7, 7])
  }
  
  private func waitUntil(
    _ message: String,
    timeout: TimeInterval = 2.0,
    condition: @escaping @MainActor () -> Bool
  ) async {
    let end = Date().addingTimeInterval(timeout)
    
    while Date() < end {
      if condition() {
        return
      }
      try? await Task.sleep(nanoseconds: 20_000_000)
    }
    
    XCTFail("Timeout: \(message)")
  }
  
  private func makeCharacter(id: Int, name: String) -> Character {
    Character(
      id: id,
      name: name,
      status: .alive,
      species: "Alien",
      gender: "Unknown",
      imageURL: "https://example.com/\(id).png",
      originName: "Planet",
      locationName: "Space",
      episodeURLs: []
    )
  }
}

private actor FetchCharacterDetailUseCaseSpy: FetchCharacterDetailUseCase {
  private var results: [Result<Character, Error>]
  private var requestedIDs: [Int] = []
  
  init(results: [Result<Character, Error>]) {
    self.results = results
  }
  
  func execute(id: Int) async throws -> Character {
    requestedIDs.append(id)
    
    guard !results.isEmpty else {
      throw NSError(domain: "test", code: -1)
    }
    
    return try results.removeFirst().get()
  }
  
  func recordedIDs() -> [Int] {
    requestedIDs
  }
}

private struct TestLocalizedError: LocalizedError {
  let message: String
  
  init(_ message: String) {
    self.message = message
  }
  
  var errorDescription: String? {
    message
  }
}
