# Parkir Sopan — Mockup & Alur Aplikasi (Flutter)

Versi Flutter dari game `parkir-sopan.html`: kau juru parkir di depan warung,
motor yang parkir asal ditandai `!` dan harus digeser/diputar sampai masuk kotak
parkir sebelum kepuasan warga habis.

Tahap sekarang: **mockup UI + alur layar**. Tampilan, warna, sprite, dan aturan
parkir sudah dipindahkan ke Flutter; mekanik permainan berjalan (spawn otomatis,
timer kepuasan, suara) belum.

## Menjalankan

```bash
flutter pub get
flutter run            # HP/emulator
flutter run -d chrome  # browser
```

Font Pixelify Sans sudah dibundel di `assets/fonts`, tidak butuh internet.

## Struktur file

| File | Isi |
| --- | --- |
| `lib/main.dart` | Entry point + tema aplikasi |
| `lib/theme.dart` | Palet warna & helper teks (`pixelText`) dari HTML asli |
| `lib/app_state.dart` | Preferensi suara (mock) |
| `lib/models/mock_data.dart` | `DayConfig`, `MockBike`, data contoh per hari, `LotRules` (aturan parkir) |
| `lib/widgets/pixel_ui.dart` | `PixelFrame`, `PixelButton`, `PixelChip`, `PixelHeader`, `ScreenFrame`, latar titik |
| `lib/widgets/parking_lot_canvas.dart` | `CustomPainter` lapangan: warung, trotoar, kotak parkir, motor, pejalan kaki, tanda `!` |
| `lib/screens/menu_screen.dart` | Menu utama |
| `lib/screens/how_to_play_screen.dart` | Cara main |
| `lib/screens/day_select_screen.dart` | Pilih hari (1–3) |
| `lib/screens/game_screen.dart` | Layar bermain (mockup interaktif) |
| `lib/screens/result_screen.dart` | Hasil menang / kalah |
| `lib/screens/flow_screen.dart` | Peta alur, tiap kartu membuka mockup layarnya |

## Alur layar

```mermaid
flowchart TD
    A[Menu utama] -->|MULAI| C[Pilih hari]
    A -->|CARA MAIN| B[Cara main]
    A -->|ALUR APLIKASI| G[Peta alur]
    B -->|MENGERTI| A
    C -->|MAIN| D[Bermain]
    D -->|Selesai, mood >= 50| E[Hasil: menang]
    D -->|Selesai, mood < 50| F[Hasil: kalah]
    E -->|Lanjut hari| D
    E -->|Hari 3 selesai| A
    F -->|Coba lagi| D
    E -.->|KE MENU| A
    F -.->|KE MENU| A
```

Di versi HTML, hari berjalan otomatis (Hari 1 → 2 → 3). Layar **Pilih hari**
hanya ada di mockup supaya tiap tingkat kesulitan bisa dicoba langsung.

## Alur satu hari (state)

```mermaid
stateDiagram-v2
    [*] --> Menunggu: hari dimulai
    Menunggu --> Memilih: ketuk motor
    Memilih --> Menggeser: panah
    Memilih --> Memutar: Putar
    Menggeser --> Memilih: posisi baru
    Memutar --> Memilih: orientasi baru
    Memilih --> Menunggu: Selesai / ketuk area kosong
    Menunggu --> Selesai: semua motor rapi
    Menunggu --> Gagal: kepuasan warga habis
    Selesai --> [*]
    Gagal --> [*]
```

Kondisi menang di HTML: semua motor yang datang sudah legal, lalu bintang 1–3
berdasarkan sisa kepuasan warga (`>= 80` = 3, `>= 50` = 2, sisanya 1).

## Layar

### 1. Menu utama
Judul pixel `PARKIR SOPAN`, kartu ringkasan warung dengan potongan lapangan,
tombol **MULAI / CARA MAIN / ALUR APLIKASI**, toggle suara di kanan atas.

### 2. Cara main
Lima aturan: ketuk motor, geser pakai panah, putar kalau melintang, jaga meter
warga, kotak hijau = rapi. Ada legenda warna hijau/merah.

### 3. Pilih hari (khusus mockup)
Tiga kartu dari `kDays`:

| Hari | Motor | Jeda datang | Peluang parkir asal |
| --- | --- | --- | --- |
| 1 · Santai | 7 | 4.5 s | 55% |
| 2 · Rame | 11 | 3.8 s | 60% |
| 3 · Padat | 15 | 3.2 s | 65% |

### 4. Bermain
- HUD: tombol kembali, `HARI n`, `Datang x/y`, toggle suara.
- Meter kepuasan warga (hijau > 50%, merah di bawahnya).
- Pesan status dua–tiga baris (alasan motor belum rapi).
- Lapangan 160×224 px diskalakan, border hitam + bayangan keras.
- Pad: `Putar` `▲` `Selesai` / `◀` `▼` `▶`.

Interaksi yang sudah jalan di mockup: ketuk motor untuk memilih (kotak hijau
kalau sudah rapi, merah kalau belum), geser dengan panah, putar dengan tombol
Putar. Motor yang baru jadi rapi menambah `Motor dirapikan` dan meter +4.

### 5. Hasil
Latar lapangan diredupkan, kartu hasil berisi bintang, judul
`PARKIRAN RAPI!` / `WARGA MARAH`, statistik (kepuasan, motor dirapikan, hari),
lalu tombol `LANJUT HARI n` / `MAIN LAGI DARI AWAL` / `COBA LAGI` dan `KE MENU`.

### 6. Peta alur
Enam simpul bernomor (`1` menu, `2` cara main, `3` pilih hari, `4` bermain,
`5a/5b` hasil, `6` hari berikutnya). Tiap kartu membuka mockup layarnya, jadi
semua kondisi bisa dilihat tanpa memainkan game.

## Aturan parkir (`LotRules`)

Port langsung dari fungsi `legal`, `cells`, `inside`, `free`, dan `why` di HTML:

- Petak 16 px, lapangan 10 × 14 petak.
- Baris parkir: `y = 3, 7, 9`; motor harus tegak (`vertical`) dan `x >= 1`.
- Sel `(4,3)`, `(5,3)`, `(4,4)`, `(5,4)` adalah pintu warung → tidak boleh.
- Motor melintang memakai 2 petak horizontal, tegak 2 petak vertikal.
- Alasan penolakan berurutan: menutup trotoar (`y = 2`) → menutup pintu →
  menghalangi jalur keluar (`x = 0`, `y = 5/6`, `y >= 11`) → melintang →
  belum pas di kotak.

## Yang masih mockup (langkah berikutnya)

1. Spawn otomatis sesuai `gap`/`badRate`, plus jalur masuk motor dari bawah.
2. Timer kepuasan warga turun saat ada motor tidak legal; `bad` setelah 6 detik.
3. Deteksi selesai/gagal otomatis, bukan lewat tombol `Selesai`.
4. Suara 8-bit (`beep`) dan animasi pejalan kaki, motor berkedip `!`.
5. Progresi hari otomatis + skor bintang tersimpan.
6. Ganti `MockBike` dengan model game asli dan state management (mis.
   `ChangeNotifier`/Riverpod) saat mekanik mulai diimplementasikan.
