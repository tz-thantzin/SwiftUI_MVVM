//
//  PostUseCase.swift
//  SwiftUI-MVVM-Demo
//
//  Created by Thant Zin on 2025/10/28.
//

import Foundation

/// The source of posts. The data layer provides the implementation.
protocol PostRepositoryProtocol {
    func getPosts() async throws -> [Post]
}

struct PostUseCase {
    private let repository: PostRepositoryProtocol

    init(repository: PostRepositoryProtocol) {
        self.repository = repository
    }

    func getPosts() async throws -> [Post] {
        try await repository.getPosts()
    }
}
