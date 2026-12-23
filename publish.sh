#!/bin/sh
# Local publishing commands.
#
#   sh publish.sh 1.1.0            release: sign, notarize, tag, push, GitHub release
#   sh publish.sh 1.1.0 --dry-run  the same checks, changes nothing
#   sh publish.sh install          build, sign and install into /Applications
#   sh publish.sh docs             deploy the documentation to Vercel
#
# A release is built on this Mac. It needs a Developer ID certificate in the keychain and the
# notarization login, stored once with:
#   xcrun notarytool store-credentials remobee-notary --team-id <team> --apple-id <email>
set -eu
cd "$(dirname "$0")"

fail() {
  echo "publish: $*" >&2
  exit 1
}

usage() {
  sed -n '3,8p' publish.sh | sed 's/^# \{0,1\}//'
  exit 1
}

developer_id() {
  echo "${SIGN_IDENTITY:-$(security find-identity -v -p codesigning | awk -F'"' '/Developer ID Application/ {print $2; exit}')}"
}

install_app() {
  identity="$(developer_id)"
  SIGN_IDENTITY="${identity:--}" sh build.sh
  pkill -f '/Applications/RemoBee.app/Contents/MacOS/RemoBee' || true
  rm -rf /Applications/RemoBee.app
  ditto build/RemoBee.app /Applications/RemoBee.app
  open /Applications/RemoBee.app
  echo "Installed /Applications/RemoBee.app"
}

deploy_docs() {
  cd apps/docs
  [ -f .vercel/project.json ] || fail "apps/docs is not linked to Vercel yet. Run once: cd apps/docs && npx vercel link"
  # The docs read files from the repository root, so they are built here and uploaded ready.
  npm install
  npx vercel pull --yes --environment=production
  npx vercel build --prod
  npx vercel deploy --prebuilt --prod
}

release() {
  version=$1
  dry=$2
  echo "$version" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' || fail "the version must look like 1.2.3"
  [ "$(git branch --show-current)" = main ] || fail "switch to main first"
  [ -z "$(git status --porcelain)" ] || fail "commit or stash your changes first"
  git fetch --quiet --tags origin
  [ -z "$(git log --oneline HEAD..origin/main)" ] || fail "origin/main is ahead, pull first"
  ! git rev-parse -q --verify "refs/tags/$version" >/dev/null || fail "tag $version already exists"
  if ! grep -q "^## \[$version\]" CHANGELOG.md; then
    notes="$(awk '/^## \[Unreleased\]/ { on = 1; next } /^## / { on = 0 } on && NF' CHANGELOG.md)"
    [ -n "$notes" ] || fail "describe the changes under [Unreleased] in CHANGELOG.md first"
  fi

  identity="$(developer_id)"
  [ -n "$identity" ] || fail "no Developer ID Application certificate in the keychain"
  profile="${NOTARY_PROFILE:-remobee-notary}"
  xcrun notarytool history --keychain-profile "$profile" >/dev/null 2>&1 ||
    fail "no working notarization login '$profile', see the top of publish.sh"
  gh auth status --active >/dev/null 2>&1 || fail "sign in with: gh auth login"

  swift format lint -r Sources Tests --strict
  sh scripts/coverage.sh
  sh build.sh

  if [ "$dry" = yes ]; then
    echo "Dry run passed. Nothing was changed."
    return
  fi
  printf 'Release %s publicly on GitHub? [y/N] ' "$version"
  read -r answer
  [ "$answer" = y ] || fail "cancelled"

  # Nothing is committed until Apple accepts the build, so a failure leaves no trace.
  trap 'git checkout --quiet -- Support/Info.plist CHANGELOG.md; rm -f CHANGELOG.tmp' EXIT
  plist=Support/Info.plist
  if [ "$(plutil -extract CFBundleShortVersionString raw "$plist")" != "$version" ]; then
    build=$(($(plutil -extract CFBundleVersion raw "$plist") + 1))
    sed -i '' \
      -e "/CFBundleShortVersionString/s|<string>[^<]*</string>|<string>$version</string>|" \
      -e "/CFBundleVersion/s|<string>[^<]*</string>|<string>$build</string>|" "$plist"
  fi
  if ! grep -q "^## \[$version\]" CHANGELOG.md; then
    awk -v heading="## [$version] - $(date +%F)" '{ print } /^## \[Unreleased\]/ { print ""; print heading }' CHANGELOG.md >CHANGELOG.tmp
    mv CHANGELOG.tmp CHANGELOG.md
  fi

  SIGN_IDENTITY="$identity" sh build.sh
  zip="build/RemoBee-$version.zip"
  ditto -c -k --keepParent build/RemoBee.app "$zip"
  xcrun notarytool submit "$zip" --keychain-profile "$profile" --wait | tee build/notary.log
  grep -q "status: Accepted" build/notary.log || fail "Apple did not accept the build"
  xcrun stapler staple build/RemoBee.app
  ditto -c -k --keepParent build/RemoBee.app "$zip" # again, now with the ticket inside
  awk -v v="$version" '/^## \[/ { on = index($0, "[" v "]") > 0; next } on' CHANGELOG.md >build/notes.md

  git diff --quiet || git commit -qam "Release $version"
  trap - EXIT
  git tag -a "$version" -m "Release $version"
  git push --atomic origin main "$version"
  gh release create "$version" "$zip" --verify-tag --title "$version" --notes-file build/notes.md
}

case "${1:-}" in
  install) install_app ;;
  docs) deploy_docs ;;
  "" | -h | --help) usage ;;
  *)
    case "${2:-}" in
      "") release "$1" no ;;
      --dry-run) release "$1" yes ;;
      *) usage ;;
    esac
    ;;
esac
