# 🚆 Zayn Town (Godot 4 3D)

[![Build Zayn Town (Godot 4.3)](https://github.com/nurzenzayn-bot/Zayn-Town/actions/workflows/godot-ci.yml/badge.svg)](https://github.com/nurzenzayn-bot/Zayn-Town/actions/workflows/godot-ci.yml)

**Zayn Town** adalah game simulasi kota stasiun 3D berbasis **Godot 4 (4.3+)** yang ringan dan berjalan mulus di PC maupun Android (`GL Compatibility`). Game ini memuat cetak biru kota JSON (`moyori-godot4-v1.json`) dan merendernya menjadi kota 3D lengkap dengan sungai, jembatan, jalan aspal, rel utama/cabang, bangunan bertingkat, kamera orbital/sentuh, kereta 3 gerbong otomatis, serta **fitur In-App Update langsung dari GitHub**.

---

## ✨ Fitur Utama

- **Kota Stasiun 3D Otomatis**: Membaca file JSON cetak biru kota dan membangun tanah, sungai, jalan, jembatan, rel kereta, pohon, stasiun, dan bangunan beserta level upgrade-nya.
- **Kereta 3 Gerbong (KRL / JP)**: Kereta berjalan bolak-balik di jalur utama dan berhenti otomatis di stasiun.
- **Kontrol Kamera Fleksibel**: Mendukung mouse & keyboard (`WASD` / panah, `Q`/`E`, scroll zoom, klik kanan orbit) di PC serta sentuh & pinch-to-zoom di Android.
- **Mode Tur Kereta & Mode Malam**: Ikuti perjalanan kereta secara langsung dan ubah suasana pencahayaan siang/malam.
- **In-App Update dari GitHub**: Mengecek commit terbaru di `nurzenzayn-bot/Zayn-Town` (branch `main`), menampilkan pesan commit & progress unduhan real-time, mengunduh dan mengekstrak paket ZIP commit terbaru langsung di dalam game, serta memuat ulang data kota otomatis.
- **Dukungan Aset 3D Kustom (`.glb` / `.tscn`)**: Ganti kotak prosedural dengan model 3D buatan sendiri melalui `CUSTOM_SCENES` di `scripts/CityLoader.gd`.

---

## 🚀 Cara Membuka & Menjalankan di Godot 4

1. Clone atau download repository ini:
   ```bash
   git clone https://github.com/nurzenzayn-bot/Zayn-Town.git
   ```
2. Buka **Godot 4.3+** (atau versi 4.x terbaru) → klik **Import** → pilih `project.godot`.
3. Tekan **F5 / Play** — kota contoh (`data/sample_city_godot4.json`) akan langsung tampil dalam 3D.

---

## 🔄 Fitur In-App Update (GitHub)

Setiap kali ada commit baru yang di-push ke branch `main` di repository ini:

1. Saat game dijalankan, **`GitHubUpdater`** otomatis mengecek commit terbaru melalui GitHub REST API (`https://api.github.com/repos/nurzenzayn-bot/Zayn-Town/commits/main`) di latar belakang.
2. Jika ada commit baru, tombol di pojok kanan atas berubah menjadi **`Update Baru!`**.
3. Klik tombol **`Cek Update` / `Update Baru!`** untuk membuka panel **Update Zayn Town (GitHub)**:
   - Melihat perbandingan SHA commit lokal vs commit terbaru, pesan commit, author, dan tanggal.
   - Klik **`Download Update`** untuk mengunduh arsip ZIP commit terbaru dengan indikator progress langsung di dalam game.
   - Paket ZIP disimpan di `user://updates/zayn-town-<sha>.zip` dan otomatis diekstrak ke `user://updates/latest/`.
   - Data kota default (`data/sample_city_godot4.json`) otomatis dimuat ulang jika tersedia di dalam update.
   - Saat dijalankan melalui **Godot Editor**, tersedia tombol **`Terapkan ke Proyek`** untuk menyalin seluruh file hasil update langsung ke folder proyek lokal.

> **Catatan**: Repository target dan branch dikonfigurasi di file [`version.json`](version.json).

```json
{
  "name": "Zayn Town",
  "version": "1.0.0",
  "repository": "nurzenzayn-bot/Zayn-Town",
  "branch": "main"
}
```

---

## 🗺️ Cara Impor Kota JSON

1. Siapkan file cetak biru kota berformat `moyori-godot4-v1.json`.
2. Di dalam game, klik tombol **`Impor JSON`** di bar atas lalu pilih file `.json`.
3. Seluruh tata letak jalan, sungai, jembatan, rel, pohon, bangunan, dan kereta akan langsung diperbarui dalam 3D.

---

## 🎨 Cara Mengganti Model 3D Kustom (`.glb`)

1. Masukkan file `.glb` (misalnya dari Blender atau Asset Store) ke folder `models/` (contoh: `models/warteg.glb`).
2. Buka `scripts/CityLoader.gd` dan daftarkan ID bangunan di `CUSTOM_SCENES`:
   ```gdscript
   const CUSTOM_SCENES: Dictionary = {
       "warteg": "res://models/warteg.glb",
       "masjid": "res://models/masjid.glb",
   }
   ```
3. Renderer menggunakan **`gl_compatibility`** agar tetap ringan di PC maupun Android kelas menengah.

---

## 📁 Struktur Proyek

```text
Zayn-Town/
├── data/
│   └── sample_city_godot4.json   # Data kota contoh bawaan
├── models/
│   └── .gitkeep                  # Tempat menyimpan aset 3D kustom (.glb)
├── scenes/
│   └── Main.tscn                 # Scene utama, kamera, pencahayaan, HUD & modal update
├── scripts/
│   ├── CameraRig.gd              # Kamera orbital/sentuh (PC & Android)
│   ├── CityLoader.gd             # Generator kota 3D & pengontrol UI/updater
│   ├── GitHubUpdater.gd          # Modul in-app update berbasis commit GitHub
│   └── TrainController.gd        # Logika pergerakan kereta 3 gerbong
├── project.godot                 # Konfigurasi proyek Godot 4 (Zayn Town)
├── version.json                  # Metadata versi & repository GitHub updater
└── README.md
```

---

## 🎮 Kontrol

| Platform | Aksi | Kontrol |
| :--- | :--- | :--- |
| **PC** | Geser kamera (pan) | Drag kiri / `WASD` / tombol panah |
| **PC** | Putar kamera (orbit) | Drag kanan / drag tengah / `Q` & `E` |
| **PC** | Zoom | Scroll mouse |
| **Android** | Geser kamera (pan) | Geser 1 jari |
| **Android** | Zoom | Pinch 2 jari |

---

## ⚙️ Auto-Build APK / EXE (GitHub Actions)

Repository ini dilengkapi workflow [`.github/workflows/godot-ci.yml`](.github/workflows/godot-ci.yml) dan konfigurasi [`export_presets.cfg`](export_presets.cfg) yang otomatis berjalan setiap kali ada push ke branch `main`, tag `v*`, atau dijalankan manual lewat tab **Actions**.

Platform yang otomatis dibangun:
- **Android**: `ZaynTown-release.apk` (arm64-v8a, **release APK bertanda tangan** via GitHub Secrets, izin `INTERNET` aktif untuk fitur in-app update)
- **Windows Desktop**: `ZaynTown.exe` (x86_64, `embed_pck=true`)
- **Linux**: `ZaynTown.x86_64` (x86_64, `embed_pck=true`)

Hasil build otomatis tersedia sebagai **Actions Artifacts** serta dipublikasikan ke halaman **Releases** (`latest` untuk branch `main`, atau sesuai tag `v*`).
