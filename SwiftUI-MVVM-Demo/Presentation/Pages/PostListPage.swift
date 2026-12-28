//
//  PostListPage.swift
//  SwiftUI-MVVM-Demo
//
//  Created by Thant Zin on 2025/10/28.
//

import SwiftUI

struct PostListPage: View {
    let viewModel: PostViewModel

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Posts")
        }
        .task {
            await viewModel.fetchPosts()
        }
    }

    @ViewBuilder
    private var content: some View {
        if !viewModel.posts.isEmpty {
            postList
        } else if viewModel.isLoading {
            ProgressView("Loading posts...")
        } else if let message = viewModel.errorMessage {
            errorView(message)
        } else {
            postList
        }
    }

    private var postList: some View {
        List(viewModel.posts) { post in
            NavigationLink(destination: PostDetailView(post: post)) {
                PostRowView(post: post)
            }
        }
        .listStyle(.plain)
        .refreshable {
            await viewModel.fetchPosts()
        }
        .safeAreaInset(edge: .bottom) {
            // Keeps the loaded posts visible when a refresh fails.
            if let message = viewModel.errorMessage {
                Text(message)
                    .font(.footnote)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.thinMaterial)
            }
        }
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 12) {
            Text("Error")
                .font(.title2)
            Text(message)
                .multilineTextAlignment(.center)
            Button("Retry") {
                Task { await viewModel.fetchPosts() }
            }
        }
        .padding()
    }
}

#Preview {
    PostListPage(
        viewModel: PostViewModel(
            postUseCase: PostUseCase(repository: PostRepositoryImpl())
        )
    )
}
