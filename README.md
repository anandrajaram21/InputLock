# InputLock 🎙️

A tiny macOS menu bar app that keeps your **sound input** on the microphone *you* chose.

macOS likes to switch the input device on its own whenever you plug in headphones, connect AirPods,
or attach a webcam. InputLock watches for that and switches it straight back.

## Features

- Lives in the menu bar only (no Dock icon)
- Pick the input device to lock from a list
- Switches back instantly when macOS (or anything else) changes the input
- Remembers your device by its unique ID, so it re-locks when you plug it back in
- Toggle locking on/off, plus **Launch at Login**
- No permissions needed, no network access, ~200 lines of Swift

## Install

1. Download `InputLock.zip` from the [latest release](../../releases/latest) and unzip it.
2. Move `InputLock.app` to `/Applications`.
3. The app is not notarized, so the first time, run:
   ```sh
   xattr -dr com.apple.quarantine /Applications/InputLock.app
   ```
   (or right-click the app → **Open** and confirm.)

## Usage

Click the mic icon in the menu bar and choose the device you want to keep.

| Icon | Meaning |
| --- | --- |
| `mic.fill` | Locking is active |
| `mic.slash` | No device chosen, or locking is disabled |

- Click the checked device again to clear the lock.
- If your chosen device is unplugged, it shows as *(disconnected)*, and InputLock leaves the input alone until it comes back.

## Build from source

Requires Xcode command line tools (Swift 5.9+), macOS 13+.

```sh
./scripts/build-app.sh
open build/InputLock.app
```

## How it works

InputLock registers CoreAudio property listeners for
`kAudioHardwarePropertyDefaultInputDevice` and `kAudioHardwarePropertyDevices`.
Whenever either changes, if your chosen device is connected and isn't the default input,
it sets it back as the default input.

## License

MIT
