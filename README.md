# blood-mail

> **Built for [Flecks](https://github.com/javadroid/flecks)** — pure-Blood **IMAP4rev1**, **SMTPS**, **MIME**, **connection pooling (`ImapPool`)**, **flat-file caching**, and **44.1 kHz WAV chime synthesis**. Zero Node.js, zero npm, zero SQLite.

Built on **[blood-tls](https://github.com/javadroid/blood-tls)** (pure-Blood TLS 1.3 with automatic Windows Schannel fallback).

---

## Promo Video

[![Watch blood-mail promo video](promo/poster.png)](promo/blood-mail-ad.mp4)

> **[Watch `promo/blood-mail-ad.mp4`](promo/blood-mail-ad.mp4)** — pure-Blood email engine showcase (45 s, 1920x1080 @ 30 fps).

---

## Launch Film (Bloodshot)

> **[Watch `promo/blood_mail.mp4`](promo/blood_mail.mp4)** — **blood-mail** launch film: 27 s, 1920x1080 @ 60 fps, H.264 + AAC stereo 48 kHz, built in **Bloodshot** with **Blood 0.0.30**, with an original soundtrack synthesized in Blood. No external images, footage or samples.

| Time | Shot | Copy |
| ---: | --- | --- |
| 0.0-4.0 s | A white envelope drops into still red liquid and throws up a crown splash | **EMAIL IN BLOOD** (2.0 s), **ZERO NODE.JS** (2.5 s, pink) |
| 4.0-11.5 s | Two tall glass tubes, red for blood-mail and grey for Node.js bridge, fill at the same rate and stop at **7.27 MB** and **45.04 MB**; heights are proportional | **MEMORY** (4.0 s, gone by 5.0 s), **6.2X LESS** (pink) / **MEMORY** (white) at 9.0 s; note: *Fetch-all inbox, one server, working set. Measured on Windows.* |
| 11.5-17.0 s | A wide field of 32 grey envelopes; at 13.0 s one red pulse hits and **8** envelopes flip red together | **UP TO 8 EMAILS** / **1 ROUND TRIP** (pink) |
| 17.0-21.5 s | Low, close angle: the CPU counter falls from **281.1** to **15.6** and the CPU trace drains | *ms of CPU to catch incoming mail, vs Node.js bridge*; **18X LESS CPU** (19.3 s, pink) |
| 21.5-27.0 s | A glossy red wax seal stamped with an envelope lands left of centre, then the title holds | **BLOOD-MAIL** (22.5 s), **IMAP, SMTP and MIME for Blood apps.** (23.0 s), **Open source. Made in Blood.** (23.5 s) |

The film shows the figures measured in the tables below: fetch-all inbox working set **7.27 MB vs 45.04 MB** (6.2x less) and CPU to catch incoming mail **15.6 ms vs 281.1 ms** (18x less CPU). Every word and figure on screen is a constant at the top of [`promo/bloodshot/blood_mail/main.blood`](promo/bloodshot/blood_mail/main.blood).

Film source, 1080p stills, build commands and QA output: [`promo/README.md`](promo/README.md).

---

## Highlights

- **Thread-Safe Connection Pooling (`pool.blood`)** — `ImapPool` shares a single preloaded `blood_tls.TlsConnector`, stores authenticated `ImapClient` sessions inside a zero-heap `std.sync.Mutex`, validates idle connections with `NOOP` outside the lock, and closes unhealthy/expired connections cleanly.
- **Concurrent Sync & Batched Prefetch (`service.blood`)**
  - `sync_account_concurrent`: discovers folders via `LIST "" "*"`, pipelines all `STATUS` checks in **1 single RTT** (`ImapClient.cmd_batch`), **skips empty folders completely**, and overlaps `INBOX` with parallel fetches of non-empty secondary folders via `std.tasks.for_n_bounded`.
  - `sync_accounts_parallel`: syncs multiple accounts simultaneously sharing one `TlsConnector`.
  - `prefetch_bodies` / `prefetch_bodies_pooled`: fetches up to 8 uncached email bodies in **1 single-RTT IMAP command** (`UID FETCH <u1>,<u2>,... (UID BODY.PEEK[])`).
- **Pure-Blood IMAP4rev1 Client (`imap.blood`)** — Tagged commands, **pipelined `cmd_batch` (1-RTT burst)**, binary `{N}\r\n` literal parsing, `LIST` auto-discovery (works with Dovecot `INBOX.*` and standard `Sent`/`Drafts`/`Junk`/`Trash`/`Deleted Messages` servers), `STATUS`, `EXAMINE`, `SELECT`, `FETCH`, `UID SEARCH`, `UID STORE`, `UID MOVE`/`COPY`/`EXPUNGE`, `APPEND`, `NOOP`, `LOGOUT`.
- **Pure-Blood SMTPS Client (`smtp.blood`)** — Implicit TLS (`:465`), multi-line replies, `EHLO`, **`AUTH PLAIN` with automatic `AUTH LOGIN` fallback**, zero-`Vec<str>` single-pass `dot_stuff`, `smtp_verify_auth` (credential check without sending email), `smtp_send_with_connector`. `send_mail` automatically falls back from `INBOX.Sent` to `Sent` when appending sent mail.
- **Optimized MIME & Encoding (`encoding.blood`, `mime.blood`)** — `[u8]` slice loops + pre-sized `std.bytes.Bytes` buffers for Base64, Quoted-Printable, RFC 2047 headers, HTML/CSS/MSO stripping, `BODYSTRUCTURE` attachment detection, and `multipart/mixed` base64 RFC 822 message building.
- **Flat-File Cache & Chime Synth (`store.blood`)** — Multi-account `.env` + `.cache/accounts.json` + `.cache/hidden_accounts.json`, atomic JSON caching (`MAX_CACHED_BODIES = 120`), and pure-Blood 44.1 kHz 16-bit mono RIFF WAV chime synthesis (`crystal`, `drop`, `pulse`, `chime`, `minimal`).
- **Background Mail Watcher (`run_watcher_loop`)** — Lightweight polling loop honoring `ui_heartbeat.json` and `NotifyPrefs`.

---

## Measured Benchmarks & Live Performance

Measured on Windows with **`blood bench`** (`-O3`, Peak RSS **3.7–3.8 MiB**):

| Benchmark | Median | p95 | Peak RSS |
|---|---:|---:|---:|
| `bench_dot_stuff` (CRLF + dot stuffing) | **106.1 ns/iter** | 135.5 ns | 3.7 MiB |
| `bench_strip_html` (HTML + CSS + script + entities) | **1,534.2 ns/iter** | 2,186.6 ns | 3.8 MiB |
| `bench_parse_full_mime` (multipart HTML + PDF att) | **3,544.1 ns/iter** | 4,869.4 ns | 3.8 MiB |
| `bench_base64_encode` (4 KiB payload) | **4,132.7 ns/iter** (~991 MB/s) | 4,886.2 ns | 3.8 MiB |
| `bench_base64_decode` (4 KiB encoded) | **10,372 ns/iter** (~395 MB/s) | 14,974 ns | 3.7 MiB |
| `bench_wav_synth` (44.1 kHz crystal chime) | **843.8 µs/iter** | 976.0 µs | 3.7 MiB |

### Head-to-Head vs Node.js Bridge (`node:tls` / `mail-bridge.mjs`)

Measured live on Windows across two independent mail providers (anonymized):

| Workload | Blood (`blood-mail` + `blood-tls`) | Node.js (`mail-bridge.mjs`) | Advantage |
|---|---:|---:|---|
| On-disk footprint | **1.78 MB** | 89.06 MB (+46.9 KB) | **50.0× smaller** |
| TLS handshake (IMAPS `:993`) | **595–757 ms** (Pure TLS 1.3) | 896–1,023 ms | **26–34% faster** |
| Sync 2 accounts (parallel vs seq) | **3,554 ms** (Schannel) / **3,658 ms** (Auto) | 5,170–15,728 ms (each!) | **2.9–5.9× faster** |
| Fetch-all inbox (Server B) | **2,905 ms** · **7.27 MB** WS · **3.97 MB** PM | 4,644 ms · 45.04 MB WS · 58.65 MB PM | **37% faster · 6.2× less WS · 14.8× less PM** |
| Real cross-account send | **4,533 ms** · 8.31 MB WS | 5,067 ms · 44.79 MB WS | **10.5% faster · 5.4× less RAM** |
| Poll & catch incoming mail | **15.6 ms CPU** · 8.31 MB WS | 281.1 ms CPU · 45.38 MB WS | **18× less CPU · 5.5× less RAM** |
| Peak Working Set RAM | **6.99–8.64 MB** | 44.28–45.38 MB | **5.3–6.4× less RAM** |
| `ImapPool` warm 4-worker reuse | **1,789 ms** (Schannel) / **2,178 ms** (Auto) | 3,622 ms (new conn) | **1.7–2.0× faster** |

---

## Installation

### From GitHub (`package.blood`)

```blood
deps: [
    Dep {
        name: "blood_mail"
        source: .Git { url: "https://github.com/javadroid/blood-mail.git", tag: "v0.1.0" }
        caps: [.Clock, .Env, .Fs, .Net, .Process, .Random, .Scheduler, .Stdio]
        allow_ffi: true
    }
    Dep {
        name: "blood_tls"
        source: .Git { url: "https://github.com/javadroid/blood-tls.git", tag: "v0.1.0" }
        caps: [.Clock, .Fs, .Net, .Random]
        allow_ffi: true
    }
    Dep { name: "tls", source: .Blood, caps: [.Fs] }
    Dep { name: "tls.io", source: .Blood, caps: [.Fs, .Net] }
]
grants: [
    Grant { via: ["tls.io", "tls"], source: .Blood, caps: [.Fs] }
]
```

### In a Local Workspace

In your root `workspace.blood`:

```blood
Workspace {
    members: [
        "blood-tls"
        "blood-mail"
        "your-app"
    ]
}
```

In `your-app/package.blood`:

```blood
deps: [
    Dep { name: "blood_mail", source: .Path { path: "../blood-mail" }, caps: [.Clock, .Env, .Fs, .Net, .Process, .Random, .Scheduler, .Stdio], allow_ffi: true }
    Dep { name: "blood_tls", source: .Path { path: "../blood-tls" }, caps: [.Clock, .Fs, .Net, .Random], allow_ffi: true }
    Dep { name: "tls", source: .Blood, caps: [.Fs] }
    Dep { name: "tls.io", source: .Blood, caps: [.Fs, .Net] }
]
```

Required `provide` block in `main()`:

```blood
provide { std.Unsafe, std.sys.Host, std.tasks.PoolTasks, tls.Unaudited, blood_tls.WinSchannel } {
    // ...
}
```

*(Note: `blood_mail` itself does **not** require `std.Unsafe` in tests; binaries that link `blood_tls` include `std.Unsafe` alongside `blood_tls.WinSchannel`.)*

---

## Configuration (`.env`)

For quick setup, drop a `.env` file in your `app_dir`:

```env
EMAIL_HOST=mail.example.com
EMAIL_USERNAME=you@example.com
EMAIL_PASSWORD=your-app-password
EMAIL_IMAP_PORT=993
EMAIL_SMTP_PORT=465
```

Additional accounts added via `login_account(...)` are persisted under `<app_dir>\.cache\accounts.json`.

---

## Usage Examples

### 1. Sync Inbox, Read a Clean Body, & Paginate

```blood
let sync = blood_mail.sync_account(".", "", 25u64)
if sync.ok && sync.emails.len() > 0u64 {
    let first = sync.emails[0]
    let body = blood_mail.fetch_body(".", "", first.folder, first.uid, blood_mail.FetchBodyOptions {
        peek_only: true,
        force_refresh: false,
    })
    // body.body is already MIME-decoded and HTML-stripped!

    if sync.has_more_inbox {
        let older = blood_mail.load_page(".", "", "INBOX", sync.oldest_inbox_uid, 25u64)
    }
}
```

### 2. High-Concurrency `ImapPool` + Parallel Sync

```blood
// Concurrent folder sync (overlaps INBOX with secondary folders)
let synced = blood_mail.sync_account_concurrent(".", "", blood_mail.SyncOptions {
    inbox_limit: 25u64,
    max_concurrency: 3u64,
    tls_mode: blood_tls.TlsMode.Auto,
})

// Multi-account parallel sync
let all = blood_mail.sync_accounts_parallel(".", ["a@example.com", "b@example.com"], blood_mail.SyncOptions {
    inbox_limit: 25u64,
    max_concurrency: 4u64,
    tls_mode: blood_tls.TlsMode.Auto,
})

// Thread-safe pooled fetches across 4 concurrent workers
let pool = match blood_mail.ImapPool.new(blood_mail.PoolConfig {
    max_idle_per_account: 4u64,
    idle_ttl_ms: 90_000u64,
    timeout_ms: 20_000u32,
    tls_mode: blood_tls.TlsMode.Auto,
}) {
    .Ok(p) => move p,
    .Err(e) => { dbg(e); return 1u8 },
}

let bodies = std.tasks.for_n_bounded(uids.len(), 4u64) { idx =>
    blood_mail.fetch_body_pooled(pool, ".", "", "INBOX", uids[idx], blood_mail.FetchBodyOptions {
        peek_only: true,
        force_refresh: false,
    })
}
pool.close()
```

### 3. Single-RTT Batched Body Prefetch

```blood
let batch = blood_mail.prefetch_bodies(blood_mail.PrefetchRequest {
    app_dir: ".",
    account_email: "",
    folder: "INBOX",
    uids_csv: "3086,3085,3084,3083",
})
```

### 4. Send Plain or Multipart Email with Attachments

```blood
let res = blood_mail.send_mail(".", "", blood_mail.SendPayload {
    from: "you@example.com",
    to: "alice@example.com, bob@example.com",
    cc: "team@example.com",
    bcc: "",
    subject: "Quarterly Report",
    body: "Hi all,\n\nReport attached.",
    attachment_paths: ["C:\\docs\\report.pdf"],
})
```

### 5. Verify SMTP Credentials Without Sending Mail

```blood
match blood_mail.smtp_verify_auth("mail.example.com", 465u16, "you@example.com", "pw", 15_000u32, blood_tls.TlsMode.Auto) {
    .Ok(backend) => dbg("SMTP OK via ${backend}"),
    .Err(e) => dbg("SMTP failed: ${e}"),
}
```

### 6. Use MIME & Encoding Helpers Directly

```blood
let (plain_body, attachments) = blood_mail.parse_full_mime(raw_rfc822)
let clean_text = blood_mail.strip_html(raw_html)
let decoded_subject = blood_mail.decode_rfc2047("=?UTF-8?B?SGVsbG8=?=")
let wav_bytes = blood_mail.build_wav_bytes("crystal") // 44.1 kHz 16-bit mono RIFF WAV
```

---

## API Reference

| Module | Key Types & Functions |
|---|---|
| `types.blood` | `AccountConfig`, `MailHeader`, `MailAttachment`, `SyncResponse`, `PageResponse`, `BodyResponse`, `PrefetchResponse`, `FlagResponse`, `SendPayload`, `LoginPayload`, `LoginResponse`, `SavedDraft`, `NotifyPrefs`, `SyncOptions`, `FetchBodyOptions`, `PoolConfig`, `Rfc822Message`, `PrefetchRequest` |
| `pool.blood` | `ImapPool.new`, `ImapPool.acquire`, `ImapPool.release`, `ImapPool.idle_count`, `ImapPool.close` |
| `service.blood` | `sync_account`, `sync_account_concurrent`, `sync_accounts_parallel`, `load_page`, `load_page_pooled`, `fetch_body`, `fetch_body_pooled`, `prefetch_bodies`, `prefetch_bodies_pooled`, `update_flag`, `update_flag_pooled`, `send_mail`, `login_account`, `remove_account`, `run_watcher_loop` |
| `imap.blood` | `ImapClient.connect`, `connect_with_mode`, `connect_with_connector`, `cmd`, **`cmd_batch`**, `append_raw`, `noop`, `close`, `parse_list_folders`, `parse_search_uids`, `parse_status_counts`, `line_to_mail_header` |
| `smtp.blood` | `smtp_send`, `smtp_send_with_connector`, `smtp_verify_auth`, `dot_stuff` |
| `mime.blood` | `parse_full_mime`, `build_rfc822_message`, `extract_bodystructure_attachments`, `split_header_body`, `unfold_headers`, `header_get` |
| `encoding.blood` | `base64_encode`, `base64_wrap_76`, `base64_decode`, `qp_decode`, `decode_rfc2047`, `strip_html`, `account_slug`, `folder_slug`, `parse_from_header`, `split_addresses`, `make_initials`, `format_short_date`, `format_bytes`, `guess_mime_type`, `path_basename` |
| `store.blood` | `load_env_account`, `load_saved_accounts`, `save_saved_accounts`, `list_active_accounts`, `resolve_account`, `load_cached_sync`, `load_cached_body`, `save_cached_body`, `prune_body_cache`, `load_notify_prefs`, `save_notify_prefs`, `build_wav_bytes`, `ensure_sound_wav` |

---

## Build, Lint, Bench & Test

```powershell
# Check, lint, and run unit tests (Windows)
cmd /c build-win.cmd

# Lint only (0 errors, 0 warnings, 0 advices)
blood lint blood_mail

# Run hot-path CPU benchmarks (-O3)
cd blood-mail && blood bench

# Run full live end-to-end concurrency suite (isolated TempDir, never sends spam)
cmd /c "call `"C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat`" >nul && set `"BLOOD_MAIL_LIVE_ENV=C:\path\to\.env`" && blood test blood_mail --show-output --timeout 90"
```

---

## Security Notice

- Never commit `.env` or `.cache/` (both are ignored in `.gitignore`).
- Credentials passed to `BLOOD_MAIL_LIVE_ENV` are copied into an isolated `TempDir` and deleted when the test finishes.
- On Windows, set `tls_mode: blood_tls.TlsMode.FallbackOnly` in `SyncOptions` / `PoolConfig` if you want strictly OS-maintained Windows Schannel TLS instead of Blood's unaudited pre-alpha `pkg/tls`.

## Related Projects

- **[Flecks](https://github.com/javadroid/flecks)** — Featherlight native Blood email client that `blood-mail` was built for
- **[blood-tls](https://github.com/javadroid/blood-tls)** — Pure-Blood TLS 1.3 client with automatic Windows Schannel TLS 1.2/1.3 fallback

## License

MIT — see [LICENSE](LICENSE).
