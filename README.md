# Neon Snake

Ular buah arcade bertema neon: makan buah sebanyak mungkin, ular makin panjang dan makin cepat - jangan tabrak dinding atau badan sendiri. Dibuat dengan Godot 4.7, target HTML5 supaya bisa langsung dimainkan di HP lewat browser.

![Gameplay](docs/screenshot-gameplay.png)

## Fitur

- Grid 14x20 di papan neon dengan bingkai glow.
- 8 jenis buah (aset CC0) dengan animasi denyut.
- Ular bergradasi neon (kepala cyan -> ekor ungu) lengkap dengan mata.
- Kecepatan naik setiap buah dimakan.
- Skor + skor terbaik tersimpan (`user://neon_snake.cfg`).
- Kontrol swipe (HP) dan tombol panah / WASD (desktop).
- Efek juice: partikel makan buah, popup skor, screen shake saat kalah.
- Layar judul, layar game over, banner NEW BEST.
- SFX & musik prosedural (tanpa file audio), bisa dimute (tersimpan).
- Mode demo (`--demo`) dengan bot pencari jalur BFS untuk uji otomatis.
- Layout vertikal 480x800, portrait.

## Kontrol

| Aksi | Kontrol |
| --- | --- |
| Belok | Swipe layar / panah / WASD |
| Mulai / ulangi | Tap layar atau `Space` |
| Mute | Ikon speaker atau `M` |

## Menjalankan

1. Buka Godot 4.7, pilih **Import**, lalu pilih `neon-snake/project.godot`.
2. Tekan **F5**.

### Mode demo (opsional)

```powershell
godot --path neon-snake -- --demo   # bot bermain otomatis
```

## Struktur Proyek

```
neon-snake/
├─ project.godot
├─ icon.svg
├─ scenes/main.tscn
├─ assets/fruits/      # ikon buah CC0 (lihat Kredit)
└─ scripts/
   ├─ main.gd           # grid, ular, input, bot demo, rendering
   ├─ hud.gd            # skor, best, layar judul, game over
   └─ sfx.gd            # SFX & musik prosedural
```

## Kredit Aset

- **Pixel fruit pack** - ikon buah, lisensi **CC0**, dari OpenGameArt.
- Detail sumber ada di `assets/fruits/LICENSE.txt`.
- Ular, papan, HUD, dan efek digambar lewat kode dengan palet neon.
- SFX disintesis prosedural; font memakai bawaan Godot.

## Build Web (HTML5)

Export template Godot 4.7.2 harus terpasang (`%APPDATA%\Godot\export_templates\4.7.2.stable\`). Lalu:

1. Di editor: **Project > Export > Web**, export ke folder `build/web`.
2. Zip **isi** folder `build/web`, upload ke itch.io sebagai *Kind of project: HTML* dengan embed `480 x 800`.

Atau lewat CLI:

```powershell
godot --headless --path neon-snake --export-release "Web" "build/web/index.html"
```
