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

Run `sh publish.sh 1.2.3 --dry-run`, then the same command without `--dry-run`. It sets the
version, updates the changelog, tags and pushes. The release workflow
signs the app with the Developer ID in the `MACOS_CERT_P12` and `MACOS_CERT_PASSWORD` secrets,
notarizes it with `NOTARY_APPLE_ID` and `NOTARY_PASSWORD`, and attaches the zip to a GitHub
release. Run the workflow by hand to try the build without releasing.

`sh publish.sh install` installs a signed build on your Mac, and `sh publish.sh docs` deploys the
documentation once `apps/docs` is linked to a Vercel project.
