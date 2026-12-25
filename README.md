<p align=center>
<br>
<a href="https://github.com/Zoltraak57/lk21-cli/pulls"><img src="https://img.shields.io/badge/PRs-welcome-brightgreen.svg"></a>
<a href="#tier-1-linux-macos-android"><img src="https://img.shields.io/badge/os-linux-brightgreen"></a>
<a href="#tier-1-linux-macos-android"><img src="https://img.shields.io/badge/os-mac-brightgreen"></a>
<a href="#tier-1-linux-macos-android"><img src="https://img.shields.io/badge/os-android-yellow"></a>
<a href="https://github.com/Zoltraak57"><img src="https://img.shields.io/badge/Maintainer-Zoltraak57-blue.svg" alt="Maintainer"></a>
<a href="https://github.com/Zoltraak57/lk21-cli"><img src="https://img.shields.io/badge/Code-POSIX%20sh-blue.svg" alt="Code"></a>
<a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License MIT"></a>
 <img width="1280" height="640" alt="lk21-cli-logo" src="https://github.com/user-attachments/assets/252acecc-3afe-4041-94b8-85ffc9f012ad" />

<br>
</p>

<p align=center>
<b>English</b> · <a href="README.id.md">Bahasa Indonesia</a>
</p>

<p align=center>
Sibling of <a href="https://github.com/Zoltraak57/ani-id-cli">ani-id-cli</a> · Maintained by <a href="https://github.com/Zoltraak57">Zoltraak57</a>
</p>



https://github.com/user-attachments/assets/94866b5a-6800-48a7-bb3c-b833fd593f03



<h3 align="center">
A shell CLI to search, browse, and stream movies and series from <a href="https://lk21.de">lk21.de</a> in your terminal.
</h3>

<h1 align="center">
Preview
</h1>

```console
$ lk21-cli "batman"
 1) Batman: Knightfall - Part 1: Knightfall (2026) [8.2]
 2) The Batman Superman Movie: World's Finest (1997) [7.4]
 3) Batman: The Movie (1966) [6.5]
 ...
Select title: 1
Batman: Knightfall - Part 1: Knightfall (2026)
2026 [HD] [8.2] United States - Animation, Action, Adventure
Resolving stream...
Playing Batman: Knightfall - Part 1: Knightfall (2026)
```

Monochrome by design: white and bold only, no colours, no URLs in the picker.

## Table of Contents

- [Something broke](#something-broke)
- [Install](#install)
  - [Quick install](#quick-install)
  - [Tier 1: Linux, macOS, Android](#tier-1-linux-macos-android)
  - [From source](#from-source)
- [Uninstall](#uninstall)
- [Update](#update)
- [Dependencies](#dependencies)
- [Usage](#usage)
- [How it works](#how-it-works)
- [FAQ](#faq)
- [Maintainer](#maintainer)
- [Contributing](#contributing)
- [License](#license)
- [Disclaimer](#disclaimer)

## Something broke

If a video fails to play, run the command again. The site rotates its player
tokens, and a second request usually resolves.

To see the URL it picked:

```sh
lk21-cli --debug "avengers endgame"
```

If a non-default server fails, the client already falls back to `p2p`:

```sh
lk21-cli --server cast "avengers endgame"
```

If it still fails, make sure you are on the latest version:

```sh
git pull
```

Then open an [issue](https://github.com/Zoltraak57/lk21-cli/issues) with the
`--debug` output and the title that failed.

## Install

### Quick install

Linux, macOS, and Termux. The installer checks the dependencies and puts the
script in `~/.local/bin` (or `$PREFIX/bin` on Termux):

```sh
curl -fsSL https://raw.githubusercontent.com/Zoltraak57/lk21-cli/master/install.sh | sh
```

Pass options after `sh -s --`:

```sh
curl -fsSL https://raw.githubusercontent.com/Zoltraak57/lk21-cli/master/install.sh \
  | sh -s -- --prefix "$HOME/bin" --lang en
```

| Flag | Default | Description |
| --- | --- | --- |
| `--prefix DIR` | `~/.local/bin` | Install directory |
| `--lang en\|id` | locale | Installer language |
| `--yes` | off | Skip the confirmation |
| `--no-deps` | off | Skip dependency checks |
| `--interactive` | off | Ask for confirmation even when piped |
| `-h`, `--help` | | Help |

The Indonesian installer is `install.id.sh`:

```sh
curl -fsSL https://raw.githubusercontent.com/Zoltraak57/lk21-cli/master/install.id.sh | sh
```

### Tier 1: Linux, macOS, Android

*Supported and tested platforms.*

<details><summary><b>Linux</b></summary>

Install the dependencies with your package manager, for example on
Debian/Ubuntu:

```sh
sudo apt install curl fzf mpv yt-dlp
```

Then run the [Quick install](#quick-install) command.

Make sure `~/.local/bin` is on your `PATH`. Without root, this is enough:

```sh
install -Dm755 lk21-cli "$HOME/.local/bin/lk21-cli"
```

</details>

<details><summary><b>macOS</b></summary>

Install the dependencies with Homebrew:

```sh
brew install curl fzf mpv yt-dlp
```

Then run the [Quick install](#quick-install) command.

Make sure `~/.local/bin` is on your `PATH`.

</details>

<details><summary><b>Android (Termux)</b></summary>

Install Termux, then:

```sh
pkg up -y
pkg install curl fzf mpv yt-dlp termux-am git
```

Then run the [Quick install](#quick-install) command. On Termux the installer
detects `$PREFIX` and installs to `$PREFIX/bin`.

On Android 14, `termux-am` is required so the `am` command can launch other
apps.

#### Player

Use the **mpv** or **VLC** APK from the Play Store/F-Droid, not the `mpv`
package from the Termux repo. Termux cannot see APKs, so the automatic player
check is skipped and the CLI only prints a warning.

For mpv:

- Run `termux-setup-storage` and allow storage access.
- Open **MPV → Settings → Advanced → mpv.conf**, then add:

  ```txt
  include="/storage/emulated/0/mpv/mpv.config.mp4"
  ```

- Allow storage access (photos/videos on newer Android) for both Termux and mpv.

The CLI writes the referrer and User-Agent into that file before playing,
because mpv-android does not accept playback options through an intent.

VLC needs no extra config; select it with:

```sh
lk21-cli --vlc "avengers endgame"
```

</details>

### From source

Good for other distros or if you want the latest version. Install the
[dependencies](#dependencies) first.

```sh
git clone https://github.com/Zoltraak57/lk21-cli.git
cd lk21-cli
make install PREFIX="$HOME/.local"
```

Or copy the script manually:

```sh
install -Dm755 lk21-cli "$HOME/.local/bin/lk21-cli"
```

## Uninstall

<details>

- Installed with `make`:

  ```sh
  make uninstall PREFIX="$HOME/.local"
  ```

- Manual:

  ```sh
  rm -f ~/.local/bin/lk21-cli
  ```

- Termux:

  ```sh
  rm -f "$PREFIX/bin/lk21-cli"
  ```

Remove the watch history:

```sh
rm -rf ~/.local/state/lk21-cli
```

</details>

## Update

```sh
lk21-cli -U
```

`-U` downloads the newest script from the `master` branch, compares its
`version_number` with the running copy, and replaces the file only when the
remote version is newer. The download is checked for a valid shebang, the
`lk21-cli` header, and `sh -n` syntax before it is installed.

Set `LK21_UPDATE_URL` to point at another copy (used by the tests):

```sh
LK21_UPDATE_URL="file://$PWD/lk21-cli" lk21-cli -U
```

## Dependencies

- `curl`
- `sed`, `grep`, `awk`
- `fzf` (or `rofi`/`dmenu`; a numbered fallback menu is built in)
- `mpv` or `vlc`
- `yt-dlp` for downloads (falls back to `curl`)
- `termux-am` on Android

## Usage

```sh
lk21-cli "avengers endgame"
lk21-cli latest
lk21-cli popular -p 2
lk21-cli series
lk21-cli play avengers-endgame-2019
lk21-cli play queen-of-tears-2024 -s 1 -e 3
lk21-cli -c
lk21-cli --debug "batman"
```

Quotes around the title are stripped automatically, so `"Batman"` and `Batman`
both work. Queries are also trimmed of extra whitespace.

### Options

| Option | Description |
| --- | --- |
| `-p, --page <n>` | Result or browse page (default `1`) |
| `-s, --season <n>` | Season number for a series |
| `-e, --episode <n>` | Episode number for a series |
| `-S, --select-nth <n>` | Pick the n-th result without the menu |
| `--server <p2p\|cast\|hydrax>` | Player server (default `p2p`) |
| `--vlc` | Use `vlc` instead of `mpv` |
| `--player <name>` | Player command |
| `--download` | Download the stream instead of playing |
| `--debug` | Print the resolved `.m3u8` URL |
| `--no-detach` | Keep the player in the foreground |
| `-U, --update` | Update `lk21-cli` to the newest version |
| `-c, --continue` | Continue from history |
| `-h, --help` | Help |
| `-V, --version` | Version |

After an episode plays, the menu offers `next`, `replay`, `select`, and
`quit`.

### Commands

| Command | Description |
| --- | --- |
| `search <query>` | Search movies and series |
| `latest` | Newest movies |
| `popular` | Popular movies |
| `rating` | Top-rated movies |
| `series` | Newest series |
| `play <slug>` | Play a title directly from its slug |
| `continue` | Resume from history |

### Environment

| Variable | Default | Description |
| --- | --- | --- |
| `LK21_SITE` | `https://lk21.de` | Source domain |
| `LK21_SEARCH_BASE` | auto | Search API; discovered from the search page when empty |
| `LK21_SEARCH_REFERER` | `https://tv13.lk21official.cc/` | Referer required by the search API |
| `LK21_SERIES_SITE` | `https://dramamu.lk21.de` | Series site |
| `LK21_SERVER` | `p2p` | Player server: `p2p`, `cast`, `hydrax` |
| `LK21_PLAYER` | `mpv` then `vlc` | Player |
| `LK21_PLAYER_FLAGS` | empty | Extra player arguments |
| `LK21_MENU` | auto | `fzf`, `rofi`, `dmenu`, or `plain` |
| `LK21_STATE_DIR` | `~/.local/state/lk21-cli` | History folder |
| `LK21_DOWNLOAD_DIR` | `.` | Download folder |
| `LK21_CURL` | `curl` | curl binary |
| `LK21_MPV_CONFIG_DIR` | `/storage/emulated/0/mpv` | mpv-android config folder |
| `LK21_UPDATE_URL` | GitHub raw `master` | Script URL used by `-U` |

## How it works

1. Search uses the JSON endpoint advertised by the site (`data-search_url`).
2. Movie and series pages are plain server-rendered HTML.
3. Series episodes are embedded in a `#season-data` JSON block.
4. The player iframe points at `videonode.de/iframe3/<server>/<id>`.
5. `POST https://videonode.de/api.php` with `host` and `id` returns an embed URL.
6. `GET https://playcdn.de/verify/<slug>` returns the final `.m3u8`.
7. `mpv` or `vlc` receives the HLS URL with the right referrer and User-Agent.

The `p2p` server is the tested path. `cast` and `hydrax` use separate players;
when they cannot be resolved, the client falls back to `p2p`.

## FAQ

<details>

- **Why lk21.de and not Idlix?** Idlix playback is protected by Cloudflare
  Turnstile, so a terminal client cannot get a playback session. lk21.de serves
  a plain player and a verifiable HLS URL.
- **Can I watch series?** Yes. Search results marked `[S1 E16]` open a season
  and episode picker.
- **Can I use VLC?** Yes: `--vlc` or `LK21_PLAYER=vlc`.
- **How do I download?** Use `--download`; files land in the working directory.
- **Change the download folder?** Set `LK21_DOWNLOAD_DIR`.
- **Resume from the last episode?** `-c`.
- **Where is the history stored?** `~/.local/state/lk21-cli/history`.
- **Subtitles?** The source streams already include Indonesian subtitles.
  Toggle them in the player (mpv: press `v`).
- **Why does playback fail on Termux?** Use the mpv/VLC APK, see
  [Android (Termux)](#tier-1-linux-macos-android).
- **A server is broken?** Leave it out; `p2p` is the default and `cast`/`hydrax`
  fall back to it automatically.

**Note:** every feature is listed in `lk21-cli --help`.

</details>

## Maintainer

`lk21-cli` is built and maintained by
**[Zoltraak57]

- GitHub: [@Zoltraak57](https://github.com/Zoltraak57)
- Issues: [github.com/Zoltraak57/lk21-cli/issues](https://github.com/Zoltraak57/lk21-cli/issues)

## Contributing

Pull requests are welcome. For bugs or feature requests, open an
[issue](https://github.com/Zoltraak57/lk21-cli/issues).

Before sending a PR, run the tests:

```sh
sh tests/run.sh
```

The tests never touch the network; every parser is tested against HTML and JSON
fixtures in `tests/fixtures`.

## License

MIT. See [LICENSE](LICENSE).

## Disclaimer

This project is only a client tool. No video is hosted here. All content comes
from lk21.de and third parties; use it responsibly and follow the laws that
apply in your region.
