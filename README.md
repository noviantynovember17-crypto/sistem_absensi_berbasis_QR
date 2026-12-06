# Aplikasi Absensi Sekolah QR Code

Project ini adalah aplikasi absensi sekolah berbasis Laravel 13 yang dirancang untuk kebutuhan administrasi sekolah, khususnya pencatatan kehadiran siswa, pengelolaan data kelas, manajemen role pengguna, laporan absensi, dan pemindaian QR Code.

## 1. Ringkasan proyek
Aplikasi ini mencakup fitur:

- autentikasi login dan pembatasan akses berdasarkan role,
- manajemen data siswa, guru, kelas, jurusan, dan petugas,
- absensi siswa harian dengan input cepat status sakit/izin,
- dashboard wali kelas,
- absensi berbasis QR Code,
- arsip unduhan absensi siswa per bulan dan per kelas,
- pengajuan izin/sakit publik,
- laporan PDF/CSV,
- pengaturan sekolah,
- backup dan restore database,
- kalender hari libur sekolah.

## 2. Teknologi yang digunakan
- PHP 8.3+
- Laravel 13
- Composer
- MySQL melalui WAMP (koneksi aktif ditentukan oleh `.env`); SQLite juga didukung
- `barryvdh/laravel-dompdf` untuk export PDF
- `chillerlan/php-qrcode` untuk generate QR

## 3. Struktur folder utama

- `app/` — controller, model, middleware, logika aplikasi
- `routes/` — definisi route web
- `resources/views/` — tampilan Blade
- `database/migrations/` — struktur tabel database
- `database/seeders/` — data awal demo
- `public/` — file CSS, JS, aset publik
- `config/` — konfigurasi aplikasi
- `storage/` — log, upload, backup
- `vendor/` — library pendukung Composer

## 4. Fitur yang sudah ada

### 4.1 Autentikasi dan role user
Aplikasi membagi pengguna berdasarkan role:

- `superadmin`
- `admin`
- `guru` (wali kelas)
- `scanner`
- `kepsek`

Role diatur di:

- `app/Http/Middleware/RoleMiddleware.php`
- `app/Models/User.php`
- `routes/web.php`

Fungsinya:

- membatasi akses halaman,
- memvalidasi apakah user login,
- memeriksa `class_id` untuk wali kelas,
- menolak akses belum sesuai hak.

### 4.2 Dashboard admin
Dashboard utama menampilkan:

- total siswa,
- jumlah hadir, izin, sakit, alfa hari ini,
- persentase kehadiran,
- grafik 7 hari terakhir,
- absensi terbaru,
- ringkasan kelas.

Implementasi:

- `app/Http/Controllers/DashboardController.php`
- `resources/views/admin/dashboard.blade.php`

### 4.3 Data master sekolah
Modul data master mencakup:

- siswa,
- guru,
- kelas,
- jurusan,
- petugas akun,
- pengaturan role dan kelas untuk wali kelas.

File utama:

- `app/Http/Controllers/MasterController.php`
- `app/Http/Controllers/PetugasController.php`
- `app/Models/Student.php`
- `app/Models/SchoolClass.php`
- `app/Models/Major.php`
- `app/Models/Teacher.php`

### 4.4 Absensi siswa
Admin/petugas dapat mencatat absensi per siswa dalam tanggal tertentu.

Fitur:

- menampilkan daftar siswa berdasarkan tanggal,
- otomatis membuat kebutuhan data Alfa bila belum ada,
- update status: Hadir / Sakit / Izin / Alfa,
- simpan jam masuk dan jam pulang,
- filter berdasarkan kelas dan tanggal.

File utama:

- `app/Http/Controllers/AttendanceController.php`
- `app/Models/StudentAttendance.php`
- `resources/views/attendance/students.blade.php`

### 4.5 Pengajuan izin dan sakit
Pengguna publik bisa mengajukan izin/sakit dengan data:

- siswa,
- tanggal mulai,
- tanggal selesai,
- jenis izin/sakit,
- alasan.

Admin kemudian menilai status_pengajuan:

- Menunggu
- Disetujui
- Ditolak

File utama:

- `app/Http/Controllers/PublicController.php`
- `app/Http/Controllers/AttendanceController.php`
- `app/Models/PermissionRequest.php`
- `resources/views/public/izin.blade.php`

### 4.6 Dashboard wali kelas
Guru dengan role `guru` melihat dashboard khusus kelasnya.

Fungsi:

- menampilkan siswa dalam kelasnya,
- lihat absensi hari ini,
- lihat rekap hadir, izin, sakit, alfa,
- cari siswa berdasarkan nama/NIS,
- membatasi akses ke data kelas sendiri.

File utama:

- `app/Http/Controllers/WaliController.php`
- `resources/views/wali/`

### 4.7 QR Code dan scanner absensi
Ini adalah fitur utama unggulan aplikasi.

Fitur:

- generate QR Code tiap siswa,
- scan untuk absensi berangkat dan pulang,
- update record absensi yang sama,
- satu catatan per siswa per tanggal; scan ulang tidak mengganti waktu yang sudah tercatat,
- scan pulang hanya dapat mengisi waktu setelah waktu berangkat,
- hari libur dan akhir pekan tidak menerima scan absensi,
- prevent backdoor seperti pulang tanpa berangkat,
- tampilan scanner dan halaman QR per siswa.

File utama:

- `app/Http/Controllers/QrController.php`
- `resources/views/qr/`
- `composer.json`

Status awal catatan absensi adalah `Alfa`. Scan berangkat mengubah status menjadi
`Hadir` dan mengisi waktu masuk; scan pulang mengisi waktu keluar pada catatan yang
sama. Tombol mode berangkat/pulang tetap digunakan. Catatan absensi lama tidak
dihapus ketika migrasi indeks unik dijalankan; jika ditemukan data ganda, migrasi
berhenti dan meminta data tersebut diperiksa terlebih dahulu.

Pemindai QR, grafik dashboard, dan ikon menggunakan aset lokal di `public/js/vendor`,
`public/css/vendor`, dan `public/css/webfonts`, sehingga tidak perlu memuat library
dari CDN. Jika perangkat tidak memiliki kamera, scanner USB dapat digunakan bersama
kolom input kode QR pada halaman pemindaian.

### 4.8 Laporan absensi
Aplikasi mampu membuat report kehadiran siswa dalam bentuk:

- PDF per bulan,
- CSV yang bisa diunduh langsung.

Dapat difilter berdasarkan:

- kelas,
- tanggal,
- status kehadiran.

File utama:

- `app/Http/Controllers/ReportController.php`
- `resources/views/reports/index.blade.php`

### 4.9 Pengaturan sekolah
Aplikasi menyediakan halaman pengaturan untuk:

- nama sekolah,
- tahun ajaran,
- copyright,
- logo.

File utama:

- `app/Http/Controllers/SettingsController.php`
- `app/Models/Setting.php`
- `resources/views/settings/index.blade.php`

### 4.10 Backup dan restore database
Aplikasi memiliki fitur backup untuk:

- database SQLite atau MySQL/MariaDB,
- folder foto penyimpanan publik,
- restore SQLite dengan validasi integritas file.

File utama:

- `app/Http/Controllers/BackupController.php`
- `resources/views/backup/index.blade.php`

> Untuk backup MySQL/MariaDB, aplikasi memerlukan `mysqldump`. Jika tidak terdeteksi dari
> PATH atau folder WAMP, atur `MYSQLDUMP_PATH` di `.env` ke lokasi lengkap `mysqldump.exe`.
> Restore MySQL dilakukan melalui phpMyAdmin setelah membuat backup terbaru; aplikasi
> tidak mengimpor file SQL langsung agar file yang salah tidak mengubah database aktif.

Pada halaman yang sama, Super Admin dapat membuat unduhan CSV absensi bulanan untuk
semua kelas atau satu kelas. File yang sudah dibuat disimpan di
`storage/app/backups/attendance` dan dapat diunduh kembali dari daftar arsip.

### 4.11 Akun petugas dan pembatasan kelas
Halaman `/data-petugas` dapat dikelola Admin dan Super Admin. Petugas dapat dibuat,
diedit, dihapus, diberi kelas tugas, dan kata sandinya dapat diganti. Kata sandi lama
tidak dapat ditampilkan kembali karena disimpan sebagai hash; tombol Lihat hanya
menampilkan kata sandi baru saat sedang diketik.

Wali Kelas hanya dapat melihat absensi kelas yang ditugaskan kepadanya. Wali Kelas
tidak dapat mengubah absensi maupun membuka halaman pemindai atau generator QR.
Status Sakit dan Izin dapat dicatat langsung dari daftar absensi oleh petugas yang
memiliki hak edit.

### 4.12 Hari libur sekolah
Aplikasi dapat menyimpan tanggal libur sekolah dan memanfaatkannya dalam logika kalender sekolah.

File utama:

- `app/Http/Controllers/SchoolHolidayController.php`
- `app/Models/SchoolHoliday.php`
- `database/migrations/2026_10_11_043440_create_school_holidays_table.php`

### 4.13 Cek kehadiran publik
Pengguna umum dapat mengecek kehadiran siswa berdasarkan NIS.

File utama:

- `app/Http/Controllers/PublicController.php`
- `resources/views/public/cek.blade.php`
- `resources/views/public/cek-result.blade.php`

### 4.14 Audit aktivitas
Super Admin dapat melihat riwayat permintaan perubahan di `/audit-log`. Catatan berisi
pengguna, peran, jenis permintaan, halaman, hasil, waktu, dan alamat IP; isi formulir
serta kata sandi tidak disimpan.

## 5. Data awal / demo akun
Seeder aplikasi sudah menyediakan data awal seperti:

- data guru,
- data jurusan,
- data kelas,
- data siswa,
- akun admin, superadmin, wali kelas,
- pengaturan sekolah,
- sample attendance harian.

File:

- `database/seeders/DatabaseSeeder.php`

## 6. Route utama aplikasi
Rute penting yang sudah dibuat:

- `/login` — login
- `/dashboard` — dashboard utama
- `/absensi-siswa` — absensi siswa
- `/pengajuan-izin` — review pengajuan izin
- `/data-siswa` — data siswa
- `/kelas-jurusan` — kelas dan jurusan
- `/data-petugas` — petugas akun
- `/generate-qr` — QR generator
- `/scan-qr` — scanner QR
- `/generate-laporan` — laporan absensi
- `/pengaturan` — pengaturan sekolah
- `/backup-restore` — backup/restore
- `/audit-log` — riwayat aktivitas (khusus Super Admin)
- `/wali/dashboard` — dashboard wali kelas
- `/izin` — pengajuan izin publik
- `/cek-kehadiran` — cek absensi publik

## 7. Cara menjalankan aplikasi

1. Pastikan WAMP (termasuk MySQL) dan Composer sudah terpasang.
2. Buka terminal Visual Studio Code, lalu masuk ke folder proyek:

```powershell
Set-Location C:\wamp64\www\Absensi
```

3. Jika folder `vendor` belum ada, jalankan `composer install`. Pastikan `.env`
   menggunakan koneksi MySQL serta nama database, pengguna, dan kata sandi yang sesuai
   dengan WAMP. Jangan menyalin `.env.example` di atas `.env` yang sudah berisi pengaturan.
4. Periksa status migrasi, lalu jalankan migrasi yang masih tertunda:

```powershell
php artisan migrate:status
php artisan migrate
```

Jangan jalankan `php artisan migrate --seed` pada database yang sudah berisi data.
5. Jalankan aplikasi:

```powershell
php artisan serve
```

6. Buka URL:

```text
http://127.0.0.1:8000/login
```

## 8. Akun demo
Beberapa akun test yang tersedia setelah seeder:

- Super Admin
  - email: `adminsuper@gmail.com`
  - password: `superadmin`

- Wali Kelas
  - email: `walikelas@example.com`
  - password: `walikelas`

- Admin Petugas
  - email: `admin@example.com`
  - password: `admin12345`

## 9. Catatan penting
- Aplikasi ini bersifat web-based sekolah dan dirancang untuk kebutuhan operasional internal.
- Middleware role dibuat untuk membatasi akses sesuai fungsi organisasi sekolah.
- Fitur QR dan laporan sudah terintegrasi langsung dengan data siswa dan absensi.
- Proyek ini termasuk beberapa file backup hasil iterasi pengembangan, tetapi file utama aktif berada di folder `app`, `routes`, `resources`, dan `database`.

## 10. Kesimpulan
Proyek ini sudah memiliki komponen lengkap untuk sistem absensi sekolah modern. Fitur utama utamanya adalah:

- smart attendance,
- multi-role governance,
- data master sekolah,
- QR-based attendance,
- laporan dan audit,
- pengaturan sekolah,
- public access untuk izin dan cek kehadiran.

Dokumen fitur yang lebih rinci bisa dibaca pada file [ListFitur.md](./ListFitur.md).
