//
//  CharacterDTO.swift
//  RickAndMorty
//
//  Created by Mugrosito on 18/03/26.
//

import Foundation

struct CharacterListDTO: Decodable {
  struct Info: Decodable {
    let next: String?
  }
  
  let info: Info
  let results: [CharacterDTO]
}

struct CharacterDTO: Decodable {
  struct NamedReferenceDTO: Decodable {
    let name: String
  }
  
  let id: Int
  let name: String
  let status: String
  let species: String
  let gender: String
  let origin: NamedReferenceDTO
  let location: NamedReferenceDTO
  let image: String
  let episode: [String]
  
  func toDomain() -> Character {
    Character(
      id: id,
      name: name,
      status: mapStatus(status),
      species: species,
      gender: gender,
      imageURL: image,
      originName: origin.name,
      locationName: location.name,
      episodeURLs: episode
    )
  }
  
  private func mapStatus(_ rawStatus: String) -> CharacterLifeStatus {
    switch rawStatus.lowercased() {
      case "alive":
        return .alive
      case "dead":
        return .dead
      default:
        return .unknown
    }
  }
}

struct APIErrorDTO: Decodable {
  let error: String
}
