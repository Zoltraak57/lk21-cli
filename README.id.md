# lk21-cli

Cari, jelajahi, dan tonton film atau series dari [lk21.de](https://lk21.de) langsung di terminal.

`lk21-cli` adalah skrip POSIX `sh` kecil. Skrip ini mengambil link HLS asli lalu menyerahkannya ke `mpv` atau `vlc`, jadi tidak perlu browser, tidak ada iklan, dan tidak ada pop-up.

```
$ lk21-cli "queen of tears"
 1) Queen of Tears (2024) - Series (2024) [Series S1 E16] [9.1]
 2) Queen of Divorce (2024) - Series (2024) [Series S1 E12] [8.9]
 ...
```

## Kenapa lk21.de?

Target awalnya adalah Idlix (`z3.idlixku.com`). Katalognya bisa dibaca lewat API, tetapi pemutarnya dilindungi Cloudflare Turnstile: player meminta token captcha sebelum memberi sesi, sehingga klien terminal tidak bisa mengambil URL video. lk21.de memakai player HTML biasa dan URL HLS yang bisa diverifikasi, jadi pemutaran penuh dari terminal bisa dilakukan.

Proyek ini tidak berafiliasi dengan lk21, Idlix, atau penyedia konten mana pun.

## Fitur

- Cari film dan series dari terminal.
- Jelajahi film terbaru, terpopuler, rating tertinggi, dan series terbaru.
- Pilih season dan episode untuk series.
- Putar langsung dengan `mpv`, `vlc`, atau intent Android di Termux.
- Lanjutkan dari riwayat (`-c`).
- Unduh opsional dengan `yt-dlp` (atau `curl`).
- Tetap jalan tanpa `fzf`: ada menu angka bawaan.
- Tampilan monokrom. Tanpa warna ramai, tanpa URL di menu pilihan.

## Kebutuhan

Wajib:

- `curl`
- `mpv` atau `vlc`

Disarankan:

- `fzf` untuk menu fuzzy
- `yt-dlp` untuk `--download`

Menu alternatif: `rofi`, `dmenu`.

### Termux

```sh
pkg install curl fzf mpv
```

Di Android 14, pasang `termux-am` kalau player tidak terbuka:

```sh
pkg install termux-am
```

## Pasang

```sh
git clone https://github.com/Zoltraak57/lk21-cli.git
cd lk21-cli
make install
```

Prefix bawaan `/usr/local`. Untuk memasang ke folder rumah tanpa root:

```sh
make install PREFIX="$HOME/.local"
```

Atau salin manual:

```sh
install -m 755 lk21-cli "$HOME/.local/bin/lk21-cli"
```

## Pemakaian

```sh
lk21-cli                          # tanya kata kunci
lk21-cli "avengers endgame"       # cari lalu pilih
lk21-cli search batman -p 2       # hasil pencarian halaman 2
lk21-cli latest                   # film terbaru
lk21-cli popular                  # film populer
lk21-cli rating                   # rating tertinggi
lk21-cli series                   # series terbaru
lk21-cli play avengers-endgame-2019
lk21-cli play queen-of-tears-2024 -s 1 -e 3
lk21-cli -c                       # lanjutkan dari riwayat
```

### Opsi

| Opsi | Keterangan |
| --- | --- |
| `-p, --page N` | Halaman hasil atau jelajah (bawaan: `1`) |
| `-s, --season N` | Nomor season untuk series |
| `-e, --episode N` | Nomor episode untuk series |
| `-S, --select-nth N` | Pilih hasil ke-N tanpa menu |
| `--server NAME` | Server player: `p2p` (bawaan), `cast`, `hydrax` |
| `--vlc` | Pakai VLC, bukan mpv |
| `--player NAME` | Perintah player (`mpv`, `vlc`, ...) |
| `--download` | Unduh stream, bukan memutar |
| `--debug` | Cetak URL `.m3u8` hasil resolve saja |
| `--no-detach` | Jalankan player di depan (tidak di background) |
| `-c, --continue` | Lanjutkan dari riwayat |
| `-h, --help` | Bantuan |
| `-V, --version` | Versi |

### Variabel lingkungan

| Variabel | Bawaan | Keterangan |
| --- | --- | --- |
| `LK21_SITE` | `https://lk21.de` | Situs utama |
| `LK21_SEARCH_BASE` | otomatis | Basis API pencarian; dideteksi dari halaman search kalau kosong |
| `LK21_SEARCH_REFERER` | `https://tv13.lk21official.cc/` | Referer yang diminta API pencarian |
| `LK21_SERIES_SITE` | `https://dramamu.lk21.de` | Situs series |
| `LK21_SERVER` | `p2p` | Server player: `p2p`, `cast`, `hydrax` |
| `LK21_PLAYER` | otomatis | Perintah player |
| `LK21_PLAYER_FLAGS` | kosong | Flag tambahan untuk player |
| `LK21_MENU` | otomatis | `fzf`, `rofi`, `dmenu`, atau `plain` |
| `LK21_STATE_DIR` | `$XDG_STATE_HOME/lk21-cli` | Folder riwayat |
| `LK21_DOWNLOAD_DIR` | `.` | Folder unduhan |
| `LK21_MPV_CONFIG_DIR` | `/storage/emulated/0/mpv` | Folder config mpv-android |

## Cara kerjanya

1. Pencarian memakai endpoint JSON yang diumumkan situs (`data-search_url`).
2. Halaman film dan series adalah HTML biasa dari server.
3. Daftar episode series tertanam di blok JSON `#season-data`.
4. Iframe player mengarah ke `videonode.de/iframe3/<server>/<id>`.
5. `POST https://videonode.de/api.php` dengan `host` dan `id` mengembalikan URL embed.
6. `GET https://playcdn.de/verify/<slug>` mengembalikan `.m3u8` final.
7. `mpv` atau `vlc` menerima URL HLS dengan referer dan user agent yang benar.

Server `p2p` adalah jalur yang paling teruji. `cast` dan `hydrax` memakai player berbeda; kalau gagal di-resolve, klien otomatis kembali ke `p2p`.

## Riwayat

Riwayat disimpan di:

```
${XDG_STATE_HOME:-$HOME/.local/state}/lk21-cli/history
```

Setiap baris mencatat tipe, slug, judul, season, dan episode. `lk21-cli -c` menampilkan 20 entri terakhir.

## Tes

```sh
sh tests/run.sh
```

Semua tes berjalan offline dengan fixture. Cakupannya: JSON pencarian, HTML detail, JSON episode, iframe player, JSON embed/verify, daftar jelajah, riwayat, dan format menu.

## Catatan

`lk21-cli` hanya mengambil link yang sudah dipublikasikan situs. Proyek ini tidak menyimpan atau mengunggah video apa pun. Semua konten milik pemiliknya masing-masing. Pakai hanya di wilayah yang memang legal untuk mengakses konten tersebut.
