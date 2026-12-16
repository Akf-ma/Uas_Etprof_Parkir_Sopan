# Mockup untuk Figma

Kode Flutter tidak bisa diimpor langsung ke Figma. Karena itu tiap layar mockup
diekstrak menjadi **SVG**, dan SVG bisa di-drag ke Figma sebagai **layer vektor +
teks yang bisa diedit** (bukan gambar mati).

## Isi folder

| File | Layar | Ukuran |
|---|---|---|
| `01-menu.svg` | Menu utama | 390 × 844 |
| `02-cara-main.svg` | Cara main (5 aturan + legenda warna) | 390 × 844 |
| `03-pilih-hari.svg` | Pilih hari (3 tingkat) | 390 × 844 |
| `08-level-spesial.svg` | Level spesial: denah kampus Fasilkom TI USU — Jl. Alumni (atas), Jl. Universitas (kanan), gerbang masuk/keluar sama, jalur hijau (masuk) & merah (keluar), parkir P di kiri | 390 × 844 |
| `04-bermain.svg` | Bermain (HUD, meter warga, lapangan, pad) | 390 × 844 |
| `05-hasil-menang.svg` | Hasil menang (3 bintang) | 390 × 844 |
| `06-hasil-kalah.svg` | Hasil kalah (warga marah) | 390 × 844 |
| `07-alur-aplikasi.svg` | Peta alur aplikasi | 390 × 844 |
| `semua-layar.svg` | Semua layar berjajar + judul | 3660 × 1010 |

## Cara impor ke Figma

1. Buka file Figma baru (atau frame kosong di file yang sudah ada).
2. Tarik (`drag & drop`) file `.svg` dari folder ini ke canvas Figma — satu per satu,
   atau langsung `semua-layar.svg` untuk melihat semuanya sekaligus.
   Bisa juga lewat menu **Figma → File → Place image** dan pilih SVG-nya.
3. Setiap layar masuk sebagai satu frame berisi layer: kotak (frame, tombol, chip),
   teks, dan grup lapangan. Semuanya bisa dipindah, diwarnai ulang, atau diganti teksnya.

## Font

Semua teks memakai `Pixelify Sans` — font Google yang tersedia di daftar font Figma.
Kalau teks tampil dengan font lain:

1. Klik teksnya → panel kanan → **Text → Font** → cari `Pixelify Sans`.
2. Untuk hasil paling mirip, pasang dulu 4 weight-nya (Regular, Medium, SemiBold, Bold)
   dari Google Fonts: <https://fonts.google.com/specimen/Pixelify+Sans>
   (file TTF-nya juga sudah ada di `assets/fonts/` pada proyek ini).

## Warna

| Nama | Hex | Dipakai untuk |
|---|---|---|
| Latar | `#1B1C2B` | background layar |
| Panel | `#2D2F47` | kartu, tombol sekunder |
| Panel alt | `#3A3D59` | chip, kotak nomor |
| Aksen | `#FFCC33` | tombol utama, judul, marka |
| Teks | `#F4F1DE` | teks utama |
| Muted | `#9A9CB8` | teks keterangan |
| Baik | `#52D273` | meter aman, bintang, status rapi |
| Buruk | `#FF5A4F` | tanda `!`, meter kritis, kalah |
| Hitam | `#000000` | garis tepi & bayangan keras |

## Batasan

- Ini **gambar statis per layar**, bukan komponen Figma dengan Auto Layout atau
  komponen interaktif. Kalau mau alur klik di Figma, hubungkan frame-nya dengan
  fitur **Prototype** (mis. tombol MULAI → frame Pilih Hari).
- Teks sudah terpotong per baris (satu layer per baris) supaya posisinya sama
  dengan Flutter; menggabungkannya jadi satu paragraf harus manual.
- Lapangan parkir dan peta kampus tersusun dari ratusan kotak kecil (pixel-art)
  dalam satu grup — jangan di-ungroup kecuali memang mau mengedit per pixel.
  Jalur hijau/merah di peta memakai `<path>`, jadi masih bisa diubah titiknya.
- Titik-titik latar memakai pola SVG; kalau Figma tidak membacanya, latar tetap
  berwarna `#1B1C2B` tanpa titik.

## Membuat ulang

Kalau mockup Flutter diubah, jalankan lagi generatornya:

```bash
node tool/figma_mockups.mjs
```

Generator membaca warna/teks/ukuran yang sama seperti `lib/`, jadi SVG akan
selalu mengikuti versi terbaru dari layar-layarnya. Aset audio 8-bit dibuat
ulang dengan `node tool/generate_audio.mjs` ke folder `assets/audio/`.
