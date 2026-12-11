# Flutter auth demo

A two-screen Flutter app on the [DummyJSON](https://dummyjson.com/docs/auth) auth API: a login form, then a profile screen behind a protected endpoint. I built it to work through the part of an app I had only read about, keeping a session alive after the access token expires instead of sending the user back to the login form.

The access token is requested with a one-minute lifetime (`expiresInMins: 1`), so a 401 arrives quickly and the refresh path actually runs. Otherwise the code would be written and never exercised.

A learning project, not production auth: one login flow, DummyJSON as the backend, and the UI strings are Arabic.

## Features

- Login form with field validation, a password visibility toggle, and a spinner on the button while the request is in flight.
- `POST /auth/login` returns an access token and a refresh token, and both are written to `flutter_secure_storage`.
- An interceptor adds `Authorization: Bearer <accessToken>` to every outgoing request, except the login call, which is marked `requiresToken: false` in `RequestOptions.extra`.
- On a 401 the interceptor fetches a new token pair, saves it, and replays the original request with the new header, so the caller gets one normal response.
- The refresh runs on a separate plain `Dio` with the same base URL and no interceptors, so a failing refresh cannot start another refresh.
- `AuthInterceptor` extends Dio's `QueuedInterceptor`, so its callbacks run one at a time: a burst of 401s queues behind the refresh instead of firing several at once.
- If there is no refresh token, or the refresh throws, secure storage is cleared and the original 401 is passed on.
- Profile screen calls `GET /auth/me` and shows the avatar, name, username, email, phone and role.
- An unauthorized profile result puts the Cubit in `unauthenticated` and the screen sends the user back to login with the back stack cleared. Other errors show a snackbar with the server message.
- A "re-request the profile" button on the profile screen, so the token path can be triggered on demand.
- Failures arrive as an `ApiErrorModel` with a message and a type (no internet, timeout, unauthorized, not found, server error and so on), mapped from `DioException` in one file.

## Tech stack

| Package | Version | Used for |
| --- | --- | --- |
| `dio` | ^5.11.1 | HTTP client, base options, timeouts, interceptor |
| `flutter_bloc` / `bloc` | ^9.1.1 / ^9.2.1 | Cubit state management |
| `equatable` | ^3.0.0 | Value equality for state |
| `flutter_secure_storage` | ^11.2.0 | Keychain / Keystore storage for the two tokens |
| `flutter_lints` | ^6.0.0 | Lint rules |

Dart SDK: `^3.13.5`.

## Architecture

One Dio client, then a service, then a repository, then a Cubit. The screens never touch Dio.

```text
MyApp.initState
  AuthCubit(
    authRepo: AuthRepo(
      authService: AuthService(dioClient: DioClient()),
    ),
  )

DioClient (one Dio + AuthInterceptor)
  -> AuthService   raw HTTP calls
    -> AuthRepo    try/catch, ApiResult, token storage
      -> AuthCubit state for the screens
        -> Login, ProfileScreen
```

- `auth/data/service/dio_client.dart`: a singleton `DioClient` that holds the one `Dio` (base URL `https://dummyjson.com/auth`, 30 s connect and receive timeouts, JSON headers) and adds `AuthInterceptor` to it.
- `auth/data/service/auth_service.dart`: the HTTP calls themselves. `logIn` returns the two tokens as a Dart record, `getProfile` returns a `ProfileModel`.
- `auth/data/service/auth_repo.dart`: wraps the service in `try/catch`, writes both tokens to secure storage after a successful login, and returns `ApiResult<T>`.
- `auth/data/service/auth_interceptor.dart`: the token work, described below.
- `auth/data/error/`: `ApiResult` (sealed success and error with `when`), `ApiErrorModel` and `ApiErrorType`, and `ApiErrorHandler`, which maps a `DioException` to a message and a type.
- `auth/data/storage/secure_storage_helper.dart`: a thin static wrapper over `FlutterSecureStorage` for read, write, delete and delete all.
- `auth/cubit/`: `AuthCubit` and `AuthState`. The state is immutable with `copyWith` and `Equatable`, and holds a status, the profile and the last error.

## How the refresh works

1. `Login._submit` validates the form and calls `AuthCubit.logIn`.
2. The Cubit emits `loading`, awaits `AuthRepo`, and emits `success` or `failure` from the returned `ApiResult`.
3. On success `Login` replaces itself with `ProfileScreen`, which asks for the profile in `initState`.
4. `AuthService.getProfile` calls `/me`. `AuthInterceptor.onRequest` reads the access token from secure storage and adds the header.
5. If the server answers 401, `onError` reads the refresh token, posts it to `/auth/refresh` on the separate Dio, saves both new tokens, sets the new header on the failed request and replays it with `dio.fetch`. The replay's response goes back to the caller through `handler.resolve`.
6. If the refresh cannot happen, storage is cleared and the original error continues down the chain. `ApiErrorHandler` turns it into an unauthorized `ApiErrorModel`, and the Cubit emits `unauthenticated`.

## Notes on the implementation

**The interceptor is the only place that knows about tokens.** It returns early for anything that is not a 401, and for paths containing `/login` or `/refresh`, so a wrong password shows its own message instead of starting a refresh.

**Retry inside the interceptor.** After the new tokens are saved, the original `RequestOptions` gets the new `Authorization` header and is replayed. The repository and the Cubit never learn that a refresh happened.

**Error types drive the UI decision.** `ApiErrorHandler` switches on the `DioExceptionType` first (connection, timeouts, cancel, bad certificate), then on the status code for bad responses (400, 401, 403, 404, 500, 502, 503). The screen shows the message, and the Cubit uses the type to choose between `failure` and `unauthenticated`.

**One result type.** `ApiResult<T>` is sealed with `success` and `error` factories and a `when` method, so both branches are handled at the call site.

## Getting started

Requirements: Flutter stable with Dart `>= 3.13.5`. The API is public, so there is no key and no `.env`.

```bash
git clone https://github.com/zeyadsamy-flutter/flutter_auth_refresh_token_demo.git
cd flutter_auth_refresh_token_demo
flutter pub get
flutter run
```

Log in with the demo account DummyJSON documents: `emilys` / `emilyspass`. Wait a minute on the profile screen, then press the refresh button on the app bar or the "re-request the profile" button to watch the expired token get replaced without a second login.

## Project structure

```text
lib/
  main.dart                        app entry, builds AuthCubit, routes
  login.dart                       Login screen and PasswordVisibilityCubit
  profile_screen.dart              ProfileScreen, requests the profile
  auth/cubit/                      AuthCubit, AuthState
  auth/data/service/               DioClient, AuthService, AuthRepo, AuthInterceptor
  auth/data/error/                 ApiResult, ApiErrorModel, ApiErrorHandler
  auth/data/storage/               SecureStorageHelper
  auth/data/profile_model.dart     ProfileModel
```

## What this doesn't cover

- No session restore. Tokens are stored, but the app always starts on the login screen, so relaunching asks for the password again. `SecureStorageHelper.checkContainKey` is written for that and unused.
- No logout button, so nothing clears the tokens from the UI.
- No tests. `test/widget_test.dart` is still the template counter test and does not match this app.
- The Dart package is still called `flutter_application_1` and the app title is still `Flutter Demo`, both left over from the template.
- `google_fonts` and `meta` are in `pubspec.yaml` and nothing in `lib/` imports them.
- Arabic only, with hardcoded strings and no localization setup.
- One backend and one flow: no registration, no password reset, no expiry timer in the UI.