# SwiftUI MVVM

A small SwiftUI app that shows how to use MVVM with separate data, domain and presentation layers. It loads posts from [JSONPlaceholder](https://jsonplaceholder.typicode.com) with `async`/`await` and shows them in a list with a detail screen.

It has no third-party dependencies.

## Features

- List and detail screens
- Pull to refresh, which keeps the loaded posts when it fails
- Loading and error states with a retry button
- Tests for the view model and the API requests without network access

## Getting started

You need Xcode 26 or later. The app runs on iOS 17 or later.

```bash
git clone https://github.com/tz-thantzin/SwiftUI_MVVM.git
cd SwiftUI_MVVM
open SwiftUI-MVVM-Demo.xcodeproj
```

Choose a simulator and press **Run**.

## Project structure

```text
SwiftUI-MVVM-Demo
├── Core               API address and network requests
├── Data               Response models, data source and repository
├── Domain             Post entity, use case and repository protocol
└── Presentation       Pages, views and view model
```

A request goes through these steps:

1. `PostListPage` asks `PostViewModel` for the posts.
2. `PostViewModel` calls `PostUseCase`, which asks the repository.
3. `PostRepositoryImpl` loads `PostModel` values and turns them into `Post` entities.
4. `PostViewModel` publishes the posts or an error, and the page updates.

`SwiftUI_MVVM_DemoApp` creates the objects and connects the layers. Each layer receives the one below it in its initializer, so the tests can replace the network.

## Tests

Press **Command-U** in Xcode to run the tests.

## Related

- [Weather-iOS](https://github.com/tz-thantzin/Weather-iOS): a weather app built with SwiftUI

## Support

If this project helps you, you can [buy me a coffee](https://buymeacoffee.com/devthantziq) to support my work.
