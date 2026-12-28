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

/// Answers every request with the status code from its address.
private final class StatusURLProtocol: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { true }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url,
              let statusCode = Int(url.lastPathComponent),
              let response = HTTPURLResponse(
                url: url, statusCode: statusCode, httpVersion: nil, headerFields: nil
              )
        else { return }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data("[1, 2]".utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

@MainActor
struct APIServiceTests {
    private let api: APIService

    init() {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StatusURLProtocol.self]
        api = APIService(session: URLSession(configuration: configuration))
    }

    @Test func decodesASuccessfulResponse() async throws {
        let numbers: [Int] = try await api.get(#require(URL(string: "https://example.com/200")))

        #expect(numbers == [1, 2])
    }

    @Test func rejectsAnErrorStatus() async throws {
        let url = try #require(URL(string: "https://example.com/500"))

        let error = await #expect(throws: APIError.self) {
            let _: [Int] = try await self.api.get(url)
        }
        guard case .invalidResponse = error else {
            Issue.record("Expected invalidResponse, got \(String(describing: error))")
            return
        }
    }

    @Test func reportsAnUnexpectedBody() async throws {
        let url = try #require(URL(string: "https://example.com/200"))

        let error = await #expect(throws: APIError.self) {
            let _: [String] = try await self.api.get(url)
        }
        guard case .decodingError = error else {
            Issue.record("Expected decodingError, got \(String(describing: error))")
            return
        }
    }
}
