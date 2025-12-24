# Posts MobX

A Flutter demo app showcasing clean architecture with MobX state management.

This project is a MobX-based version of the posts_cubit app, demonstrating how to implement the same features using MobX instead of Cubit/Bloc.

## Features

- **Authentication**: Login and registration with secure token storage
- **Posts**: Browse, search, and paginate through posts
- **State Management**: MobX stores for reactive state management
- **Clean Architecture**: Separation of concerns with models, services, stores, and UI

## Project Structure

```
lib/
├── core/
│   ├── config/          # App configuration
│   ├── network/          # HTTP client and API exceptions
│   ├── storage/          # Token storage service
│   └── utils/            # Utility classes (debouncer, etc.)
├── features/
│   ├── auth/
│   │   ├── models/       # User and AuthResponse models
│   │   ├── services/     # AuthApiService
│   │   ├── stores/       # AuthStore (MobX)
│   │   └── ui/           # Login and Register pages
│   └── posts/
│       ├── models/       # Post and PostsResponse models
│       ├── services/     # PostsApiService
│       ├── stores/       # PostsStore (MobX)
│       └── ui/           # Posts page and widgets
└── main.dart             # App entry point
```

## Setup

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```

2. **Generate MobX code:**
   ```bash
   flutter pub run build_runner build
   ```
   
   Or for continuous generation during development:
   ```bash
   flutter pub run build_runner watch
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

## Key Differences from Cubit Version

### State Management
- **Cubit**: Uses `Cubit` and `State` classes with `BlocBuilder`/`BlocListener`
- **MobX**: Uses `Store` classes with `@observable`, `@action`, `@computed` and `Observer` widgets

### Code Generation
- MobX requires code generation using `build_runner` to create `.g.dart` files
- The generated files handle the reactive observables and actions

### UI Updates
- **Cubit**: `BlocBuilder<Cubit, State>` and `BlocListener<Cubit, State>`
- **MobX**: `Observer` widget and `context.watch<Store>()` with Provider

## Dependencies

- `mobx`: Core MobX library
- `flutter_mobx`: Flutter bindings for MobX
- `provider`: Dependency injection
- `build_runner` & `mobx_codegen`: Code generation
- `dio`: HTTP client
- `flutter_secure_storage`: Secure token storage
- `cached_network_image`: Image caching

## API Configuration

The app connects to: `https://flutter.adamsabbah.com`

Endpoints:
- `/api/register` - User registration
- `/api/login` - User login
- `/api/logout` - User logout
- `/api/posts` - Get posts (with pagination and search)

## Notes

- Make sure to run `build_runner` after any changes to MobX stores
- The `.g.dart` files are generated and should not be edited manually
- Store files use the `part` directive to include generated code

