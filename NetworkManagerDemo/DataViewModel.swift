//
//  DataViewModel.swift
//  NetworkManagerDemo
//
//  Created by Abhineet Chaturvedi on 16/04/26.
//
import SwiftUI

@Observable
class DataViewModel<T: Decodable> {
    var data: [T] = []
    var networkError: Error? = nil
    private let manager = NetworkManager.shared
    var isLoading = false
    let urlString: String
    
    init(urlString: String) {
        self.urlString = urlString
    }
    
    func fetchData() async {
        isLoading = true
        networkError = nil
        defer {
            isLoading = false
        }
        
        #if DEBUG
        try? await Task.sleep(for: .seconds(3))
        #endif
        do {
            data = try await manager.fetchAndDecodeJson(from: urlString)
        } catch {
            self.networkError = error
        }
    }
}


struct Loader: ViewModifier {
    let isLoading: Bool
    let title: String
    func body(content: Content) -> some View {
        if isLoading {
            ProgressView("Loading \(title)")
        } else {
            content
        }
    }
}

extension View {
    func withLoader(isLoading: Bool, title: String) -> some View {
        modifier(Loader(isLoading: isLoading, title: title))
    }
}
