# Change Log

## 3.2.1

### Patch Changes

- 5d3365d: add support for kotlin 2.2+ with new ksp versioning

## 3.2.0

### Minor Changes

- b598573: Update minimum iOS deployment target
- e64cd5b: Add Swift Package Manager support for React Native 0.88+ on iOS, and fix the SharedAsyncStorage framework bundle identifier, which app validation rejected when the framework was embedded.

### Patch Changes

- 3e391b0: Support Android Gradle Plugin 9 built-in Kotlin
- 39bc198: iOS legacy storage failures now reject with `userInfo.type` "LegacyStorageException" (as on Android) and a message that carries the underlying cause, such as an out-of-space write, instead of only the operation name.
- 6254bca: Android: checkpoint the old `RKStorage` database before migrating it, so data that is still in the WAL file is not lost.
- eaa7b60: Return existing AsyncStorageError instances, handle null rejection values safely, and classify LegacyStorageException as OtherStorageError.
- ce0bf26: Clear existing mock stores before resetting the registry and preserve the default legacy instance's registry identity.

## 3.1.1

### Patch Changes

- b751ff4: bump native dependencies for sqlite and room

## 3.1.0

### Minor Changes

- fa6d5bc: Shared Storage artifact published to maven central

  This eliminates the extra step in installation for android.

## 3.0.3

### Patch Changes

- 350e149: - Correctly handle "other" error for Apple platforms
  - Android to use limited parallelism from DispatcherIO, instead of using dedicated thread pools per database
  - When providing null for a key, for some reason, throw an error instead of crashing the app
  - Make example RN example work again
  - Use concurrent hashmap instead of hashmap + synchronization combo for Storage initialization on Android
  - Double check lock for legacy storage initialization on android

## 3.0.2

### Patch Changes

- 1d1867f: include jest mock

## 3.0.1

### Patch Changes

- 7b64ea4: missing build step from CI added

## 3.0.0

### Major Changes

- f100276: Initial release of upcoming version v3.
  Please visit [Async Storage docs to learn more](https://react-native-async-storage.github.io/)

  ## Breaking changes:
  - Async Storage uses "scoped storages", where you need to create a storage instance before using it
  - Default export is a singleton storage that uses v2/v1 storage, for easier transition
  - An extra installation step is required for android
  - `callback` based API is dropped
  - Methods for batch operations (formerly `multi*` methods) have been renamed and their API updated
  - `useAsyncStorage` hook has been removed (will be introduced later)
  - Updated Native side (Brownfield) access to storage - dropped apple's delegate
  - Dropped a flag to opt out from iCloud backup - disabled by default now

### Patch Changes

- e9061f9: fix: re-deploy android
- 6ffa4d9: Fixes crashes on ios 16 and below due to unescaped urls
- 300cba3: update ios setup for cocoapods

## 3.0.0-next.3

### Patch Changes

- 6ffa4d9: Fixes crashes on ios 16 and below due to unescaped urls

## 3.0.0-next.2

### Patch Changes

- e9061f9: fix: re-deploy android

## 3.0.0-next.1

### Patch Changes

- 300cba3: update ios setup for cocoapods

## 3.0.0-next.0

### Major Changes

- f100276: Initial release of upcoming version v3.
  Please visit [Async Storage docs to learn more](https://react-native-async-storage.github.io/)

## Breaking changes:

- Async Storage uses "scoped storages", where you need to create a storage instance before using it
- Default export is a singleton storage that uses v2/v1 storage, for easier transition
- An extra installation step is required for android
- `callback` based API is dropped
- Methods for batch operations (formerly `multi*` methods) have been renamed and their API updated
- `useAsyncStorage` hook has been removed (will be introduced later)
- Updated Native side (Brownfield) access to storage - dropped apple's delegate
- Dropped a flag to opt out from iCloud backup - disabled by default now

## 2.2.0

### Minor Changes

- 8b2f32b: Fix support for React Native 0.80

## 2.1.2

### Patch Changes

- 21d0c22: Remove unnecessary `getViewManagers` overrides

## 2.1.1

### Patch Changes

- 5042047: Mark some methods as nonnull

## 2.1.0

### Minor Changes

- b7c842c: Windows: Add New Architecture support

## 2.0.0

### Major Changes

- c319205: Support 0.74 (by migrating off deprecated `onCatalystInstanceDestroy`) — unfortunately, this also means that we must bump the minimum supported version to 0.65

## 1.24.0

### Minor Changes

- 8bf1526: dependencies bump and multiset type fix

## 1.23.2

> [!WARNING]  
> This version has not been released to npm

### Bug Fixes

- `multiSet` should expect read-only input ([#1103](https://github.com/react-native-async-storage/async-storage/issues/1103)) ([9993f6e](https://github.com/react-native-async-storage/async-storage/commit/9993f6ec14353f1f41f361003b564e8f5461e72e))

## [1.23.1](https://github.com/react-native-async-storage/async-storage/compare/v1.23.0...v1.23.1) (2024-03-20)

### Bug Fixes

- **default-storage:** Privacy manifest missing key ([#1076](https://github.com/react-native-async-storage/async-storage/issues/1076)) ([c4ed1fa](https://github.com/react-native-async-storage/async-storage/commit/c4ed1fa2fd1541ad26a06f937af4438158aa15df))

# [1.23.0](https://github.com/react-native-async-storage/async-storage/compare/v1.22.3...v1.23.0) (2024-03-19)

### Features

- **default-storage:** Add Privacy Manifest for iOS ([#1075](https://github.com/react-native-async-storage/async-storage/issues/1075)) ([864626d](https://github.com/react-native-async-storage/async-storage/commit/864626d6d8a2c85a7ddf38c0a9c512db64fcdf06))

## [1.22.3](https://github.com/react-native-async-storage/async-storage/compare/v1.22.2...v1.22.3) (2024-02-28)

### Bug Fixes

- **android:** bridgeless mode broken on react-native 0.74 ([#1068](https://github.com/react-native-async-storage/async-storage/issues/1068)) ([253126d](https://github.com/react-native-async-storage/async-storage/commit/253126d08c9d26e407782995134231639b71bce5))

## [1.22.2](https://github.com/react-native-async-storage/async-storage/compare/v1.22.1...v1.22.2) (2024-02-23)

### Bug Fixes

- **ios:** check directory before call delete ([#1066](https://github.com/react-native-async-storage/async-storage/issues/1066)) ([9db07c8](https://github.com/react-native-async-storage/async-storage/commit/9db07c8d10d9cee1c0ef8038d2374d2c231a41dc))

## [1.22.1](https://github.com/react-native-async-storage/async-storage/compare/v1.22.0...v1.22.1) (2024-02-20)

### Bug Fixes

- **ios:** Merging empty object should not override current value ([#1064](https://github.com/react-native-async-storage/async-storage/issues/1064)) ([ea9fc7a](https://github.com/react-native-async-storage/async-storage/commit/ea9fc7a38bf19c2aa8746a20bc9992f06943a753))

# [1.22.0](https://github.com/react-native-async-storage/async-storage/compare/v1.21.0...v1.22.0) (2024-02-15)

### Features

- add visionOS support ([#1063](https://github.com/react-native-async-storage/async-storage/issues/1063)) ([a170bac](https://github.com/react-native-async-storage/async-storage/commit/a170baced0265e197dc7c6659ee963efbc0418a6))

# [1.21.0](https://github.com/react-native-async-storage/async-storage/compare/v1.20.0...v1.21.0) (2023-11-29)

### Bug Fixes

- missing `kotlinVersion` property ([#1042](https://github.com/react-native-async-storage/async-storage/issues/1042)) ([cff03e8](https://github.com/react-native-async-storage/async-storage/commit/cff03e8fa76e268002017e18349a0b462547df87))

### Features

- **windows:** bump minimum target platform version to 10.0.17763.0 ([#1031](https://github.com/react-native-async-storage/async-storage/issues/1031)) ([5682e8c](https://github.com/react-native-async-storage/async-storage/commit/5682e8ce2548ff423d978b0317e1b70de7a8a76f))

# [1.20.0](https://github.com/react-native-async-storage/async-storage/compare/v1.19.8...v1.20.0) (2023-11-28)

### Features

- **android:** Bump versions for Next storage ([#1028](https://github.com/react-native-async-storage/async-storage/issues/1028)) ([14489a7](https://github.com/react-native-async-storage/async-storage/commit/14489a79fbb3d6fc31171e82a826cb4df6317cb8))

## [1.19.8](https://github.com/react-native-async-storage/async-storage/compare/v1.19.7...v1.19.8) (2023-11-22)

### Bug Fixes

- add missing `README.md` (merge) ([#1032](https://github.com/react-native-async-storage/async-storage/issues/1032)) ([f974728](https://github.com/react-native-async-storage/async-storage/commit/f974728b7bee9911a32eaa0b8215c7c894436ea5))

## [1.19.7](https://github.com/react-native-async-storage/async-storage/compare/v1.19.6...v1.19.7) (2023-11-22)

### Bug Fixes

- add missing `README.md` ([#1030](https://github.com/react-native-async-storage/async-storage/issues/1030)) ([821eb01](https://github.com/react-native-async-storage/async-storage/commit/821eb01b1a7326db592e80018246cdc662c6dc5d))

## [1.19.6](https://github.com/react-native-async-storage/async-storage/compare/v1.19.5...v1.19.6) (2023-11-21)

### Bug Fixes

- widen supported version range ([#1029](https://github.com/react-native-async-storage/async-storage/issues/1029)) ([921f24a](https://github.com/react-native-async-storage/async-storage/commit/921f24a82597af6e88d5be7ccf2cceccc70da554))

## [1.19.5](https://github.com/react-native-async-storage/async-storage/compare/v1.19.4...v1.19.5) (2023-11-10)

### Bug Fixes

- **android:** add buildFeaturesbuildConfig for android gradle plugin 8 ([#1026](https://github.com/react-native-async-storage/async-storage/issues/1026)) ([f54a93b](https://github.com/react-native-async-storage/async-storage/commit/f54a93b55a6fdafdf3a820e7d625469ba7a1bec3))

## [1.19.4](https://github.com/react-native-async-storage/async-storage/compare/v1.19.3...v1.19.4) (2023-11-01)

### Bug Fixes

- **tvos:** Apple TV warning should only happen once ([#1021](https://github.com/react-native-async-storage/async-storage/issues/1021)) ([c770d4d](https://github.com/react-native-async-storage/async-storage/commit/c770d4d9e15cf56f653bf85c2c8916df272b90e5))

## [1.19.3](https://github.com/react-native-async-storage/async-storage/compare/v1.19.2...v1.19.3) (2023-08-24)

### Bug Fixes

- **ios:** fix `pod install` on RN 0.70.x + New Arch ([#1004](https://github.com/react-native-async-storage/async-storage/issues/1004)) ([e15432c](https://github.com/react-native-async-storage/async-storage/commit/e15432cea0b8691890a4cf08d69639ad31f09421)), closes [#997](https://github.com/react-native-async-storage/async-storage/issues/997)

## [1.19.2](https://github.com/react-native-async-storage/async-storage/compare/v1.19.1...v1.19.2) (2023-08-13)

### Bug Fixes

- tell users about how autolinking works ([#1000](https://github.com/react-native-async-storage/async-storage/issues/1000)) ([dc2155a](https://github.com/react-native-async-storage/async-storage/commit/dc2155a01088959bd52711a2a41e2296f5f58ebc))

## [1.19.1](https://github.com/react-native-async-storage/async-storage/compare/v1.19.0...v1.19.1) (2023-07-19)

### Bug Fixes

- **android:** add required namespace in `build.gradle` ([#991](https://github.com/react-native-async-storage/async-storage/issues/991)) ([ce19249](https://github.com/react-native-async-storage/async-storage/commit/ce19249ca5c2a9ea41464bb430f476b78d3223b4))

# [1.19.0](https://github.com/react-native-async-storage/async-storage/compare/v1.18.2...v1.19.0) (2023-07-03)

### Features

- add TurboModule support ([#910](https://github.com/react-native-async-storage/async-storage/issues/910)) ([86a7e90](https://github.com/react-native-async-storage/async-storage/commit/86a7e9021c99d5f96c5a67ae7b4692f48874c240))

## [1.18.2](https://github.com/react-native-async-storage/async-storage/compare/v1.18.1...v1.18.2) (2023-06-06)

### Bug Fixes

- allow consumption of `RCTAsyncStorage` as TurboModule ([#965](https://github.com/react-native-async-storage/async-storage/issues/965)) ([62732d9](https://github.com/react-native-async-storage/async-storage/commit/62732d900f6dd2cc5b4c14230f33ed32114d6a09))

## [1.18.1](https://github.com/react-native-async-storage/async-storage/compare/v1.18.0...v1.18.1) (2023-03-29)

### Bug Fixes

- declare support for react-native 0.72 ([#950](https://github.com/react-native-async-storage/async-storage/issues/950)) ([f15c419](https://github.com/react-native-async-storage/async-storage/commit/f15c419c7082ac191a1c7fedb79261c03a1c0584))

# [1.18.0](https://github.com/react-native-async-storage/async-storage/compare/v1.17.12...v1.18.0) (2023-03-27)

### Features

- **android:** Bump Next version dependencies, min and target SDK ([#949](https://github.com/react-native-async-storage/async-storage/issues/949)) ([271a040](https://github.com/react-native-async-storage/async-storage/commit/271a0400db12b50945882e062260826a393f1a3d))

## [1.17.12](https://github.com/react-native-async-storage/async-storage/compare/v1.17.11...v1.17.12) (2023-03-15)

### Bug Fixes

- **deploy:** auth bot as git user ([#938](https://github.com/react-native-async-storage/async-storage/issues/938)) ([4de4baa](https://github.com/react-native-async-storage/async-storage/commit/4de4baa858ca707ff9d7584a1c1c0d45396a60ec))
- **deploy:** GH token naming ([#939](https://github.com/react-native-async-storage/async-storage/issues/939)) ([06ef84c](https://github.com/react-native-async-storage/async-storage/commit/06ef84c3d03560af9654527c11dbc28392ca7562))

## [1.17.11](https://github.com/react-native-async-storage/async-storage/compare/v1.17.10...v1.17.11) (2022-11-11)

### Bug Fixes

- declare support for react-native 0.71 ([#870](https://github.com/react-native-async-storage/async-storage/issues/870)) ([1bf1a98](https://github.com/react-native-async-storage/async-storage/commit/1bf1a98ce7085787e8a7106fafa5a2b35f408561))

## [1.17.10](https://github.com/react-native-async-storage/async-storage/compare/v1.17.9...v1.17.10) (2022-08-24)

### Bug Fixes

- declare support for react-native 0.70 ([#836](https://github.com/react-native-async-storage/async-storage/issues/836)) ([7c2eb06](https://github.com/react-native-async-storage/async-storage/commit/7c2eb060388b31a210f6b148e71cee9825715f1e))

## [1.17.9](https://github.com/react-native-async-storage/async-storage/compare/v1.17.8...v1.17.9) (2022-08-12)

### Bug Fixes

- re-export AsyncStorageStatic type ([#829](https://github.com/react-native-async-storage/async-storage/issues/829)) ([a29e4f3](https://github.com/react-native-async-storage/async-storage/commit/a29e4f368212e464fb11e9fa84fa47a183ef6b07))

## [1.17.8](https://github.com/react-native-async-storage/async-storage/compare/v1.17.7...v1.17.8) (2022-08-08)

### Bug Fixes

- remove warning about `multiMerge` not being implemented ([#827](https://github.com/react-native-async-storage/async-storage/issues/827)) ([cc69173](https://github.com/react-native-async-storage/async-storage/commit/cc69173824be66d9c1251bdad2d9b48f33aa5594))

## [1.17.7](https://github.com/react-native-async-storage/async-storage/compare/v1.17.6...v1.17.7) (2022-06-23)

### Bug Fixes

- declare support for react-native 0.69 ([#817](https://github.com/react-native-async-storage/async-storage/issues/817)) ([802ad19](https://github.com/react-native-async-storage/async-storage/commit/802ad1986125fdbd079acbf6cf5347b82142da36))

## [1.17.6](https://github.com/react-native-async-storage/async-storage/compare/v1.17.5...v1.17.6) (2022-06-01)

### Bug Fixes

- **windows:** change `WindowsTargetPlatformVersion` to 10.0 ([#810](https://github.com/react-native-async-storage/async-storage/issues/810)) ([668f384](https://github.com/react-native-async-storage/async-storage/commit/668f384963a7c1ea0be9df693af5806b552d998b))

## [1.17.5](https://github.com/react-native-async-storage/async-storage/compare/v1.17.4...v1.17.5) (2022-05-18)

### Bug Fixes

- invalid module name in augmentation ([#805](https://github.com/react-native-async-storage/async-storage/issues/805)) ([db28513](https://github.com/react-native-async-storage/async-storage/commit/db285138137b7d213598961b672be6ed8fade754))

## [1.17.4](https://github.com/react-native-async-storage/async-storage/compare/v1.17.3...v1.17.4) (2022-05-09)

### Bug Fixes

- `multiGet` accepts read-only array ([#803](https://github.com/react-native-async-storage/async-storage/issues/803)) ([b044512](https://github.com/react-native-async-storage/async-storage/commit/b0445123bb8b315375ed4af3e97435cf8f870b39))

## [1.17.3](https://github.com/react-native-async-storage/async-storage/compare/v1.17.2...v1.17.3) (2022-03-31)

### Bug Fixes

- declare support for react-native 0.68 ([#789](https://github.com/react-native-async-storage/async-storage/issues/789)) ([6e2c941](https://github.com/react-native-async-storage/async-storage/commit/6e2c941d51edb1c8d4d15b22787646b8b45e94ae))

## [1.17.2](https://github.com/react-native-async-storage/async-storage/compare/v1.17.1...v1.17.2) (2022-03-30)

### Bug Fixes

- cannot find `react-native-test-app` when Metro starts ([#788](https://github.com/react-native-async-storage/async-storage/issues/788)) ([e222452](https://github.com/react-native-async-storage/async-storage/commit/e2224526c6a934c13ba5d04b7a5779ad0e083d37))

## [1.17.1](https://github.com/react-native-async-storage/async-storage/compare/v1.17.0...v1.17.1) (2022-03-29)

### Bug Fixes

- `multiRemove` should accept `readonly string[]` ([#787](https://github.com/react-native-async-storage/async-storage/issues/787)) ([298bbb0](https://github.com/react-native-async-storage/async-storage/commit/298bbb00420bf789b69fa574a2884463ec950f5c))

# [1.17.0](https://github.com/react-native-async-storage/async-storage/compare/v1.16.3...v1.17.0) (2022-03-18)

### Features

- **android:** bump room to 2.4.2, allowing arm64 jdk compile ([#773](https://github.com/react-native-async-storage/async-storage/issues/773)) ([774fb78](https://github.com/react-native-async-storage/async-storage/commit/774fb7828219823195ee704099bbbd902ffc5d07))

## [1.16.3](https://github.com/react-native-async-storage/async-storage/compare/v1.16.2...v1.16.3) (2022-03-16)

### Bug Fixes

- **types:** wrong void return type of multiGet ([#767](https://github.com/react-native-async-storage/async-storage/issues/767)) ([6ba9d69](https://github.com/react-native-async-storage/async-storage/commit/6ba9d690560fa33d21a75358f7dae379a7f705f8))

## [1.16.2](https://github.com/react-native-async-storage/async-storage/compare/v1.16.1...v1.16.2) (2022-03-15)

### Bug Fixes

- **windows:** fix MultiRemove by using CHECK_SQL_OK macro ([#772](https://github.com/react-native-async-storage/async-storage/issues/772)) ([6f3f3ba](https://github.com/react-native-async-storage/async-storage/commit/6f3f3ba2d3192c8809d7a1f4c0e629f46818c63b))

## [1.16.1](https://github.com/react-native-async-storage/async-storage/compare/v1.16.0...v1.16.1) (2022-02-10)

### Bug Fixes

- also publish source map files ([#748](https://github.com/react-native-async-storage/async-storage/issues/748)) ([199a2c2](https://github.com/react-native-async-storage/async-storage/commit/199a2c2e6607b2b9af571aa2f3f9cc3057cf2af4))

# [1.16.0](https://github.com/react-native-async-storage/async-storage/compare/v1.15.17...v1.16.0) (2022-02-09)

### Features

- migrate from Flow to TypeScript ([#727](https://github.com/react-native-async-storage/async-storage/issues/727)) ([e3d36f3](https://github.com/react-native-async-storage/async-storage/commit/e3d36f313852c50884fefb12fcd341d37a16973f))

## [1.15.17](https://github.com/react-native-async-storage/async-storage/compare/v1.15.16...v1.15.17) (2022-01-24)

### Bug Fixes

- **types:** remove 'this' binding expectations on hook fn types ([#736](https://github.com/react-native-async-storage/async-storage/issues/736)) ([cf76a4e](https://github.com/react-native-async-storage/async-storage/commit/cf76a4e820d5123a947face49a2c6757a6b2f681))

## [1.15.16](https://github.com/react-native-async-storage/async-storage/compare/v1.15.15...v1.15.16) (2022-01-21)

### Bug Fixes

- declare support for RN 0.67 ([#741](https://github.com/react-native-async-storage/async-storage/issues/741)) ([c14ea98](https://github.com/react-native-async-storage/async-storage/commit/c14ea987fd8b264ca4b09adc2f6fd765dd198eb3))

## [1.15.15](https://github.com/react-native-async-storage/async-storage/compare/v1.15.14...v1.15.15) (2022-01-11)

### Bug Fixes

- align mock of multiMerge with actual behavior ([#733](https://github.com/react-native-async-storage/async-storage/issues/733)) ([2dee293](https://github.com/react-native-async-storage/async-storage/commit/2dee2935ede75d01f632e0f9b56a7105b7fd492f))

## [1.15.14](https://github.com/react-native-async-storage/async-storage/compare/v1.15.13...v1.15.14) (2021-11-30)

### Bug Fixes

- **windows:** fix crash when running windows module ([#719](https://github.com/react-native-async-storage/async-storage/issues/719)) ([309e252](https://github.com/react-native-async-storage/async-storage/commit/309e2529556a30b2eed992b4970863219a539d50))

## [1.15.13](https://github.com/react-native-async-storage/async-storage/compare/v1.15.12...v1.15.13) (2021-11-24)

### Bug Fixes

- wrong method referenced in validated input warning ([#715](https://github.com/react-native-async-storage/async-storage/issues/715)) ([a3e9537](https://github.com/react-native-async-storage/async-storage/commit/a3e9537e775147420bc3fcdc26b21efcfb6fada1))

## [1.15.12](https://github.com/react-native-async-storage/async-storage/compare/v1.15.11...v1.15.12) (2021-11-24)

### Bug Fixes

- add type definition for jest mock ([#708](https://github.com/react-native-async-storage/async-storage/issues/708)) ([5f6d6a0](https://github.com/react-native-async-storage/async-storage/commit/5f6d6a045fcaa1a5b56a34ebad6d948e5530f965))
