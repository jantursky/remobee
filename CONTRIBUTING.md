# Contributing

Open an issue before a large change. Before a pull request, run:

```sh
swift format lint -r Sources Tests --strict
sh scripts/coverage.sh
sh build.sh
```

Behaviour changes need a test. The fake TV in `Tests/RemoBeeKitTests/FakeTV.swift` covers the
network side. Never commit a real IP address, MAC address or token.
