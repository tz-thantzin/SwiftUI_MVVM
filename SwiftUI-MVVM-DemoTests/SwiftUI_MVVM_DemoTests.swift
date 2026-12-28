import Foundation
import Testing
@testable import SwiftUI_MVVM_Demo

private final class FakeRemoteDataSource: PostRemoteDataSourceProtocol {
    var result: Result<[PostModel], Error> = .success([
        PostModel(userId: 2, id: 1, title: "First post", body: "Body")
    ])

    func fetchPosts() async throws -> [PostModel] {
        try result.get()
    }
}

@MainActor
struct PostViewModelTests {
    private let remote = FakeRemoteDataSource()
    private let viewModel: PostViewModel

    init() {
        let repository = PostRepositoryImpl(remote: remote)
        viewModel = PostViewModel(postUseCase: PostUseCase(repository: repository))
    }

    @Test func loadsPosts() async {
        await viewModel.fetchPosts()

        #expect(viewModel.posts.map(\.title) == ["First post"])
        #expect(viewModel.posts.first?.userId == 2)
        #expect(viewModel.errorMessage == nil)
        #expect(!viewModel.isLoading)
    }

    @Test func showsAnErrorWhenLoadingFails() async {
        remote.result = .failure(APIError.invalidResponse)

        await viewModel.fetchPosts()

        #expect(viewModel.posts.isEmpty)
        #expect(viewModel.errorMessage == "Invalid response from server")
        #expect(!viewModel.isLoading)
    }

    @Test func keepsPostsWhenARefreshFails() async {
        await viewModel.fetchPosts()
        remote.result = .failure(APIError.invalidResponse)

        await viewModel.fetchPosts()

        #expect(viewModel.posts.count == 1)
        #expect(viewModel.errorMessage != nil)
    }

    @Test func ignoresACancelledRequest() async {
        remote.result = .failure(URLError(.cancelled))

        await viewModel.fetchPosts()

        #expect(viewModel.errorMessage == nil)
        #expect(!viewModel.isLoading)
    }
}

struct PostModelTests {
    @Test func decodesThePostsResponse() throws {
        let json = Data(#"[{"userId": 2, "id": 1, "title": "Title", "body": "Body"}]"#.utf8)

        let posts = try JSONDecoder().decode([PostModel].self, from: json)

        #expect(posts.first?.id == 1)
        #expect(posts.first?.title == "Title")
    }
}
