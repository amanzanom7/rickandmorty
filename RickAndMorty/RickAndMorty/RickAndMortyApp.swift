//
//  RickAndMortyApp.swift
//  RickAndMorty
//
//

import SwiftUI

@main
struct RickAndMortyApp: App {
  private let container = AppContainer()
  
  var body: some Scene {
    WindowGroup {
      ContentView(container: container)
    }
  }
}
