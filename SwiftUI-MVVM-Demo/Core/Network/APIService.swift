//
//  APIService.swift
//  SwiftUI-MVVM-Demo
//
//  Created by Thant Zin on 2025/10/28.
//

import Foundation

final class APIService {
    static let shared = APIService()
    private init() {}

    /// Generic request that decodes JSON into T
    func request<T: Decodable>(_ url: URL) async throws -> T {
       
        var request = URLRequest(url: url)
        
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw APIError.invalidResponse
        }

        do {
            let decoded = try JSONDecoder().decode(T.self, from: data)
            return decoded
        } catch {
            throw APIError.decodingError(error)
        }
    }
}

enum APIError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case decodingError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .invalidResponse: return "Invalid response from server"
        case .decodingError(let e): return "Failed to decode: \(e.localizedDescription)"
        }
    }
}
