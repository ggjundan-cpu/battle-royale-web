# EMBERFANG: Perburuan di Tanah Enam Mahkota

## Ringkasan
Game aksi berburu monster real-time, single-player offline, untuk Android dalam orientasi landscape. Dunia, karakter, monster, dan cerita dibuat orisinal. Presentasi 2D top-down memakai bentuk vektor dan ilustrasi prosedural dari kode, bukan aset eksternal atau grafis 3D realistis.

## Pilar desain
- **Pertarungan berbasis gerak:** membaca aba-aba monster, mengatur jarak, menyerang, menghindar, dan mencari celah.
- **Persiapan berarti:** senjata dan armor hasil crafting menentukan kekuatan; karakter tidak memiliki level atau statistik level-up.
- **Berburu punya konsekuensi:** stamina habis membuat pemburu terengah-engah dan rentan. Monster yang terluka dapat kabur.
- **Perjalanan berulang yang terasa maju:** berburu, mengumpulkan, membuat perlengkapan, lalu menghadapi ancaman lebih berat.
- **Dapat dimainkan offline:** progres dan sistem permainan berjalan tanpa layanan jaringan.

## Dunia dan cerita
Enam wilayah membentuk Tanah Enam Mahkota. Desa **Harlow** menjadi tempat aman untuk mengambil quest, menyiapkan perlengkapan, dan berbicara dengan warga. Konflik bermula saat gangguan alam membuat monster meninggalkan wilayahnya dan mendekati pemukiman.

Cerita terdiri dari tiga bab. Setiap bab memiliki empat quest utama serta quest sampingan. Bab terakhir mengungkap sumber gangguan dan berakhir dengan perburuan naga final. Nama wilayah, tokoh, dan detail alur akan ditetapkan saat modul cerita dikerjakan agar seluruh unsur tetap orisinal.

## Siklus permainan
1. Ambil quest dan siapkan perlengkapan di Harlow.
2. Masuki area berburu dan jelajahi medan.
3. Baca perilaku monster, bertarung, atau kumpulkan bahan sesuai tujuan.
4. Selesaikan quest, bawa pulang hadiah dan bahan.
5. Buat atau tingkatkan pilihan senjata dan armor, lalu lanjutkan perburuan.

## Kontrol Android
Orientasi landscape. Joystick virtual di kiri untuk bergerak. Tombol sentuh besar di kanan:
- **Serang:** menjalankan gerakan senjata.
- **Guling:** menghindari serangan dengan biaya stamina.
- **Item:** memakai item yang tersedia.
- **Ganti Senjata:** memilih senjata yang dibawa.
- **Lari:** bergerak lebih cepat sambil menguras stamina.

Kontrol sentuh dibuat lewat UI Godot, bukan input keyboard sebagai cara utama bermain.

## Sistem pertarungan
Pertarungan berlangsung real-time. Pemain dan monster memiliki HP serta hitbox/hurtbox. Serangan pemain menguras stamina. Guling dan lari juga memakai stamina. Saat stamina pemain habis, pemain terengah-engah dan lebih rentan sampai pulih.

Gerakan serangan memiliki prioritas animasi: setelah serangan dimulai, gerakan itu tidak dapat dibatalkan. Monster menggunakan perilaku patroli, mengejar, memberi telegraph sebelum tiga jenis serangan, kelelahan saat stamina monster habis, dan kabur setelah terluka berat. Hitstop singkat, getaran layar, dan angka damage memberi umpan balik saat benturan.

## Senjata dan perlengkapan
Tiga gaya senjata direncanakan:
- **Pedang:** cepat dan lincah, dengan biaya stamina lebih rendah.
- **Palu:** lambat dan berat, menghasilkan hantaman kuat dengan biaya stamina lebih tinggi.
- **Busur:** serangan jarak jauh dengan pengaturan posisi dan biaya stamina tersendiri.

Armor dan senjata dibuat dari bahan hasil berburu. Tidak ada level karakter atau statistik yang naik otomatis.

## Monster dan ekosistem
Empat spesies utama direncanakan, satu untuk tiap ekosistem yang menjadi lokasi quest, ditambah naga boss final. Bagian kepala, ekor, dan sayap dapat menerima luka; bagian tertentu dapat dipotong dan menghasilkan bahan khusus. Perilaku dan hadiah akan berbeda menurut spesies.

## Desa dan quest
Harlow menyediakan Papan Quest, Pandai Besi, Toko, Gudang, dan Dapur. Makan memberi buff HP atau stamina. Quest mencakup berburu, mengumpulkan bahan dari titik di peta, dan menangkap monster menggunakan jebakan. Quest memberi hadiah dan rank.

## Gaya visual dan audio
Lingkungan 2D top-down dibangun dari bentuk dan warna prosedural, dengan beberapa lapisan latar untuk memberi kedalaman. Monster, karakter, telegraph, UI, dan efek benturan digambar melalui kode Godot. Tidak ada aset eksternal. Audio sederhana dapat ditambahkan kemudian dengan AudioStreamGenerator; audio dapat dilewati bila implementasinya mengganggu stabilitas atau kejelasan kontrol.

## Tahapan implementasi
- **M1, Inti aksi:** satu layar area berburu yang dapat dimainkan, pemain, joystick, stamina dan HP, satu monster dengan AI dan tiga telegraph serangan, kabur saat terluka, hitbox/hurtbox, prioritas serangan, hitstop, getaran layar, serta angka damage.
- **M2, Senjata:** pedang, palu, busur dengan pola serang dan kebutuhan stamina berbeda.
- **M3, Monster:** bagian tubuh yang dapat dilukai atau dipotong, bahan per bagian, empat spesies ekosistem, dan naga boss.
- **M4, Harlow:** hub desa dan fasilitas persiapan, toko, penyimpanan, serta makan.
- **M5, Quest:** berburu, mengumpulkan, menangkap, hadiah, dan rank.
- **M6, Cerita:** tiga bab, dialog berpotret, quest utama dan sampingan, serta ending.
- **M7, Simpan dan polish:** penyimpanan `user://`, pengaturan, loading screen, dan audio sederhana.

## Kriteria penerimaan M1
- Game terbuka langsung ke area berburu landscape dan berjalan tanpa aset eksternal.
- Joystick dan tombol sentuh dapat menggerakkan pemain, menyerang, menghindar, memakai item, mengganti senjata, dan berlari.
- HP dan stamina terlihat; biaya stamina dan kondisi terengah-engah dapat diamati.
- Monster berpatroli, mengejar, memperlihatkan aba-aba sebelum tiga serangan, kelelahan, menerima damage, dan kabur saat terluka.
- Serangan menghasilkan interaksi hitbox/hurtbox, damage terlihat, dan umpan balik benturan.
- Tidak ada aksi menyerang yang dibatalkan oleh input gerak setelah serangan dimulai.
- Build Android berhasil dan APK M1 dapat dikirim.
