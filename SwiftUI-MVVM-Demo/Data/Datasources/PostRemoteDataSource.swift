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
    private let api: APIService

    init(api: APIService = APIService()) {
        self.api = api
    }

    func fetchPosts() async throws -> [PostModel] {
        guard let url = URL(string: APIConstants.baseURL + APIConstants.postsPath) else {
            throw APIError.invalidURL
        }
        return try await api.get(url)
    }
}
