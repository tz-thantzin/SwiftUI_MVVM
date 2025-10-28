//
//  PostRemoteDataSource.swift
//  SwiftUI-MVVM-Demo
//
//  Created by Thant Zin on 2025/10/28.
//

import Foundation

protocol PostRemoteDataSourceProtocol {
    func fetchPosts() async throws -> [PostModel]
}

final class PostRemoteDataSource: PostRemoteDataSourceProtocol {
    func fetchPosts() async throws -> [PostModel] {
        guard let url = URL(string: APIConstants.baseURL + APIConstants.postsPath) else {
            throw APIError.invalidURL
        }
        return try await APIService.shared.request(url)
    }
}
