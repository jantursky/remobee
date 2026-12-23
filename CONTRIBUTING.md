# Contributing

Open an issue before a large change. Before a pull request, run:

```sh
swift format lint -r Sources Tests --strict
sh scripts/coverage.sh
sh build.sh
```

Behaviour changes need a test. The fake TV in `Tests/RemoBeeKitTests/FakeTV.swift` covers the
network side. Never commit a real IP address, MAC address or token.

## Releases

Releases are built on a maintainer's Mac, with a Developer ID certificate in the keychain.
Store the notarization login once:

```sh
xcrun notarytool store-credentials remobee-notary --team-id <team> --apple-id <email>
```

Then run `sh publish.sh 1.2.3 --dry-run`, and the same command without `--dry-run`. It signs and
notarizes the app, sets the version, updates the changelog, tags, pushes and creates the GitHub
release with the zip attached.

`sh publish.sh install` installs a signed build on your Mac, and `sh publish.sh docs` deploys the
documentation once `apps/docs` is linked to a Vercel project.
