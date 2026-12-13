# Parkir Sopan — Mockup & Alur Aplikasi (Flutter)

Versi Flutter dari game `parkir-sopan.html`: kau juru parkir di depan warung,
motor yang parkir asal ditandai `!` dan harus digeser/diputar sampai masuk kotak
parkir sebelum kepuasan warga habis.

Tahap sekarang: **mockup UI + alur layar + mekanik dasar**. Motor datang sendiri
tiap beberapa detik, tiap level punya batas waktu, dan ada satu level spesial
(kampus Fasilkom TI USU) dengan jalur masuk dan jalur keluar. Suara 8-bit belum.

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
| `lib/models/campus_level.dart` | Peta kampus level spesial: jalur hijau (masuk), jalur merah (keluar), jalur salah, `CampusBike` |
| `lib/widgets/pixel_ui.dart` | `PixelFrame`, `PixelButton`, `PixelChip`, `PixelHeader`, `ScreenFrame`, latar titik |
| `lib/widgets/parking_lot_canvas.dart` | `CustomPainter` lapangan: warung, trotoar, kotak parkir, motor, pejalan kaki, tanda `!` |
| `lib/widgets/campus_map_canvas.dart` | `CustomPainter` denah kampus: gedung, Jl. Alumni, Jl. Universitas, dua jalur, motor bergerak |
| `lib/screens/menu_screen.dart` | Menu utama |
| `lib/screens/how_to_play_screen.dart` | Cara main |
| `lib/screens/day_select_screen.dart` | Pilih hari (1–3) |
| `lib/screens/game_screen.dart` | Layar bermain warung: spawn otomatis, timer, meter warga |
| `lib/screens/special_level_screen.dart` | Level spesial kampus: motor salah jalur, diklik untuk putar balik |
| `lib/screens/result_screen.dart` | Hasil menang / kalah (bisa dipakai ulang untuk level spesial) |
| `lib/screens/flow_screen.dart` | Peta alur, tiap kartu membuka mockup layarnya |

## Alur layar

```mermaid
flowchart TD
    A[Menu utama] -->|MULAI| C[Pilih hari]
    A -->|LEVEL SPESIAL| S[Bermain kampus Fasilkom]
    A -->|CARA MAIN| B[Cara main]
    A -->|ALUR APLIKASI| G[Peta alur]
    B -->|MENGERTI| A
    C -->|MAIN hari 1-3| D[Bermain warung]
    C -->|MAIN level spesial| S
    D -->|Waktu habis / semua rapi| E[Hasil: menang]
    D -->|Mood habis| F[Hasil: kalah]
    S -->|Waktu habis / semua motor lewat| E
    S -->|Kepatuhan < 50| F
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
tombol **MULAI / LEVEL SPESIAL / CARA MAIN / ALUR APLIKASI**, toggle suara di
kanan atas. Tombol LEVEL SPESIAL langsung membuka level kampus Fasilkom.

### 2. Cara main
Enam aturan: ketuk motor, geser pakai panah, putar kalau melintang, jaga meter
warga, kotak hijau = rapi, dan jalur masuk/keluar di level spesial. Ada legenda
warna hijau/merah.

### 3. Pilih hari
Kartu **Level spesial** (kampus Fasilkom, jalur hijau/merah) di paling atas,
lalu tiga kartu hari dari `kDays`:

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

Motor datang sendiri: satu motor tiap `gap` detik (4.5 / 3.8 / 3.2 s) sampai
jumlah hari penuh. Motor masuk dari gerbang bawah lalu naik ke tempatnya.
Batas waktu tiap hari = `motor × gap + 14` detik dan tampil sebagai `SISA m:ss`.

Interaksi: ketuk motor untuk memilih (kotak hijau kalau sudah rapi, merah kalau
belum), geser dengan panah, putar dengan tombol Putar. Motor yang baru jadi rapi
menambah `Motor dirapikan` dan meter +4. Meter turun 1 poin per detik selama
masih ada motor berantakan. Hari selesai sendiri kalau waktu habis, meter habis,
atau semua motor sudah rapi.

### 4b. Level spesial: kampus Fasilkom TI USU
Peta denah kampus (Jl. Alumni di atas, Jl. Universitas di kanan) dengan dua
jalur satu arah:

- **Jalur hijau = masuk**, dari gerbang depan menyusuri koridor gedung ke parkir
di belakang.
- **Jalur merah = keluar**, dari parkir memutar ke sisi luar lalu kembali ke gerbang.

Semua jalur ada di dalam kampus; tidak ada yang melebar ke Jl. Alumni. Denah
mengikuti gambar acuan: Jl. Alumni di atas, Jl. Universitas di kanan, lapangan
di kiri, parkir di belakang gedung Direktorat.

Sebagian motor (50%) lewat jalur yang salah: masuk lewat jalur keluar, atau
keluar lewat jalur masuk. Motor itu ditandai `!`. Ketuk motornya → pesan
`Salah jalur pak! Putar balik, masuk lewat jalur hijau.` (atau `...keluar lewat
jalur merah.`), motor pindah ke jalur yang benar dan lanjut dari gerbang.

Motor yang lolos tanpa diklik mengurangi kepatuhan 12 poin. Level berakhir
setelah 62 detik atau 14 motor selesai. Statistik: `Diputar balik`, `Lolos salah
jalur`, dan `Motor` yang sudah datang.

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

## Yang belum dikerjakan (langkah berikutnya)

1. Suara 8-bit (`beep`) dan animasi pejalan kaki.
2. Progresi hari otomatis + skor bintang tersimpan.
3. Peta kampus: jalur salah yang lebih beragam (mis. lewat trotoar) dan
   penanda arah panah di aspal.
4. Ganti state lokal (`setState`) dengan `ChangeNotifier`/Riverpod, dan
   `MockBike` dengan model game asli.
5. Ekspor ulang mockup Figma (`bun tool/figma_mockups.mjs`) supaya memuat
   level spesial.
