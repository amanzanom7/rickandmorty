//
//  CharacterListViewModel.swift
//  RickAndMorty
//
//  Created by Mugrosito on 18/03/26.
//

import Foundation

@Observable
final class CharacterListViewModel {
  enum State: Equatable {
    case idle
    case loading
    case loaded
    case empty
    case error(String)
  }
  
  var searchText: String = "" {
    didSet {
      guard searchText != oldValue else { return }
      scheduleDebouncedSearch()
    }
  }
  
  var selectedStatus: CharacterStatusFilter = .all {
    didSet {
      guard selectedStatus != oldValue else { return }
      refresh(showLoading: true)
    }
  }
  
  private(set) var characters: [Character] = []
  private(set) var state: State = .idle
  private(set) var isLoadingNextPage = false
  private(set) var hasMorePages = false
  private(set) var loadMoreErrorMessage: String?
  
  @ObservationIgnored
  private let fetchCharactersUseCase: any FetchCharactersUseCase
  
  @ObservationIgnored
  private var currentPage = 1
  
  @ObservationIgnored
  private var searchDebounceTask: Task<Void, Never>?
  
  @ObservationIgnored
  private var refreshTask: Task<Void, Never>?
  
  @ObservationIgnored
  private var nextPageTask: Task<Void, Never>?
  
  //MARK: - Init
  init(fetchCharactersUseCase: any FetchCharactersUseCase) {
    self.fetchCharactersUseCase = fetchCharactersUseCase
  }
  
  deinit {
    searchDebounceTask?.cancel()
    refreshTask?.cancel()
    nextPageTask?.cancel()
  }
  
  //MARK: - Methods
  
  @MainActor
  func onAppear() {
    guard state == .idle else { return }
    refresh(showLoading: true)
  }
  
  @MainActor
  func retry() {
    refresh(showLoading: true)
  }
  
  @MainActor
  func pullToRefresh() async {
    await loadFirstPage(showLoading: false)
  }
  
  @MainActor
  func loadNextPageIfNeeded(currentItem: Character) {
    guard hasMorePages, !isLoadingNextPage else { return }
    guard characters.last?.id == currentItem.id else { return }
    loadNextPage()
  }
  
  @MainActor
  func retryLoadMore() {
    guard hasMorePages else { return }
    loadNextPage()
  }
  
  private func scheduleDebouncedSearch() {
    searchDebounceTask?.cancel()
    
    searchDebounceTask = Task { [weak self] in
      try? await Task.sleep(nanoseconds: 350_000_000)
      guard !Task.isCancelled else { return }
      await self?.loadFirstPage(showLoading: true)
    }
  }
  
  private func refresh(showLoading: Bool) {
    searchDebounceTask?.cancel()
    refreshTask?.cancel()
    
    refreshTask = Task { [weak self] in
      await self?.loadFirstPage(showLoading: showLoading)
    }
  }
  
  @MainActor
  private func loadFirstPage(showLoading: Bool) async {
    nextPageTask?.cancel()
    isLoadingNextPage = false
    loadMoreErrorMessage = nil
    
    if showLoading || characters.isEmpty {
      state = .loading
    }
    
    currentPage = 1
    
    do {
      let page = try await fetchCharactersUseCase.execute(query: makeQuery(page: 1))
      guard !Task.isCancelled else { return }
      
      characters = page.characters
      hasMorePages = page.hasMorePages
      state = characters.isEmpty ? .empty : .loaded
    } catch is CancellationError {
      return
    } catch {
      guard !Task.isCancelled else { return }
      characters = []
      hasMorePages = false
      state = .error(message(from: error))
    }
  }
  
  private func loadNextPage() {
    nextPageTask?.cancel()
    
    nextPageTask = Task { [weak self] in
      await self?.fetchNextPage()
    }
  }
  
  @MainActor
  private func fetchNextPage() async {
    isLoadingNextPage = true
    loadMoreErrorMessage = nil
    
    let nextPage = currentPage + 1
    
    defer {
      isLoadingNextPage = false
    }
    
    do {
      let page = try await fetchCharactersUseCase.execute(query: makeQuery(page: nextPage))
      guard !Task.isCancelled else { return }
      
      currentPage = nextPage
      hasMorePages = page.hasMorePages
      characters.append(contentsOf: page.characters)
      state = characters.isEmpty ? .empty : .loaded
    } catch is CancellationError {
      return
    } catch {
      guard !Task.isCancelled else { return }
      loadMoreErrorMessage = message(from: error)
    }
  }
  
  private func makeQuery(page: Int) -> CharactersQuery {
    let normalizedName = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    
    return CharactersQuery(
      page: page,
      name: normalizedName.isEmpty ? nil : normalizedName,
      status: selectedStatus
    )
  }
  
  private func message(from error: Error) -> String {
    if let localized = error as? LocalizedError,
       let description = localized.errorDescription {
      return description
    }
    
    return "Something went wrong. Please try again."
  }
}
