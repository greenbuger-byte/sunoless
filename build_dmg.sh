#!/bin/bash

set -e

APP_NAME="sunoless"
SCHEME="sunoless"
PROJECT="sunoless.xcodeproj"

BUILD_DIR="./build"
DIST_DIR="./dist"

APP_PATH="$BUILD_DIR/Release/$APP_NAME.app"
DMG_PATH="$DIST_DIR/$APP_NAME.dmg"

echo "🚀 Cleaning..."
rm -rf "$BUILD_DIR"
rm -rf "$DIST_DIR"

mkdir -p "$BUILD_DIR"
mkdir -p "$DIST_DIR"

echo "🧱 Building app..."

xcodebuild \
  -scheme "$SCHEME" \
  -project "$PROJECT" \
  -configuration Release \
  -derivedDataPath "$BUILD_DIR" \
  build

echo "📦 Finding .app..."

APP_BUNDLE=$(find "$BUILD_DIR" -name "*.app" | head -n 1)

if [ -z "$APP_BUNDLE" ]; then
  echo "❌ .app not found"
  exit 1
fi

echo "💿 Creating DMG..."

hdiutil create \
  -volname "$APP_NAME" \
  -srcfolder "$APP_BUNDLE" \
  -ov \
  -format UDZO \
  "$DMG_PATH"

echo "✅ DONE!"
echo "📁 $DMG_PATH"
