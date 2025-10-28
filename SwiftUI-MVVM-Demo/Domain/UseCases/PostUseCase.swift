//
//  PostUseCase.swift
//  SwiftUI-MVVM-Demo
//
//  Created by Thant Zin on 2025/10/28.
//

import Foundation

struct PostUseCase {
    private let repository: PostRepositoryProtocol

    init(repository: PostRepositoryProtocol = PostRepositoryImpl()) {
        self.repository = repository
    }

    func getPosts() async throws -> [Post] {
        try await repository.getPosts()
    }
}
