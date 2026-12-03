# lk21-cli

Search, browse, and stream movies and series from [lk21.de](https://lk21.de) in your terminal.

`lk21-cli` is a small POSIX `sh` script. It resolves the real HLS stream and hands it to `mpv` or `vlc`, so there is no browser, no ads, and no pop-ups.

```
$ lk21-cli "queen of tears"
 1) Queen of Tears (2024) - Series (2024) [Series S1 E16] [9.1]
 2) Queen of Divorce (2024) - Series (2024) [Series S1 E12] [8.9]
 ...
```

## Why lk21.de?

The original target was Idlix (`z3.idlixku.com`). Its catalog API is readable, but playback is protected by Cloudflare Turnstile: the player asks for a captcha token before it releases a session, so a terminal client cannot fetch the video URL. lk21.de serves a plain HTML player and a verifiable HLS URL, which makes full terminal playback possible.

This project is not affiliated with lk21, Idlix, or any content provider.

## Features

- Search movies and series from the terminal.
- Browse latest, popular, and top-rated movies, plus the latest series.
- Season and episode picker for series.
- Direct playback with `mpv`, `vlc`, or Android intents on Termux.
- Continue from history (`-c`).
- Optional download with `yt-dlp` (or `curl`).
- Works without `fzf`: a numbered fallback menu is built in.
- Monochrome UI. No colour noise, no URLs in the picker.

## Dependencies

Required:

- `curl`
- `mpv` or `vlc`

Recommended:

- `fzf` for the fuzzy picker
- `yt-dlp` for `--download`

Optional menu programs: `rofi`, `dmenu`.

### Termux

```sh
pkg install curl fzf mpv
```

For Android 14, install `termux-am` if the player does not open:

```sh
pkg install termux-am
```

## Install

```sh
git clone https://github.com/Zoltraak57/lk21-cli.git
cd lk21-cli
make install
```

The default prefix is `/usr/local`. To install into your home directory without root:

```sh
make install PREFIX="$HOME/.local"
```

Or copy the script manually:

```sh
install -m 755 lk21-cli "$HOME/.local/bin/lk21-cli"
```

## Usage

```sh
lk21-cli                          # prompt for a search query
lk21-cli "avengers endgame"       # search and pick
lk21-cli search batman -p 2       # search page 2
lk21-cli latest                   # newest movies
lk21-cli popular                  # popular movies
lk21-cli rating                   # top-rated movies
lk21-cli series                   # newest series
lk21-cli play avengers-endgame-2019
lk21-cli play queen-of-tears-2024 -s 1 -e 3
lk21-cli -c                       # continue from history
```

### Options

| Option | Description |
| --- | --- |
| `-p, --page N` | Result or browse page (default: `1`) |
| `-s, --season N` | Season number for a series |
| `-e, --episode N` | Episode number for a series |
| `-S, --select-nth N` | Pick the Nth result without showing a menu |
| `--server NAME` | Player server: `p2p` (default), `cast`, `hydrax` |
| `--vlc` | Use VLC instead of mpv |
| `--player NAME` | Player command (`mpv`, `vlc`, ...) |
| `--download` | Download the stream instead of playing it |
| `--debug` | Print the resolved `.m3u8` URL only |
| `--no-detach` | Run the player in the foreground |
| `-c, --continue` | Resume from history |
| `-h, --help` | Show help |
| `-V, --version` | Show version |

### Environment

| Variable | Default | Description |
| --- | --- | --- |
| `LK21_SITE` | `https://lk21.de` | Main site |
| `LK21_SEARCH_BASE` | auto | Search API base; discovered from the search page when empty |
| `LK21_SEARCH_REFERER` | `https://tv13.lk21official.cc/` | Referer required by the search API |
| `LK21_SERIES_SITE` | `https://dramamu.lk21.de` | Series site |
| `LK21_SERVER` | `p2p` | Player server: `p2p`, `cast`, `hydrax` |
| `LK21_PLAYER` | auto | Player command |
| `LK21_PLAYER_FLAGS` | empty | Extra player flags |
| `LK21_MENU` | auto | `fzf`, `rofi`, `dmenu`, or `plain` |
| `LK21_STATE_DIR` | `$XDG_STATE_HOME/lk21-cli` | History directory |
| `LK21_DOWNLOAD_DIR` | `.` | Download directory |
| `LK21_MPV_CONFIG_DIR` | `/storage/emulated/0/mpv` | mpv-android config directory |

## How it works

1. Search uses the JSON endpoint advertised by the site (`data-search_url`).
2. Movie and series pages are plain server-rendered HTML.
3. Series episodes are embedded in a `#season-data` JSON block.
4. The player iframe points at `videonode.de/iframe3/<server>/<id>`.
5. `POST https://videonode.de/api.php` with `host` and `id` returns an embed URL.
6. `GET https://playcdn.de/verify/<slug>` returns the final `.m3u8`.
7. `mpv` or `vlc` receives the HLS URL with the right referer and user agent.

The `p2p` server is the tested path. `cast` and `hydrax` use separate players; when they cannot be resolved, the client falls back to `p2p`.

## History

History is stored in:

```
${XDG_STATE_HOME:-$HOME/.local/state}/lk21-cli/history
```

Each line records the type, slug, title, season, and episode. `lk21-cli -c` shows the last 20 entries.

## Tests

```sh
sh tests/run.sh
```

The suite is offline and fixture-based. It covers search JSON, detail HTML, episode JSON, player iframes, embed/verify JSON, browse lists, history, and menu formatting.

## Disclaimer

`lk21-cli` only resolves links that the site already publishes. It does not host, store, or upload any video. All content belongs to its respective owners. Use it only where the content is legal for you to access.
