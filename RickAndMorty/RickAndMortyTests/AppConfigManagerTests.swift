//
//  AppConfigManagerTests.swift
//  AppConfigManagerTests
//
//  Created by Mugrosito on 18/03/26.
//

import XCTest
@testable import RickAndMorty

final class AppConfigManagerTests: XCTestCase {
  func testStringReadsAndTrimsValue() throws {
    let bundle = try makeBundle(
      info: [
        AppConfigKey.apiBaseURL.rawValue: "  https://rickandmortyapi.com/api/  "
      ]
    )
    
    let manager = AppConfigManager(bundle: bundle)
    
    let value = try manager.string(for: .apiBaseURL)
    
    XCTAssertEqual(value, "https://rickandmortyapi.com/api/")
  }
  
  func testURLParsesValidValue() throws {
    let bundle = try makeBundle(
      info: [
        AppConfigKey.apiBaseURL.rawValue: "https://rickandmortyapi.com/api/"
      ]
    )
    
    let manager = AppConfigManager(bundle: bundle)
    
    let value = try manager.url(for: .apiBaseURL)
    
    XCTAssertEqual(value.absoluteString, "https://rickandmortyapi.com/api/")
  }
  
  func testStringThrowsMissingValueWhenKeyDoesNotExist() throws {
    let bundle = try makeBundle(info: [:])
    let manager = AppConfigManager(bundle: bundle)
    
    do {
      _ = try manager.string(for: .apiBaseURL)
      XCTFail("Expected AppConfigurationError.missingValue")
    } catch let error as AppConfigError {
      switch error {
        case .missingValue(let key):
          XCTAssertEqual(key, AppConfigKey.apiBaseURL.rawValue)
        default:
          XCTFail("Expected missingValue, got \(error)")
      }
    } catch {
      XCTFail("Expected AppConfigurationError, got \(error)")
    }
  }
  
  func testURLThrowsInvalidValueForMalformedURL() throws {
    let bundle = try makeBundle(
      info: [
        AppConfigKey.apiBaseURL.rawValue: "rickandmortyapi.com/api/"
      ]
    )
    
    let manager = AppConfigManager(bundle: bundle)
    
    do {
      _ = try manager.url(for: .apiBaseURL)
      XCTFail("Expected AppConfigurationError.invalidValue")
    } catch let error as AppConfigError {
      switch error {
        case .invalidValue(let key):
          XCTAssertEqual(key, AppConfigKey.apiBaseURL.rawValue)
        default:
          XCTFail("Expected invalidValue, got \(error)")
      }
    } catch {
      XCTFail("Expected AppConfigurationError, got \(error)")
    }
  }
  
  private func makeBundle(info: [String: Any]) throws -> Bundle {
    let baseURL = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    let bundleURL = baseURL
      .appendingPathComponent("AppConfigurationTests-\(UUID().uuidString)", isDirectory: true)
      .appendingPathExtension("bundle")
    
    try FileManager.default.createDirectory(
      at: bundleURL,
      withIntermediateDirectories: true
    )
    
    var plist: [String: Any] = [
      "CFBundleIdentifier": "com.test.config.\(UUID().uuidString)",
      "CFBundleName": "AppConfigurationTests",
      "CFBundleVersion": "1",
      "CFBundleShortVersionString": "1.0"
    ]
    
    for (key, value) in info {
      plist[key] = value
    }
    
    let data = try PropertyListSerialization.data(
      fromPropertyList: plist,
      format: .xml,
      options: 0
    )
    
    try data.write(to: bundleURL.appendingPathComponent("Info.plist"))
    
    addTeardownBlock {
      try? FileManager.default.removeItem(at: bundleURL)
    }
    
    guard let bundle = Bundle(url: bundleURL) else {
      throw NSError(domain: "AppConfigurationManagerTests", code: -1)
    }
    
    return bundle
  }
}
