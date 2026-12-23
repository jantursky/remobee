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

Push a tag equal to `CFBundleShortVersionString` in `Support/Info.plist`. The release workflow
signs the app with the Developer ID in the `MACOS_CERT_P12` and `MACOS_CERT_PASSWORD` secrets,
notarizes it with `NOTARY_APPLE_ID` and `NOTARY_PASSWORD`, and attaches the zip to a GitHub
release. Run the workflow by hand to try the build without releasing.
