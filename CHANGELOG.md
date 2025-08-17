# Changelog for `IrisAPI`

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to the
[Haskell Package Versioning Policy](https://pvp.haskell.org/).

## [Unreleased]

## 0.1.0.0 - 2023-10-27

### Added

- Initial release of IrisAPI-Haskell library.
- Implemented `IrisClient` type for representing API client.
- Implemented `callIrisApi` function for making requests to the API.
- Implemented functions for:
    - Getting balance (`balance`)
    - Getting sweets history (`sweetsHistory`)
    - Getting gold history (`goldHistory`)
    - Giving sweets (`giveSweets`)
    - Giving gold (`giveGold`)
    - Enabling pocket (`pocketEnable`)
    - Disabling pocket (`pocketDisable`)
    - Denying all pocket operations (`pocketDenyAll`)
    - Allowing all pocket operations (`pocketAllowAll`)
    - Denying user pocket operations (`pocketDenyUser`)
    - Allowing user pocket operations (`pocketAllowUser`)

### Changed

- Refactored code for better readability and maintainability.
- Improved error handling.
- Optimized HTTP request creation and JSON parsing.

### Fixed

- Fixed issues with TLS connection and request headers.
- Fixed incorrect import of `encodeUtf8` function.
- Fixed incorrect import of `String` constructor from `Data.Aeson`.
- Fixed type errors in `Client.hs` and `Requests.hs`.
- Fixed JSON parsing errors in `callCommand