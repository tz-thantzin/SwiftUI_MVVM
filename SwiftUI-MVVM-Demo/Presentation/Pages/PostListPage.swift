//
//  PostListPage.swift
//  SwiftUI-MVVM-Demo
//
//  Created by Thant Zin on 2025/10/28.
//

import SwiftUI

struct PostListPage: View {
    @StateObject private var vm = PostViewModel(postUseCase: PostUseCase())

    var body: some View {
        NavigationView {
            Group {
                if vm.isLoading && vm.posts.isEmpty {
                    ProgressView("Loading posts...")
                } else if let err = vm.errorMessage {
                    VStack(spacing: 12) {
                        Text("Error")
                            .font(.title2)
                        Text(err)
                            .multilineTextAlignment(.center)
                        Button("Retry") {
                            Task { await vm.fetchPosts() }
                        }
                    }
                    .padding()
                } else {
                    List(vm.posts) { post in
                        NavigationLink(destination: PostDetailView(post: post)) {
                            PostRowView(post: post)
                        }
                    }
                    .listStyle(.plain)
                    .refreshable {
                        await vm.fetchPosts()
                    }
                }
            }
            .navigationTitle("Posts")
        }
        .task {
            // initial fetch
            await vm.fetchPosts()
        }
    }
}

#Preview {
    PostListPage()
}
