//
//  EndPoint.swift
//  RickAndMorty
//
//  Created by Mugrosito on 18/03/26.
//

import Foundation

struct Endpoint {
  let path: String
  let queryItems: [URLQueryItem]
  
  init(path: String, queryItems: [URLQueryItem] = []) {
    self.path = path
    self.queryItems = queryItems
  }
  
  func urlRequest(baseURL: URL) throws -> URLRequest {
    guard var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false) else {
      throw APIError.invalidURL
    }
    
    components.queryItems = queryItems.isEmpty ? nil : queryItems
    
    guard let url = components.url else {
      throw APIError.invalidURL
    }
    
    var request = URLRequest(url: url)
    request.httpMethod = "GET"
    return request
  }
}
