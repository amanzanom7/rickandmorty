//
//  CharacterListViewModelTests.swift
//  RickAndMortyTests
//
//  Created by Mugrosito on 18/03/26.
//

import XCTest
@testable import RickAndMorty

@MainActor
final class CharacterListViewModelTests: XCTestCase {
  func testPaginationAndFilterResetLoadsFromPageOne() async {
    let spy = FetchCharactersUseCaseSpy(
      pages: [
        QueryKey(page: 1, status: .all): CharacterPage(
          characters: [makeCharacter(id: 1), makeCharacter(id: 2)],
          hasMorePages: true
        ),
        QueryKey(page: 2, status: .all): CharacterPage(
          characters: [makeCharacter(id: 3)],
          hasMorePages: false
        ),
        QueryKey(page: 1, status: .alive): CharacterPage(
          characters: [makeCharacter(id: 10, status: .alive)],
          hasMorePages: true
        ),
        QueryKey(page: 2, status: .alive): CharacterPage(
          characters: [makeCharacter(id: 11, status: .alive)],
          hasMorePages: false
        )
      ]
    )
    
    let viewModel = CharacterListViewModel(fetchCharactersUseCase: spy)
    
    viewModel.onAppear()
    await waitUntil("initial page should load") {
      viewModel.characters.map(\.id) == [1, 2]
    }
    
    viewModel.loadNextPageIfNeeded(currentItem: viewModel.characters[1])
    await waitUntil("second page should append") {
      viewModel.characters.map(\.id) == [1, 2, 3]
    }
    
    viewModel.selectedStatus = .alive
    await waitUntil("filter change should reset to page one") {
      viewModel.characters.map(\.id) == [10]
    }
    
    viewModel.loadNextPageIfNeeded(currentItem: viewModel.characters[0])
    await waitUntil("second page of filtered results should load") {
      viewModel.characters.map(\.id) == [10, 11]
    }
    
    let queries = await spy.recordedQueries()
    
    XCTAssertEqual(queries.count, 4)
    XCTAssertEqual(queries.map(\.page), [1, 2, 1, 2])
    XCTAssertEqual(queries.map(\.status), [.all, .all, .alive, .alive])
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
  
  private func makeCharacter(id: Int, status: CharacterLifeStatus = .unknown) -> Character {
    Character(
      id: id,
      name: "Character \(id)",
      status: status,
      species: "Human",
      gender: "Male",
      imageURL: "https://example.com/\(id).png",
      originName: "Earth",
      locationName: "Citadel",
      episodeURLs: []
    )
  }
}

private struct QueryKey: Hashable {
  let page: Int
  let status: CharacterStatusFilter
}

private actor FetchCharactersUseCaseSpy: FetchCharactersUseCase {
  private let pages: [QueryKey: CharacterPage]
  private(set) var queries: [CharactersQuery] = []
  
  init(pages: [QueryKey: CharacterPage]) {
    self.pages = pages
  }
  
  func execute(query: CharactersQuery) async throws -> CharacterPage {
    queries.append(query)
    
    guard let page = await pages[QueryKey(page: query.page, status: query.status)] else {
      throw NSError(domain: "test", code: -1)
    }
    
    return page
  }
  
  func recordedQueries() -> [CharactersQuery] {
    queries
  }
}
