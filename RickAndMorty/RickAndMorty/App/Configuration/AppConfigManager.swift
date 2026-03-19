//
//  AppConfigManager.swift
//  RickAndMorty
//
//  Created by Mugrosito on 18/03/26.
//

import Foundation

enum AppConfigKey: String, CaseIterable {
  case apiBaseURL = "API_BASE_URL"
}

enum AppConfigError: LocalizedError {
  case missingValue(String)
  case invalidValue(String)
  
  var errorDescription: String? {
    switch self {
      case .missingValue(let key):
        return "Missing configuration value for key: \(key)"
      case .invalidValue(let key):
        return "Invalid configuration value for key: \(key)"
    }
  }
}

protocol AppConfigProvider {
  func string(for key: AppConfigKey) throws -> String
  func url(for key: AppConfigKey) throws -> URL
}

struct AppConfigManager: AppConfigProvider {
  private let bundle: Bundle
  
  init(bundle: Bundle = .main) {
    self.bundle = bundle
  }
  
  func string(for key: AppConfigKey) throws -> String {
    guard let value = bundle.object(forInfoDictionaryKey: key.rawValue) as? String else {
      throw AppConfigError.missingValue(key.rawValue)
    }
    
    let normalizedValue = value.trimmingCharacters(in: .whitespacesAndNewlines)
    
    guard !normalizedValue.isEmpty else {
      throw AppConfigError.missingValue(key.rawValue)
    }
    
    return normalizedValue
  }
  
  func url(for key: AppConfigKey) throws -> URL {
    let rawValue = try string(for: key)
    
    guard let value = URL(string: rawValue), value.scheme != nil else {
      throw AppConfigError.invalidValue(key.rawValue)
    }
    
    return value
  }
}
