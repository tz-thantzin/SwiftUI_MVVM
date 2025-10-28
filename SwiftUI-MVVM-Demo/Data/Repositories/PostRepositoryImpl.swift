//
//  PostRepositoryImpl.swift
//  SwiftUI-MVVM-Demo
//
//  Created by Thant Zin on 2025/10/28.
//

import Foundation

protocol PostRepositoryProtocol {
    func getPosts() async throws -> [Post]
}

final class PostRepositoryImpl: PostRepositoryProtocol {
    private let remote: PostRemoteDataSourceProtocol

    init(remote: PostRemoteDataSourceProtocol = PostRemoteDataSource()) {
        self.remote = remote
    }

    func getPosts() async throws -> [Post] {
        let models = try await remote.fetchPosts()
        // map to domain entity
        return models.map { Post(id: $0.id, userId: $0.userId, title: $0.title, body: $0.body) }
    }
}
