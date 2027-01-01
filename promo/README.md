# blood-mail promo assets

| File | What it is |
| --- | --- |
| `blood_mail.mp4` | **blood-mail launch film** — 27.0 s, 1920x1080 @ 60 fps, H.264 (yuv420p, BT.709) + AAC stereo 48 kHz, rendered with Bloodshot on Blood 0.0.30 |
| `stills/02s.png`, `10s.png`, `14.5s.png`, `20s.png`, `25s.png` | One 1080p still per shot, exported straight from the film |
| `bloodshot/blood_mail/` | The Bloodshot film source (5 files) |
| `blood-mail-ad.mp4` | Earlier 45 s, 30 fps promo ad |
| `poster.png` | Poster image |

## The launch film

A 27-second launch film in [Bloodshot](https://github.com/anomalyco/bloodshot), the code-first film studio written in Blood, built with **Blood 0.0.30**. The film is called `blood_mail` (`namespace bloodshot.blood_mail`) and every frame is a pure function of the film clock: no external images, no footage, no samples. Every word on screen, every figure and every cue time lives in constants at the top of [`bloodshot/blood_mail/main.blood`](bloodshot/blood_mail/main.blood).

### Look

- Black background, glossy reflective floor, soft studio light, shallow depth of field (the nearest envelope row is defocused in a layer, falling props carry directional blur, the seal descends out of focus).
- Deep red `#7B060A`, accent pink `#FF4A66`, off-white `#F2F2F2`, grey for the Node.js comparison.
- Headlines: Anton, uppercase, 140 pt on the 960x540 point grid (1920x1080 at 2x). Notes and counters: IBM Plex Mono.
- Every headline wipes in left to right inside a clipped layer while a -2.0 degree tilt settles to level. Hard cuts only, a slow camera push in every shot, and a lot of empty space.

### Shots

| Time | Shot | On screen |
| --- | --- | --- |
| 0.0-4.0 s | Envelope drop | A white envelope falls flat into still red liquid at 1.5 s and throws up a crown splash. `EMAIL IN BLOOD` wipes in at 2.0 s, then `ZERO NODE.JS` in pink at 2.5 s. |
| 4.0-11.5 s | Memory | Two tall glass tubes, red for `blood-mail` and grey for `Node.js bridge`. `MEMORY` is huge on the cut and gone by 5.0 s. Both tubes fill over the same interval with live counters and stop together at **7.27 MB** and **45.04 MB**; heights are proportional (7.27 / 45.04 = 16.1%). At 9.0 s: `6.2X LESS` (pink) and `MEMORY` (white). Note: `Fetch-all inbox, one server, working set. Measured on Windows.` |
| 11.5-17.0 s | Envelope field | A wide field of 32 grey envelopes (8 x 4). At 13.0 s one red pulse sweeps the third row and all **8** envelopes flip red together. `UP TO 8 EMAILS` / `1 ROUND TRIP` (pink). |
| 17.0-21.5 s | CPU | Low, close angle on a glossy floor. The counter falls from **281.1** to **15.6** in ten ticks (~5.7 per second, under the WCAG 2.3.1 flash limit) while the owner label swaps from `Node.js bridge` to `blood-mail` and the CPU trace drains. Caption: `ms of CPU to catch incoming mail, vs Node.js bridge`. At 19.3 s: `18X LESS CPU` in pink. |
| 21.5-27.0 s | Wax seal | A glossy red wax seal stamped with an envelope descends and lands left of centre on 22.5 s. `BLOOD-MAIL` at 22.5 s, `IMAP, SMTP and MIME for Blood apps.` at 23.0 s, `Open source. Made in Blood.` at 23.5 s, then hold. |

The figures are the ones measured in [`../README.md`](../README.md): fetch-all inbox working set 7.27 MB vs 45.04 MB (6.2x less), and CPU to catch incoming mail 15.6 ms vs 281.1 ms (18x less CPU).

### Sound

Original soundtrack synthesised sample by sample in [`bloodshot/blood_mail/soundtrack.blood`](bloodshot/blood_mail/soundtrack.blood) (48 kHz stereo, 1,296,000 frames), then mastered with `audio.master_buffer_lufs` to -16.0 LUFS and a -1.6 dBTP ceiling and faded to silence before 27.0 s:

| Time | Sound |
| --- | --- |
| 0.0-1.5 s | Soft band-swept whoosh leaning into the drop |
| 1.5 s | Liquid impact: sub thump, low burst, spray and two low notes |
| 1.9-3.3 s | Short lull (the splash tail decays to silence) |
| 3.3-4.0 s | Low sine riser out of the lull |
| 4.0-21.5 s | Steady driving beat at 120 BPM: kick, moving bass, chord stabs, off-beat hats and claps |
| 9.0 s and 13.0 s | Accents: reverse riser, thump, crash and bell partials (plus a falling zap at 13.0 s) |
| 17.35-19.1 s | Soft odometer ticks and a falling blip on every step of the CPU counter (10 steps, 175 ms apart) |
| 21.5 s | Dip: the beat drops out into a low thud, sub swell and reverse riser |
| 22.5 s | The biggest hit: sub drop, noise slam, six bell partials and a warm pad |
| 25.3-26.96 s | Raised-cosine fade to true silence |

### Source layout

| File | Role |
| --- | --- |
| `bloodshot/blood_mail/main.blood` | All copy, figures, cue times, palette and layout constants; `FilmRig`; `blood_mail_scene()`; `main()` |
| `bloodshot/blood_mail/paint.blood` | Vector primitives (rounded rects, polygons, gradient rects, radial glows, rings, spikes, exact-width text) and the tilt-and-wipe headline |
| `bloodshot/blood_mail/objects.blood` | Envelopes, crown splash, glass tubes, wax seal |
| `bloodshot/blood_mail/shots.blood` | The five shots and the `Painter` |
| `bloodshot/blood_mail/soundtrack.blood` | Soundtrack synthesis and mastering |

### Rebuild

The film lives in the Bloodshot checkout at `src/examples/flagship/blood_mail/` (copy the five files from `bloodshot/blood_mail/` here). Bloodshot's `workspace.blood` pins an older toolchain, so builds with Blood 0.0.30 set `BLOOD_TOOLCHAIN=local` and point `BLOOD_BIN` / `BLOOD_STD_STORE` at the Blood 0.0.30 install. Blood 0.0.30 also rejects one borrow in `src/verify/visual_text.blood` (`record_word_collision`), fixed by copying the hit's fields into locals before writing the updated record.

```powershell
# In E:\bloodshot with Blood 0.0.30
$env:BLOOD_BIN='E:\DevCaches\blood-0.0.30\extracted\bin\blood.exe'
$env:BLOOD_STD_STORE='E:\DevCaches\blood-0.0.30\extracted\share\blood\std-store'
$env:BLOOD_TOOLCHAIN='local'

# Verify every frame on the CPU (layout, type, contrast, motion and audio gate)
.\scripts\bloodshot.cmd verify blood_mail

# Export 1080p stills (frame numbers at 60 fps: 2 s, 10 s, 14.5 s, 20 s, 25 s)
.\target\blood_mail.exe --stills target\final_stills --at f120,f600,f870,f1200,f1500

# Render the 27 s, 1080p60 film with H.264 + AAC
.\scripts\bloodshot.cmd render blood_mail target\blood_mail.mp4 --preset print
```

### QA

CPU verification of all 1,620 frames (layout, type, contrast, word collisions, motion and the BS.1770-4 audio gate) is clean:

```text
> .\scripts\bloodshot.cmd verify blood_mail
CLEAN (1620 frames, 0 findings, 1180 ms)
```

`verify` on the final build reports `clean: true`, 0 findings, `peak_tris: 2539` (budget 4,096), and audio QA passed (`integrated_lufs: -15.99`, `true_peak_dbtp: -1.70`, 0 clicks, 0 clipped samples). The JSON is saved in [`qa/verify.json`](qa/verify.json).

Render:

```text
> .\scripts\bloodshot.cmd render blood_mail target\blood_mail.mp4 --preset print
rendered: E:/bloodshot/target/blood_mail.mp4 (1920x1080 @ 60fps, 1620 frames [0..1620) in 484595 ms, ~3.3 fps; dedup 74/1620 (4%); 1x; verify 1019 ms)
```

Decoded delivery check (`ffprobe`, full JSON in [`qa/ffprobe.json`](qa/ffprobe.json)):

| Stream | Values |
| --- | --- |
| Video | h264, 1920x1080, yuv420p, tv range, bt709, 60/1 fps, 1,620 frames, 4,479,179 bps |
| Audio | aac, 48,000 Hz, 2 channels, 261,258 bps |
| Container | 27.000000 s, 16,043,835 bytes, 4,753,728 bps, SHA-256 `D0FABAD6CEA7C4FFD73DAF915609F017EF0973ABB297243F946A7A543EFF524D` |

Picture and audio QA on the decoded MP4 (1,620 PNG frames + 48 kHz PCM from AAC; full JSON in [`qa/picture_audio_qa.json`](qa/picture_audio_qa.json)):

```text
> target\qa.exe --frames target\blood_mail_qa_frames --fps 60 --audio target\blood_mail_qa.wav --strict-small-patch --cues "envelope:1.5,email_in_blood:2.0,zero_node:2.5,memory:4.0,memory6x:9.0,pulse:13.0,cpu:17.0,cpu18x:19.3,dip:21.5,seal_hit:22.5" --json
{"passed":true, ...}
```

- **Picture:** `passed: true`, 1,620 frames at 1920x1080 @ 60 fps, `flash_violations: 0`, `flash_warnings: 0`, `black_head_frames: 0`, `black_tail_frames: 0`, `low_luma_spans: 0`. `warning_count: 8` is the advisory `frozen_spans` list (the slow-push holds and the end card, each with `max_mad` 0.00029-0.00049 against the 0.0005 threshold).
- **Audio (decoded AAC):** `passed: true`, `integrated_lufs: -16.03`, `max_momentary_lufs: -9.63`, `true_peak_dbtp: -1.50`, `lra_lu: 5.15`, `rms_dbfs: -17.16`, `crest_factor_db: 15.51`, `click_count: 0`, `clipped_samples: 0`, `max_hf_step_db: 5.06`; all 11 checks true (`lufs`, `true_peak`, `clipping`, `dc`, `clicks`, `stereo_corr`, `sub_side`, `seam`, `sof_chop`, `eof_chop`, `hf_floor`).
- **A/V cues:** the impact (1.5 s), beat entry (4.0 s), CPU cut (17.0 s) and dip (21.5 s) land within 2 ms of their audio onsets; the seal hit's audio lands at 22.501 s (video luma peak 22.55 s, -49 ms); every probed cue is within the ±150 ms window.
- The audio-only QA JSON is [`qa/audio_qa.json`](qa/audio_qa.json) and the render log is [`qa/render.log`](qa/render.log).
