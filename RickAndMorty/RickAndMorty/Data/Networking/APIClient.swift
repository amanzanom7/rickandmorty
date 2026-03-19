//
//  APIClient.swift
//  RickAndMorty
//
//  Created by Mugrosito on 18/03/26.
//

import Foundation

enum APIError: LocalizedError {
  case invalidURL
  case transport(Error)
  case invalidResponse
  case httpCode(Int, Data)
  case decoding(Error)
  
  var errorDescription: String? {
    switch self {
      case .invalidURL:
        return "Invalid URL"
      case .transport(let error):
        return error.localizedDescription
      case .invalidResponse:
        return "Invalid server response"
      case .httpCode(let code, _):
        return "HTTP error \(code)"
      case .decoding:
        return "Could not parse server data"
    }
  }
}

protocol APIClient {
  func request(_ endpoint: Endpoint) async throws -> Data
}
