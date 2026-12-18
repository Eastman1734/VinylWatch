# VinylWatch — a turntable on your wrist

[Русский](README.md) · **English** · [한국어](README.ko.md)

**A round watch is already a record. All it needed was a needle and a pair of hands.**

VinylWatch turns a Wear OS watch (Galaxy Watch Ultra) into a tiny turntable: the record spins in time with the music, the tonearm shows where you are in the track, and you can scratch the disc with your finger, just like on a real deck.

<p>
  <img src="docs/screenshots/screen5.png" width="220" alt="Record with cover art on the label">
  <img src="docs/screenshots/screen6.png" width="220" alt="Scratching: the disc turned by a finger">
</p>

## Form creates design

There was never a brief to "draw a music player". There was a round glass surface, and everything else followed from it:

- **Screen = record.** The disc fills the whole watch face, and the cover art sits on a round label in the center.
- **Bezel = the edge of the record.** A circle invites rotation, so the gestures aren't invented, they're borrowed from vinyl.
- **Tonearm = progress bar.** Instead of a linear slider there is an arm that drifts toward the center as the track plays.
- **The picture never lies.** The disc angle is computed from the playback position (one full turn per 1.8 seconds of audio), so what you see always matches what you hear.

## Play it like a DJ

- **Label** — play/pause.
- **Finger on the record** — it stops. Drag it back and forth: that's a scratch, and reverse really plays backwards.
- **Tonearm** — grab it anywhere along the arm and move it to seek. The sound is muted while you carry the needle; let go and it drops, playing from the new spot.
- **Left edge** — moving vertically along the arc changes the volume.
- **Navigation** — the list and the record sit on one axis: swipe right (or press Back) to reach the playlist, swipe left to return to the disc. Music keeps playing.

## Installation

You need: `adb` (Android platform-tools) in your `PATH`, PowerShell, and "Wireless debugging" enabled on the watch (Settings → About watch → Software → tap the version 7 times → Developer options).

There is nothing to build: the ready-made APK, signed by the author, is on the [Releases](https://github.com/Eastman1734/VinylWatch/releases/latest) page. The script downloads the latest release by itself, pairs with the watch, installs the app, grants the permission and copies your music:

```powershell
# first time: pairing + install + tracks
.\install.ps1 -Pair 192.168.1.50:37123 -Code 123456 -Watch 192.168.1.50:41234 -Music D:\Music

# afterwards — just update the app
.\install.ps1 -Watch 192.168.1.50:41234
```

Supported formats: mp3, m4a, ogg, flac, wav, opus. If a new track doesn't show up in the list, tap "Refresh" at the bottom of the list.

Official builds are published only in Releases. If a debug build was installed on the watch before, uninstall it first: `adb uninstall app.vinylwatch` (save the covers from `files/covers` with `adb pull` beforehand).

## Cover art

The app looks for a cover in this order: file tags → `cover.jpg` / `folder.jpg` / `<track name>.jpg` next to the file → MediaStore thumbnail → a generated colored label. If Galaxy Wearable didn't carry the embedded image over, put `<track name>.jpg` (256×256) into `/sdcard/Android/data/app.vinylwatch/files/covers/`.

The "Fetch covers" button (Wi-Fi only) looks up missing covers in MusicBrainz and the Cover Art Archive. If nothing is found, it retries no earlier than 14 days later.

## Under the hood

- `Library` — tracks from MediaStore and the app's private folders; `Covers` — extraction, caching and the round mask.
- `audio/PcmDecoder` — MediaExtractor + MediaCodec → stereo PCM16 in memory.
- `audio/ScratchEngine` — AudioTrack with a fractional read speed: 1 plays, 0 stops, below 0 plays in reverse. Motor start-up and braking are smoothed exponentially, like a real turntable.
- `ui/Geo` — disc and tonearm geometry (track progress ↔ arm angle).
- `ui/PlayerScreen` — drawing and gestures.
- `PlaybackService` — foreground service + `MediaSession`; after 5 minutes of pause everything is released.

### Saving battery

- Two output modes: DEEP (~46 ms blocks, ~21 wake-ups per second) for normal playback and FAST (~6 ms blocks) only while a finger is on the disc and for 4 seconds afterwards.
- On pause the thread goes to sleep after 0.5 s of silence — zero wake-ups.
- UI: 60 fps only while touched, ~30 while playing, ~7 Hz when paused; in ambient mode, thin gray outlines shifted once a minute.

<details>
<summary>How to measure power consumption</summary>

1. Baseline: the stock Samsung player, the same file, 30 minutes, screen off; then VinylWatch.
2. `adb shell dumpsys batterystats --reset` → play → `adb shell dumpsys batterystats app.vinylwatch`; wake-ups — in Perfetto (`sched`, `power`).
3. Check for audio dropouts with the screen off (the DEEP buffer is ~140 ms); if the CPU falls asleep, add a `PARTIAL_WAKE_LOCK` while playing.

</details>

## Screenshots

<p>
  <img src="docs/screenshots/screen1.jpg" width="160">
  <img src="docs/screenshots/screen2.jpg" width="160">
  <img src="docs/screenshots/screen3.jpg" width="160">
  <img src="docs/screenshots/screen4.jpg" width="160">
</p>

## License

[PolyForm Noncommercial 1.0.0](LICENSE): free for noncommercial use. For commercial use, contact the author via GitHub.
