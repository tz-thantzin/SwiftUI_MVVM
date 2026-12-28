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
    @Published private(set) var posts: [Post] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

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
        } catch is CancellationError {
            // The user left the screen or refreshed again.
        } catch let error as URLError where error.code == .cancelled {
            // URLSession reports a cancelled request with its own error.
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
