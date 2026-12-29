#!/usr/bin/env bash
#
# Renames the Syzygy Base Flutter template to your app.
#
#   ./setup.sh --name "My App" --id com.example.myapp
#   ./setup.sh --self-test    # runs a rename on a temporary copy and checks it
#
# Works with BSD (macOS) and GNU (Linux) tools.
set -euo pipefail

OLD_PACKAGE="syzygy_base"
OLD_NAME="SyzygyBase"
OLD_ID="com.syzygyhub.base"
OLD_ID_PATH="com/syzygyhub/base"
KOTLIN_ROOT="android/app/src/main/kotlin"

cd "$(dirname "${BASH_SOURCE[0]}")"

fail() {
  echo "Error: $*" >&2
  exit 1
}

usage() {
  fail 'usage: ./setup.sh --name "My App" --id com.example.myapp'
}

already_set_up() {
  ! grep -q "^name: ${OLD_PACKAGE}\$" pubspec.yaml
}

# Copies the sources without build output or machine-specific generated files.
copy_project() {
  COPYFILE_DISABLE=1 tar --exclude=./.git --exclude=./build \
    --exclude=./.dart_tool --exclude=./.idea --exclude=./android/.gradle \
    --exclude=./android/.kotlin --exclude=./android/local.properties \
    --exclude=./android/key.properties --exclude=./ios/Pods \
    --exclude=./ios/.symlinks --exclude=./ios/Flutter/ephemeral \
    --exclude=./ios/Flutter/Generated.xcconfig \
    --exclude=./ios/Flutter/flutter_export_environment.sh \
    --exclude=.flutter-plugins-dependencies \
    -cf - . | tar -xf - -C "$1"
}

# check_name <name> <id> accepted|refused
check_name() {
  local copy result=refused
  copy="$(mktemp -d "${TMPDIR:-/tmp}/setup-test.XXXXXX")"
  copy_project "$copy"
  if bash "$copy/setup.sh" --name "$1" --id "$2" >/dev/null 2>&1; then
    result=accepted
  fi
  rm -rf "$copy"
  [ "$result" = "$3" ] || fail "--name '$1' --id $2 was $result"
}

# check_message <name> <expected error>
check_message() {
  local copy message
  copy="$(mktemp -d "${TMPDIR:-/tmp}/setup-test.XXXXXX")"
  copy_project "$copy"
  message="$(bash "$copy/setup.sh" --name "$1" --id com.example.mine 2>&1 || true)"
  rm -rf "$copy"
  [ "$message" = "$2" ] || fail "--name '$1' said: $message"
}

self_test() {
  if already_set_up; then
    echo "Project is already set up; nothing to test."
    exit 0
  fi
  # Left in the temporary folder for inspection.
  scratch="$(mktemp -d "${TMPDIR:-/tmp}/setup-test.XXXXXX")"
  copy_project "$scratch"

  bash "$scratch/setup.sh" --name "Acme Notes" --id com.example.acmenotes

  leftovers="$(grep -rnIiE \
    'syzygy_base|syzygybase|syzygy[ -]base|com[./]syzygyhub|com[./]aks([^a-z0-9]|$)' \
    "$scratch" --exclude=setup.sh --exclude=README.md --exclude=CHANGELOG.md \
    || true)"
  [ -z "$leftovers" ] || fail "old names remain:
$leftovers"
  [ -f "$scratch/$KOTLIN_ROOT/com/example/acmenotes/MainActivity.kt" ] ||
    fail "MainActivity.kt was not moved"
  [ ! -e "$scratch/$KOTLIN_ROOT/com/syzygyhub" ] ||
    fail "the old package folder remains"
  # Name checks, each on a fresh copy of the untouched project.
  check_name "Syzygy Notes" com.example.syzygynotes accepted
  check_name "My SyzygyBase" com.example.mine refused
  check_name "Syzygy Base" com.example.mine refused
  check_name "My App" com.example.syzygybase refused
  check_name "My App" com.syzygyhub.mine refused
  check_name "My App" com.syzygy.mine refused
  check_name "Syzygy Ai Flutter" com.example.mine refused
  check_message "Syzygy Core Flutter" \
    'Error: --name "Syzygy Core Flutter" collides with a Syzygy package'
  check_name "Abcdefghij Abcdefghij Abcdefghij Abcdefg" com.example.mine accepted
  check_name "Abcdefghij Abcdefghij Abcdefghij Abcdefgh" com.example.mine refused
  if bash "$scratch/setup.sh" --name "Again" --id com.example.again \
    >/dev/null 2>&1; then
    fail "a second run was not refused"
  fi
  echo "Self-test passed. Copy: $scratch"
}

NAME=""
ID=""
while [ $# -gt 0 ]; do
  case "$1" in
    --name) [ $# -ge 2 ] || usage; NAME="$2"; shift 2 ;;
    --id) [ $# -ge 2 ] || usage; ID="$2"; shift 2 ;;
    --self-test) self_test; exit 0 ;;
    *) usage ;;
  esac
done
[ -n "$NAME" ] && [ -n "$ID" ] || usage

already_set_up && fail "this project has already been set up."

# The name goes into Dart, XML, plist and YAML, so keep it to safe characters.
name_pattern='^[A-Za-z][A-Za-z0-9]*( [A-Za-z0-9]+)*$'
[[ "$NAME" =~ $name_pattern ]] ||
  fail "--name must start with a letter and use only letters, digits and single spaces."
[ "${#NAME}" -le 40 ] || fail "--name must be at most 40 characters."
# Lowercase letters and digits only: valid for both Android and iOS.
id_pattern='^[a-z][a-z0-9]*(\.[a-z][a-z0-9]*)+$'
[[ "$ID" =~ $id_pattern ]] ||
  fail "--id must look like com.example.myapp (lowercase letters and digits)."
reserved=" abstract assert boolean break byte case catch char class const continue default do double else enum extends final finally float for goto if implements import instanceof int interface long native new package private protected public return short static strictfp super switch synchronized this throw throws transient try void volatile while fun in is object typealias val var when "
for segment in ${ID//./ }; do
  [[ "$reserved" != *" $segment "* ]] ||
    fail "--id segment '$segment' is a Java or Kotlin keyword."
done

# FooBar or Foo Bar -> foo_bar
PACKAGE="$(printf '%s' "$NAME" |
  sed -E 's/([a-z0-9])([A-Z])/\1_\2/g; s/ +/_/g' |
  tr '[:upper:]' '[:lower:]')"
# The Syzygy packages an app depends on, or is grown into.
case " syzygy_foundation_flutter syzygy_core_flutter syzygy_services_flutter syzygy_ui_flutter syzygy_ai_flutter syzygy_example " in
  *" $PACKAGE "*) fail "--name \"$NAME\" collides with a Syzygy package" ;;
esac
case " flutter flutter_test flutter_bloc flutter_lints flutter_secure_storage go_router test dart assert break case catch class const continue default do else enum extends false final finally for if in is new null rethrow return super switch this throw true try var void while with " in
  *" $PACKAGE "*) fail "--name gives the reserved package name '$PACKAGE'." ;;
esac
# The template's own name would survive the rename.
squashed="$(printf '%s %s' "$NAME" "$ID" | tr -d ' ._' | tr '[:upper:]' '[:lower:]')"
[[ "$squashed" != *syzygybase* && "$ID" != "$OLD_ID" ]] ||
  fail "choose a name and id that do not contain the template's name."
[[ ! "$ID" =~ (^|\.)syzygy(hub)?(\.|$) ]] ||
  fail "--id must not be under 'syzygy' or 'syzygyhub'."
SLUG="${PACKAGE//_/-}"

# Check every expected pattern before changing anything.
expect() {
  [ -f "$1" ] || fail "expected file not found: $1"
  grep -qF -- "$2" "$1" || fail "expected '$2' in $1"
}
expect pubspec.yaml "name: $OLD_PACKAGE"
expect pubspec.yaml "description: "
expect syzygy.yml "name: syzygy-base-flutter"
expect lib/core/constants/app_constants.dart "'$OLD_NAME'"
expect android/app/build.gradle.kts "namespace = \"$OLD_ID\""
expect android/app/build.gradle.kts "applicationId = \"$OLD_ID\""
expect android/app/src/main/AndroidManifest.xml "android:label=\"$OLD_NAME\""
expect "$KOTLIN_ROOT/$OLD_ID_PATH/MainActivity.kt" "package $OLD_ID"
expect ios/Runner/Info.plist "<string>$OLD_NAME</string>"
expect ios/Runner.xcodeproj/project.pbxproj "PRODUCT_BUNDLE_IDENTIFIER = $OLD_ID;"

# edit <file> <sed expression>...
edit() {
  local file="$1" expression
  shift
  local args=()
  for expression in "$@"; do args+=(-e "$expression"); done
  sed "${args[@]}" "$file" >"$file.new"
  mv "$file.new" "$file"
}

old_id_regex="${OLD_ID//./\\.}"

edit pubspec.yaml "s/^name: $OLD_PACKAGE\$/name: $PACKAGE/" \
  "s/^description: .*/description: '$NAME'/"
edit syzygy.yml "s/^name: syzygy-base-flutter\$/name: $SLUG/"
while IFS= read -r file; do
  edit "$file" "s/package:$OLD_PACKAGE\//package:$PACKAGE\//g"
done < <(grep -rl "package:$OLD_PACKAGE/" lib test)
edit lib/core/constants/app_constants.dart "s/'$OLD_NAME'/'$NAME'/"
edit android/app/build.gradle.kts "s/\"$old_id_regex\"/\"$ID\"/g"
edit android/app/src/main/AndroidManifest.xml \
  "s/android:label=\"$OLD_NAME\"/android:label=\"$NAME\"/"
edit ios/Runner/Info.plist "s/<string>$OLD_NAME<\/string>/<string>$NAME<\/string>/g"
edit ios/Runner.xcodeproj/project.pbxproj "s/$old_id_regex/$ID/g"

# Move MainActivity to the folder of the new package.
new_dir="$KOTLIN_ROOT/$(printf '%s' "$ID" | tr . /)"
mkdir -p "$new_dir"
mv "$KOTLIN_ROOT/$OLD_ID_PATH/MainActivity.kt" "$new_dir/MainActivity.kt"
edit "$new_dir/MainActivity.kt" "s/^package $old_id_regex\$/package $ID/"
# rmdir only removes folders that are now empty.
dir="$KOTLIN_ROOT/$OLD_ID_PATH"
while [ "$dir" != "$KOTLIN_ROOT" ]; do
  rmdir "$dir" 2>/dev/null || break
  dir="$(dirname "$dir")"
done

echo "Set up '$NAME' ($ID, package $PACKAGE)."
echo "Next: flutter pub get && flutter run"
