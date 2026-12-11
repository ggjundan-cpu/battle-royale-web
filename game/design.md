# Design: "City Legend" - Mini GTA 2D Top-Down

## Catatan Jujur
- Godot 4.3 mobile 2D, tanpa aset eksternal (semua digambar via kode).
- Tidak mungkin level "GTA 6 / dewa / 4K". Yang realistis: **top-down 2D open-world mini** dengan kota prosedural, mobil, NPC jalan, polisi, misi ambil/antar. Kualitas: game indie 2D solid.

## Fitur Modul
1. **Modul 1 (sekarang)**: World + kota prosedural (jalan grid, bangunan, trotoar) + player jalan (joystick sentuh) + kamera follow.
2. **Modul 2**: Mobil (masuk/keluar, fisika drift sederhana) + NPC pejalan + trafik mobil.
3. **Modul 3**: HUD (uang, HP, minimap) + wanted level + polisi mengejar.
4. **Modul 4**: Misi (ambil paket, antar ke titik), skor, save lokal.

## Visual
- Jalan abu gelap, garis kuning, trotoar terang, bangunan warna variatif dengan jendela (rect), mobil kotak dengan jendela + lampu, player lingkaran dengan tubuh/tangan.
- Malam hari: lampu jalan (glow circle), lampu mobil.

## Kontrol
- Joystick virtual kiri (jalan/mobil), tombol Enter/Exit mobil kanan, tombol aksi.
