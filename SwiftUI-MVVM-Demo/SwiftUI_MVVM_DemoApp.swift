//
//  SwiftUI_MVVM_DemoApp.swift
//  SwiftUI-MVVM-Demo
//
//  Created by Thant Zin on 2025/10/27.
//

import SwiftUI

@main
struct SwiftUI_MVVM_DemoApp: App {
    @State private var viewModel = PostViewModel(
        postUseCase: PostUseCase(repository: PostRepositoryImpl())
    )

    var body: some Scene {
        WindowGroup {
            PostListPage(viewModel: viewModel)
        }
    }
}
