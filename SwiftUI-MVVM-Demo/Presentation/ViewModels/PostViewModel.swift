//
//  PostViewModel.swift
//  SwiftUI-MVVM-Demo
//
//  Created by Thant Zin on 2025/10/28.
//

import Foundation
import Combine

@MainActor
final class PostViewModel: ObservableObject {
    @Published var posts: [Post] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let postUseCase: PostUseCase

    init(postUseCase: PostUseCase) {
        self.postUseCase = postUseCase
    }

    func fetchPosts() async {
        isLoading = true
        errorMessage = nil
        do {
            let result = try await postUseCase.getPosts()
            posts = result
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
