#!/bin/sh

set -e

MODULE_NAME="shared-storage"
RN_MODULE_DIR="packages/async-storage"

ANDROID_BUILD_TASK="bundleAndroidMainAar"
ANDROID_OUTPUT_DIR="$MODULE_NAME/build"
ANDROID_RN_OUTPUT_DIR="$RN_MODULE_DIR/android"
ANDROID_PUBLISH_TASK="publishToMavenLocal --no-configuration-cache"

APPLE_BUILD_TASK="assembleSharedAsyncStorageReleaseXCFramework"
APPLE_OUTPUT_NAME="SharedAsyncStorage.xcframework"
APPLE_OUTPUT_DIR="$MODULE_NAME/build/XCFrameworks/release"
APPLE_RN_OUTPUT_DIR="$RN_MODULE_DIR/apple-frameworks"



build_android() {
  log "👷 Assembling android shared-storage"
  ./gradlew :$MODULE_NAME:$ANDROID_BUILD_TASK

  log "Publishing binaries to maven local"
  ./gradlew :$MODULE_NAME:$ANDROID_PUBLISH_TASK


  log "🚀 all done"
}

build_apple() {
  log "👷 Assembling apple shared-storage"
  ./gradlew :$MODULE_NAME:$APPLE_BUILD_TASK

  log "recreate Frameworks dir"
  rm -rf $APPLE_RN_OUTPUT_DIR
  mkdir $APPLE_RN_OUTPUT_DIR

  log "move xcframework to RN module"
  mv $APPLE_OUTPUT_DIR/$APPLE_OUTPUT_NAME $APPLE_RN_OUTPUT_DIR/$APPLE_OUTPUT_NAME


  # because osx is using symlinks for versioning, distributing its framework via
  # npm won't work - compression via tar breaks the link.
  # therefore this script resolves the symlinks into actual folders, to match
  # expected structure by macos.
  MAC_OS_FRAMEWORK="$APPLE_RN_OUTPUT_DIR/SharedAsyncStorage.xcframework/macos-arm64_x86_64/SharedAsyncStorage.framework"

  log "fixing macos symlinks"

  # symlinks
  rm "$MAC_OS_FRAMEWORK/Headers" "$MAC_OS_FRAMEWORK/Modules" "$MAC_OS_FRAMEWORK/Resources" "$MAC_OS_FRAMEWORK/SharedAsyncStorage"

  cp -rL "$MAC_OS_FRAMEWORK/Versions/A/Headers" "$MAC_OS_FRAMEWORK/"
  cp -rL "$MAC_OS_FRAMEWORK/Versions/A/Modules" "$MAC_OS_FRAMEWORK/"
  cp -rL "$MAC_OS_FRAMEWORK/Versions/A/Resources" "$MAC_OS_FRAMEWORK/"
  cp -L "$MAC_OS_FRAMEWORK/Versions/A/SharedAsyncStorage" "$MAC_OS_FRAMEWORK/"

  # clear versions, not needed
  rm -r "$MAC_OS_FRAMEWORK/Versions"

  log "hiding bundled SQLite"
  hide_bundled_sqlite "$APPLE_RN_OUTPUT_DIR/$APPLE_OUTPUT_NAME"

  log "🚀 all done"
}

# The framework is static, so its bundled SQLite is visible to the app that links it. Kotlin needs
# sqlite3_load_extension, which Apple's SQLite doesn't export, so the linker would take the bundled
# copy and use it for every other SQLite user in the app too. Merging each slice into a single object
# makes the bundled copy private to the framework.
hide_bundled_sqlite() {
  for framework in "$1"/*/SharedAsyncStorage.framework; do
    binary="$framework/SharedAsyncStorage"
    work_dir=$(mktemp -d)
    set --

    for arch in $(lipo -archs "$binary"); do
      mkdir "$work_dir/$arch"
      lipo "$binary" -thin "$arch" -output "$work_dir/$arch.a" 2>/dev/null || cp "$binary" "$work_dir/$arch.a"
      (cd "$work_dir/$arch" && ar -x "../$arch.a" && chmod 644 ./*.o)
      xcrun ld -r -arch "$arch" -unexported_symbol '_sqlite3*' -o "$work_dir/$arch.o" "$work_dir/$arch"/*.o
      set -- "$@" "$work_dir/$arch.o"
    done

    xcrun libtool -static -o "$binary" "$@"
    rm -r "$work_dir"
  done
}

log() {
  local message="$1"
  echo "[AsyncStorage] $message"
}

TARGET=$1

case "$TARGET" in
  android)
    build_android
    ;;
  apple)
    build_apple
    ;;
  all)
    build_android
    build_apple
    ;;
  *)
    echo "Usage: $0 {android|apple|all}"
    exit 1
    ;;
esac
