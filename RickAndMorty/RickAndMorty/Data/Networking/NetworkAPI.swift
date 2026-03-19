//
//  NetworkAPI.swift
//  RickAndMorty
//
//  Created by Mugrosito on 18/03/26.
//

import Foundation

final class NetworkAPI: APIClient {
  private let baseURL: URL
  private let session: URLSession
  
  init(baseURL: URL, session: URLSession = .shared) {
    self.baseURL = baseURL
    self.session = session
  }
  
  func request(_ endpoint: Endpoint) async throws -> Data {
    let request = try endpoint.urlRequest(baseURL: baseURL)
    
    do {
      let (data, response) = try await session.data(for: request)
      
      guard let httpResponse = response as? HTTPURLResponse else {
        throw APIError.invalidResponse
      }
      
      guard 200 ..< 300 ~= httpResponse.statusCode else {
        throw APIError.httpCode(httpResponse.statusCode, data)
      }
      
      return data
    } catch let apiError as APIError {
      throw apiError
    } catch {
      throw APIError.transport(error)
    }
  }
}
