# LARI REL SENJA

## Ringkasan
Game endless runner 2D landscape untuk Android. Pemain berlari melewati jalur rel di kota senja, menghindari rintangan, mengumpulkan koin, dan mengejar skor sejauh mungkin. Game memakai karakter serta visual orisinal buatan kode, tanpa mengambil karakter, logo, atau aset Subway Surfers.

## Arah permainan
- Permainan langsung dimulai di layar runner.
- Tiga jalur, perpindahan kiri/kanan, lompat, dan merunduk.
- Rintangan berupa penghalang, gerbong, dan palang rendah.
- Koin menambah hitungan koleksi.
- Kecepatan dan frekuensi rintangan meningkat perlahan.
- Tabrakan mengakhiri lari; tombol coba lagi memulai ulang.

## Kontrol Android
Tombol sentuh besar di bawah layar: KIRI, KANAN, LOMPAT, dan MERUNDUK. Semua input utama tersedia tanpa keyboard.

## Visual dan audio
Kota, jalur rel, karakter, rintangan, dan koin digambar melalui GDScript. Tidak memakai aset eksternal. Audio ditunda sampai tahap polish.

## Tahapan
- **M1, Runner dasar:** layar permainan, tiga jalur, karakter, tombol sentuh, rintangan, koin, skor, tabrakan, game over, dan coba lagi.
- **M2, Variasi permainan:** pola rintangan yang lebih beragam, power-up, misi, dan bonus.
- **M3, Polish:** animasi, efek visual, suara sederhana, tutorial, dan pengaturan.
- **M4, Simpan dan build:** penyimpanan progres serta verifikasi build Android.

## Kriteria penerimaan M1
- Proyek memakai Godot 4.3 dan orientasi landscape.
- Layar permainan dapat dijalankan dari `main.tscn`.
- Kontrol sentuh dapat mengganti jalur, melompat, dan merunduk.
- Koin dan rintangan bergerak menuju pemain.
- Tabrakan mengakhiri permainan dan tombol coba lagi berfungsi.
- Build Android berhasil dan APK terkirim.
