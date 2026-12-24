<p align="center">
  <img src=".github/assets/banner.svg" alt="RemoBee: samsung tv remote for your mac" width="420">
</p>

# RemoBee

A small macOS menu bar remote for Samsung Smart TVs, with `RemoBeeKit`, the Swift
package behind it. It talks to the TV directly over your local network. There is no
cloud service and no account.

[Docs](https://remobee-docs.vercel.app) · [Download](https://github.com/jantursky/remobee/releases/latest) · [Changelog](CHANGELOG.md)

<p>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset=".github/assets/remote-dark.png">
    <img src=".github/assets/remote-light.png" alt="The RemoBee window: power buttons, direction wheel, volume and channel rockers, playback and five app buttons" width="272">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset=".github/assets/settings-dark.png">
    <img src=".github/assets/settings-light.png" alt="RemoBee settings with the TV card, the app buttons and the appearance" width="272">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset=".github/assets/keyboard-dark.png">
    <img src=".github/assets/keyboard-light.png" alt="Typing on the TV from the Mac keyboard" width="272">
  </picture>
</p>

It is written for a 2025 Samsung QE65Q7FAAU (Tizen). Other Tizen models that use the
encrypted WebSocket on port 8002 should work, but none has been tried yet.

## What it does

- Finds the TV on your network with Bonjour, so there is no address to type.
- Turns the TV on (Wake-on-LAN) and off.
- Volume, mute, channel up and down, arrows, OK, Back, Home and Source.
- Rewind, play, pause, fast forward and the number keys.
- Hold a volume, channel or arrow button to repeat it.
- Type on the TV from the Mac keyboard into the field that has focus there.
- Starts apps from five buttons you choose out of 356, among them Netflix, YouTube, Prime Video, Disney+ and Spotify.
- Light and dark, following macOS or set in the settings.
- Keeps the TV's token in the macOS Keychain.
- Tells you why something failed, for example the TV is off or it refused the connection.

## Set up the TV

The Mac and the TV must be on the same network. Menu names differ a little between
firmware versions.

1. **Allow new devices:** Settings › Connection › External Device Manager › Device Connect
   Manager › Access Notification, set to **First Time Only**.
2. **Allow waking over the network:** Settings › Connection › Network › Expert Settings ›
   **Power On with Mobile**, on.
3. Only if RemoBee does not find the TV by itself: find the addresses in Settings › Connection › Network › Network Status › IP Settings.
   Reserve that IP address for the TV in your router so it doesn't change.

## Download

Get `RemoBee-<version>.zip` from the
[latest release](https://github.com/jantursky/remobee/releases/latest), unzip it and move
RemoBee to your Applications folder. The app is signed and notarized, and needs an Apple silicon Mac with macOS 14 or
later.

## Build from source

You need macOS 14 or later and Xcode 16.3 or later.

```sh
git clone https://github.com/jantursky/remobee.git
cd remobee
sh build.sh
open build/RemoBee.app
```

Click the remote icon in the menu bar and pick your TV from the list. If it does not show up,
type its IP address and press **Save and test**. The MAC address is read from the TV. On the first key press the TV asks whether to allow
RemoBee; choose **Allow**. macOS also asks for access to the local network.

The build is signed ad hoc, so macOS may ask for Keychain access again after you rebuild.
With a Developer ID certificate, `sh publish.sh install` signs the app and copies it to
`/Applications`.

## Keyboard shortcuts

These work while the window is open.

| Key | Action |
| --- | --- |
| ⌘P / ⌘O | Power on / off |
| Arrows, Return | Move, OK |
| Delete | Back |
| H / S | Home / Source |
| + / - / M | Volume up / down / mute |
| Page Up / Page Down | Channel up / down |
| [ / Space / P / ] | Rewind / play / pause / fast forward |
| 0 to 9 | Number keys |
| ⌘T | Type on the TV |
| N / Y / A | Netflix / YouTube / Prime Video |
| D / F / V | Disney+ / Spotify / Apple TV |
| ⌘, / ⌘Q | Settings / Quit |

## RemoBeeKit

```swift
.package(url: "https://github.com/jantursky/remobee.git", from: "1.0.0")
```

```swift
import RemoBeeKit

let tv = TVRemote(host: IPv4("192.168.1.50")!, mac: MACAddress("AA:BB:CC:DD:EE:FF"))
try await tv.powerOn()
try await tv.press(.volumeUp)
try await tv.launch(.netflix)
```

Errors are `TVError` values with a readable `localizedDescription`.

## How it works

1. `http://<tv>:8001/api/v2/` reports the model, MAC address and power state
   (`Sources/RemoBeeKit/TVRemote.swift`).
2. Keys go over `wss://<tv>:8002/api/v2/channels/samsung.remote.control`. The TV's
   self-signed certificate is accepted for that IP address only (`TrustDelegate.swift`).
3. Apps are started with a `POST` to `/api/v2/applications/<id>`.
4. Power on sends a UDP magic packet (`WakeOnLAN.swift`). The power key toggles, so the
   power state is checked before it is sent.

The protocol follows [xchwarze/samsung-tv-ws-api](https://github.com/xchwarze/samsung-tv-ws-api),
a Python library that covers much more than RemoBee does, including art mode and text input.
No code is copied from it.

## Development

```sh
swift test
sh scripts/coverage.sh
swift format lint -r Sources Tests --strict
REMOBEE_SCREENSHOTS=$PWD/.github/assets swift test --filter Screenshot
```

The tests run a fake TV on localhost, so no television is needed.

<!-- PROJECTS:START -->
## Other Projects & Products

<table align="center">
  <tr>
    <td align="center" valign="top" width="33%">
      <a href="https://github.com/jantursky/" target="_blank" rel="noopener noreferrer">
        <picture>
          <source media="(prefers-color-scheme: dark)" srcset="https://apptiary.com/projects/icons/github-dark.svg">
          <img src="https://apptiary.com/projects/icons/github-light.svg" alt="GitHub Profile" width="48" height="48">
        </picture>
        <br><b>GitHub Profile</b>
      </a>
      <br><sub>Open-source repositories &amp; code</sub>
    </td>
    <td align="center" valign="top" width="33%">
      <a href="https://podcasttotranscript.com/?utm_source=remobee&amp;utm_medium=readme&amp;utm_campaign=other-projects&amp;utm_content=podcast-to-transcript" target="_blank" rel="noopener noreferrer">
        <picture>
          <source media="(prefers-color-scheme: dark)" srcset="https://apptiary.com/projects/icons/podcasttotranscript-dark.svg">
          <img src="https://apptiary.com/projects/icons/podcasttotranscript-light.svg" alt="Podcast To Transcript" width="48" height="48">
        </picture>
        <br><b>Podcast To Transcript</b>
      </a>
      <br><sub>Podcast transcripts, summaries &amp; chapters</sub>
    </td>
    <td align="center" valign="top" width="33%">
      <a href="https://loupekit.com/?utm_source=remobee&amp;utm_medium=readme&amp;utm_campaign=other-projects&amp;utm_content=loupekit" target="_blank" rel="noopener noreferrer">
        <picture>
          <source media="(prefers-color-scheme: dark)" srcset="https://apptiary.com/projects/icons/loupekit-light.svg">
          <img src="https://apptiary.com/projects/icons/loupekit-light.svg" alt="LoupeKit" width="48" height="48">
        </picture>
        <br><b>LoupeKit</b>
      </a>
      <br><sub>Tech stack, design tokens, AI code checker</sub>
    </td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%">
      <a href="https://textarray.com/?utm_source=remobee&amp;utm_medium=readme&amp;utm_campaign=other-projects&amp;utm_content=textarray" target="_blank" rel="noopener noreferrer">
        <picture>
          <source media="(prefers-color-scheme: dark)" srcset="https://apptiary.com/projects/icons/textarray-light.svg">
          <img src="https://apptiary.com/projects/icons/textarray-light.svg" alt="TextArray" width="48" height="48">
        </picture>
        <br><b>TextArray</b>
      </a>
      <br><sub>Online text transformation tool</sub>
    </td>
    <td align="center" valign="top" width="33%">
      <a href="https://addonhive.com/?utm_source=remobee&amp;utm_medium=readme&amp;utm_campaign=other-projects&amp;utm_content=addonhive" target="_blank" rel="noopener noreferrer">
        <picture>
          <source media="(prefers-color-scheme: dark)" srcset="https://apptiary.com/projects/icons/addonhive-dark-v3.svg">
          <img src="https://apptiary.com/projects/icons/addonhive-light-v3.svg" alt="AddonHive" width="48" height="48">
        </picture>
        <br><b>AddonHive</b>
      </a>
      <br><sub>Addons &amp; integrations hub</sub>
    </td>
    <td align="center" valign="top" width="33%">
      <a href="https://apptiary.com/mobile/games/?utm_source=remobee&amp;utm_medium=readme&amp;utm_campaign=other-projects&amp;utm_content=mobile-games-and-apps" target="_blank" rel="noopener noreferrer">
        <picture>
          <source media="(prefers-color-scheme: dark)" srcset="https://apptiary.com/projects/icons/stores-dark-v2.svg">
          <img src="https://apptiary.com/projects/icons/stores-light-v2.svg" alt="Mobile Games &amp; Apps" width="48" height="48">
        </picture>
        <br><b>Mobile Games &amp; Apps</b>
      </a>
      <br><sub>Android &amp; iOS Applications</sub>
    </td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%">
      <a href="https://jantursky.com/?utm_source=remobee&amp;utm_medium=readme&amp;utm_campaign=other-projects&amp;utm_content=and-more" target="_blank" rel="noopener noreferrer">
        <picture>
          <source media="(prefers-color-scheme: dark)" srcset="https://apptiary.com/projects/icons/more-dark.svg">
          <img src="https://apptiary.com/projects/icons/more-light.svg" alt="And more" width="48" height="48">
        </picture>
        <br><b>And more</b>
      </a>
      <br><sub>More projects, writing &amp; contact</sub>
    </td>
  </tr>
</table>
<!-- PROJECTS:END -->

## License

MIT. Not affiliated with or endorsed by Samsung, Netflix or Google.
