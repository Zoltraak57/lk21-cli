<p align=center>
<br>
<a href="https://github.com/Zoltraak57/lk21-cli/pulls"><img src="https://img.shields.io/badge/PRs-welcome-brightgreen.svg"></a>
<a href="#tier-1-linux-macos-android"><img src="https://img.shields.io/badge/os-linux-brightgreen"></a>
<a href="#tier-1-linux-macos-android"><img src="https://img.shields.io/badge/os-mac-brightgreen"></a>
<a href="#tier-1-linux-macos-android"><img src="https://img.shields.io/badge/os-android-yellow"></a>
<a href="https://github.com/Zoltraak57"><img src="https://img.shields.io/badge/Maintainer-Zoltraak57-blue.svg" alt="Maintainer"></a>
<a href="https://github.com/Zoltraak57/lk21-cli"><img src="https://img.shields.io/badge/Code-POSIX%20sh-blue.svg" alt="Code"></a>
<a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License MIT"></a>
<br>
</p>

<p align=center>
<a href="README.md">English</a> · <b>Bahasa Indonesia</b>
</p>

<p align=center>
Saudara dari <a href="https://github.com/Zoltraak57/ani-id-cli">ani-id-cli</a> · Dirawat oleh <a href="https://github.com/Zoltraak57">Zoltraak57</a>
</p>

<h3 align="center">
CLI shell untuk mencari, menjelajahi, dan menonton film serta series dari <a href="https://lk21.de">lk21.de</a> langsung di terminal.
</h3>

<h1 align="center">
Pratinjau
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

Monokrom sejak awal: hanya putih dan tebal, tanpa warna ramai, tanpa URL di
menu pilihan.

## Daftar Isi

- [Kalau ada error](#kalau-ada-error)
- [Install](#install)
  - [Quick install](#quick-install)
  - [Tier 1: Linux, macOS, Android](#tier-1-linux-macos-android)
  - [Dari source](#dari-source)
- [Uninstall](#uninstall)
- [Update](#update)
- [Dependensi](#dependensi)
- [Penggunaan](#penggunaan)
- [Cara kerjanya](#cara-kerjanya)
- [FAQ](#faq)
- [Maintainer](#maintainer)
- [Kontribusi](#kontribusi)
- [Lisensi](#lisensi)
- [Disclaimer](#disclaimer)

## Kalau ada error

Kalau video gagal diputar, coba ulangi perintahnya. Situs merotasi token
player, dan permintaan kedua biasanya berhasil.

Untuk melihat URL yang dipilih:

```sh
lk21-cli --debug "avengers endgame"
```

Kalau server non-default gagal, klien sudah otomatis kembali ke `p2p`:

```sh
lk21-cli --server cast "avengers endgame"
```

Kalau masih bermasalah, pastikan sudah versi terbaru:

```sh
git pull
```

Lalu buka [issue](https://github.com/Zoltraak57/lk21-cli/issues) dengan output
`--debug` dan judul yang gagal.

## Install

### Quick install

Linux, macOS, dan Termux. Installer mengecek dependensi lalu memasang skrip
ke `~/.local/bin` (atau `$PREFIX/bin` di Termux):

```sh
curl -fsSL https://raw.githubusercontent.com/Zoltraak57/lk21-cli/master/install.sh | sh
```

Opsi ditulis setelah `sh -s --`:

```sh
curl -fsSL https://raw.githubusercontent.com/Zoltraak57/lk21-cli/master/install.sh \
  | sh -s -- --prefix "$HOME/bin" --lang id
```

| Opsi | Default | Keterangan |
| --- | --- | --- |
| `--prefix DIR` | `~/.local/bin` | Folder instalasi |
| `--lang en\|id` | locale | Bahasa installer |
| `--yes` | mati | Lewati konfirmasi |
| `--no-deps` | mati | Lewati pemeriksaan dependensi |
| `--interactive` | mati | Minta konfirmasi walau lewat pipe |
| `-h`, `--help` | | Bantuan |

Installer bahasa Indonesia ada di `install.id.sh`:

```sh
curl -fsSL https://raw.githubusercontent.com/Zoltraak57/lk21-cli/master/install.id.sh | sh
```

### Tier 1: Linux, macOS, Android

*Platform yang didukung dan diuji.*

<details><summary><b>Linux</b></summary>

Pasang dependensi lewat package manager, misalnya di Debian/Ubuntu:

```sh
sudo apt install curl fzf mpv yt-dlp
```

Lalu jalankan perintah [Quick install](#quick-install).

Pastikan `~/.local/bin` ada di `PATH`. Tanpa root, ini juga cukup:

```sh
install -Dm755 lk21-cli "$HOME/.local/bin/lk21-cli"
```

</details>

<details><summary><b>macOS</b></summary>

Pasang dependensi dengan Homebrew:

```sh
brew install curl fzf mpv yt-dlp
```

Lalu jalankan perintah [Quick install](#quick-install).

Pastikan `~/.local/bin` ada di `PATH`.

</details>

<details><summary><b>Android (Termux)</b></summary>

Pasang Termux, lalu:

```sh
pkg up -y
pkg install curl fzf mpv yt-dlp termux-am git
```

Lalu jalankan perintah [Quick install](#quick-install). Di Termux installer
mendeteksi `$PREFIX` dan memasang ke `$PREFIX/bin`.

Di Android 14, `termux-am` wajib supaya perintah `am` bisa membuka aplikasi
lain.

#### Player

Pakai APK **mpv** atau **VLC** dari Play Store/F-Droid, bukan paket `mpv` dari
repo Termux. Termux tidak bisa melihat APK, jadi pengecekan player otomatis
dilewati dan CLI hanya menampilkan peringatan.

Untuk mpv:

- Jalankan `termux-setup-storage` dan izinkan akses penyimpanan.
- Buka **MPV → Settings → Advanced → mpv.conf**, lalu tambahkan:

  ```txt
  include="/storage/emulated/0/mpv/mpv.config.mp4"
  ```

- Izinkan akses penyimpanan (foto/video di Android baru) untuk Termux dan mpv.

CLI menulis referrer dan User-Agent ke file itu sebelum memutar, karena
mpv-android tidak menerima opsi playback lewat intent.

VLC tidak perlu config tambahan; pilih dengan:

```sh
lk21-cli --vlc "avengers endgame"
```

</details>

### Dari source

Cocok untuk distro lain atau kalau ingin versi terbaru. Pasang dulu
[dependensi](#dependensi).

```sh
git clone https://github.com/Zoltraak57/lk21-cli.git
cd lk21-cli
make install PREFIX="$HOME/.local"
```

Atau salin skripnya manual:

```sh
install -Dm755 lk21-cli "$HOME/.local/bin/lk21-cli"
```

## Uninstall

<details>

- Dipasang dengan `make`:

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

Hapus riwayat tontonan:

```sh
rm -rf ~/.local/state/lk21-cli
```

</details>

## Update

```sh
lk21-cli -U
```

`-U` mengunduh skrip terbaru dari branch `master`, membandingkan
`version_number` dengan salinan yang sedang dipakai, lalu mengganti file hanya
kalau versi remote lebih baru. Hasil unduhan diperiksa shebang, header
`lk21-cli`, dan sintaks `sh -n` sebelum dipasang.

Set `LK21_UPDATE_URL` untuk menunjuk salinan lain (dipakai oleh tes):

```sh
LK21_UPDATE_URL="file://$PWD/lk21-cli" lk21-cli -U
```

## Dependensi

- `curl`
- `sed`, `grep`, `awk`
- `fzf` (atau `rofi`/`dmenu`; menu angka bawaan tetap tersedia)
- `mpv` atau `vlc`
- `yt-dlp` untuk unduhan (fallback ke `curl`)
- `termux-am` di Android

## Penggunaan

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

Tanda kutip di judul dibuang otomatis, jadi `"Batman"` dan `Batman` sama-sama
jalan. Spasi berlebih di query juga dirapikan.

### Opsi

| Opsi | Keterangan |
| --- | --- |
| `-p, --page <n>` | Halaman hasil atau jelajah (bawaan `1`) |
| `-s, --season <n>` | Nomor season untuk series |
| `-e, --episode <n>` | Nomor episode untuk series |
| `-S, --select-nth <n>` | Pilih hasil ke-n tanpa menu |
| `--server <p2p\|cast\|hydrax>` | Server player (bawaan `p2p`) |
| `--vlc` | Pakai `vlc`, bukan `mpv` |
| `--player <nama>` | Perintah player |
| `--download` | Unduh stream, bukan memutar |
| `--debug` | Cetak URL `.m3u8` hasil resolve |
| `--no-detach` | Jalankan player di depan (tidak di background) |
| `-U, --update` | Perbarui `lk21-cli` ke versi terbaru |
| `-c, --continue` | Lanjutkan dari riwayat |
| `-h, --help` | Bantuan |
| `-V, --version` | Versi |

Setelah episode diputar, menu menawarkan `next`, `replay`, `select`, dan
`quit`.

### Perintah

| Perintah | Keterangan |
| --- | --- |
| `search <query>` | Cari film dan series |
| `latest` | Film terbaru |
| `popular` | Film populer |
| `rating` | Film rating tertinggi |
| `series` | Series terbaru |
| `play <slug>` | Putar langsung dari slug |
| `continue` | Lanjutkan dari riwayat |

### Variabel lingkungan

| Variabel | Bawaan | Keterangan |
| --- | --- | --- |
| `LK21_SITE` | `https://lk21.de` | Domain sumber |
| `LK21_SEARCH_BASE` | otomatis | API pencarian; dideteksi dari halaman search kalau kosong |
| `LK21_SEARCH_REFERER` | `https://tv13.lk21official.cc/` | Referer yang diminta API pencarian |
| `LK21_SERIES_SITE` | `https://dramamu.lk21.de` | Situs series |
| `LK21_SERVER` | `p2p` | Server player: `p2p`, `cast`, `hydrax` |
| `LK21_PLAYER` | `mpv` lalu `vlc` | Player |
| `LK21_PLAYER_FLAGS` | kosong | Argumen tambahan untuk player |
| `LK21_MENU` | otomatis | `fzf`, `rofi`, `dmenu`, atau `plain` |
| `LK21_STATE_DIR` | `~/.local/state/lk21-cli` | Folder riwayat |
| `LK21_DOWNLOAD_DIR` | `.` | Folder unduhan |
| `LK21_CURL` | `curl` | Binary curl |
| `LK21_MPV_CONFIG_DIR` | `/storage/emulated/0/mpv` | Folder config mpv-android |
| `LK21_UPDATE_URL` | GitHub raw `master` | URL skrip untuk `-U` |

## Cara kerjanya

1. Pencarian memakai endpoint JSON yang diumumkan situs (`data-search_url`).
2. Halaman film dan series adalah HTML biasa dari server.
3. Daftar episode series tertanam di blok JSON `#season-data`.
4. Iframe player mengarah ke `videonode.de/iframe3/<server>/<id>`.
5. `POST https://videonode.de/api.php` dengan `host` dan `id` mengembalikan URL
   embed.
6. `GET https://playcdn.de/verify/<slug>` mengembalikan `.m3u8` final.
7. `mpv` atau `vlc` menerima URL HLS dengan referer dan User-Agent yang benar.

Server `p2p` adalah jalur yang paling teruji. `cast` dan `hydrax` memakai player
berbeda; kalau gagal di-resolve, klien otomatis kembali ke `p2p`.

## FAQ

<details>

- **Kenapa lk21.de, bukan Idlix?** Playback Idlix dilindungi Cloudflare
  Turnstile, jadi klien terminal tidak bisa mendapatkan sesi pemutaran. lk21.de
  memakai player HTML biasa dan URL HLS yang bisa diverifikasi.
- **Bisa nonton series?** Bisa. Hasil pencarian bertanda `[S1 E16]` membuka
  pemilih season dan episode.
- **Bisa pakai VLC?** Bisa: `--vlc` atau `LK21_PLAYER=vlc`.
- **Cara mengunduh?** Pakai `--download`; file masuk ke folder kerja.
- **Ganti folder unduhan?** Set `LK21_DOWNLOAD_DIR`.
- **Lanjut dari episode terakhir?** `-c`.
- **Riwayat disimpan di mana?** `~/.local/state/lk21-cli/history`.
- **Subtitle?** Stream dari sumber sudah berisi subtitle Indonesia. Aktifkan
  di player (mpv: tekan `v`).
- **Kenapa playback gagal di Termux?** Pakai APK mpv/VLC, lihat
  [Android (Termux)](#tier-1-linux-macos-android).
- **Satu server rusak?** Tinggalkan saja; `p2p` adalah bawaan dan
  `cast`/`hydrax` otomatis kembali ke `p2p`.

**Catatan:** semua fitur tercantum di `lk21-cli --help`.

</details>

## Maintainer

`lk21-cli` dibuat dan dirawat oleh
**[Zoltraak57](https://github.com/Zoltraak57)** (Zola Maulana).

- GitHub: [@Zoltraak57](https://github.com/Zoltraak57)
- Issue: [github.com/Zoltraak57/lk21-cli/issues](https://github.com/Zoltraak57/lk21-cli/issues)

## Kontribusi

Pull request sangat diterima. Untuk bug atau permintaan fitur, buka
[issue](https://github.com/Zoltraak57/lk21-cli/issues).

Sebelum mengirim PR, jalankan tes:

```sh
sh tests/run.sh
```

Semua tes berjalan offline; setiap parser diuji dengan fixture HTML dan JSON di
`tests/fixtures`.

## Lisensi

MIT. Lihat [LICENSE](LICENSE).

## Disclaimer

Proyek ini hanya alat klien. Tidak ada video yang di-hosting di sini. Semua
konten berasal dari lk21.de dan pihak ketiga; gunakan dengan tanggung jawab dan
patuhi hukum yang berlaku di wilayahmu.
