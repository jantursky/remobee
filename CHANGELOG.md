# Changelog

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions
follow [SemVer](https://semver.org/).

## [Unreleased]

## [1.4.0] - 2026-12-24

### Added

- 350 more apps for the five buttons, among them Max, SkyShowtime, Voyo, Plex, Twitch and Apple Music, each with a
  simple mark in a color of its own. All are `TVApp` cases.
- A page for choosing apps, with search, categories and dots on the apps the TV has installed. Drag the buttons
  to reorder them.
- `TVRemote.isInstalled(_:)` asks the TV whether it has an app, without starting it.

### Changed

- New settings: a card for the TV, the app buttons as they look on the remote and swatches for the appearance.
  The window is as tall as the settings need.

## [1.3.0] - 2026-12-24

### Added

- Prime Video, Disney+, Spotify and Apple TV, also as `TVApp` cases.
- Five app buttons at the bottom of the remote, chosen in the settings.
- Volume, channel and arrow buttons repeat while held.
- Buttons light up when pressed, also from the Mac keyboard, with a tap on Force Touch trackpads.

## [1.2.0] - 2026-12-24

### Added

- Appearance in the settings: System, Light or Dark.
- The name of the chosen TV under the title.

### Changed

- The window looks like a remote: a round direction pad, volume and channel rockers, amber main buttons.
- A new remote icon in the menu bar.

## [1.1.0] - 2026-12-24

### Added

- Channel up and down, as buttons, on Page Up and Page Down, and as `TVKey` cases.
- Rewind, play, pause and fast forward, and the number keys from the Mac keyboard.
- Typing on the TV (⌘T), and `TVRemote.type(_:)`.

## [1.0.0] - 2026-12-23

### Added

- `RemoBeeKit`: keys, power on and off, Netflix and YouTube, token in the Keychain.
- RemoBee menu bar app with keyboard shortcuts.
- The app and `TVDiscovery` find TVs on the network with Bonjour.
