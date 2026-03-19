//
//  Character.swift
//  RickAndMorty
//
//  Created by Mugrosito on 18/03/26.
//

import Foundation

struct Character: Identifiable, Equatable {
  let id: Int
  let name: String
  let status: CharacterLifeStatus
  let species: String
  let gender: String
  let imageURL: String
  let originName: String
  let locationName: String
  let episodeURLs: [String]
}

enum CharacterLifeStatus: Equatable {
  case alive
  case dead
  case unknown
  
  var title: String {
    switch self {
      case .alive:
        return "Alive"
      case .dead:
        return "Dead"
      case .unknown:
        return "Unknown"
    }
  }
}

enum CharacterStatusFilter: String, CaseIterable, Identifiable, Equatable {
  case all
  case alive
  case dead
  case unknown
  
  var id: String { rawValue }
  
  var title: String {
    switch self {
      case .all:
        return "All"
      case .alive:
        return "Alive"
      case .dead:
        return "Dead"
      case .unknown:
        return "Unknown"
    }
  }
  
  var apiValue: String? {
    switch self {
      case .all:
        return nil
      case .alive:
        return "alive"
      case .dead:
        return "dead"
      case .unknown:
        return "unknown"
    }
  }
}

struct CharactersQuery: Equatable {
  let page: Int
  let name: String?
  let status: CharacterStatusFilter
}

struct CharacterPage: Equatable {
  let characters: [Character]
  let hasMorePages: Bool
}
