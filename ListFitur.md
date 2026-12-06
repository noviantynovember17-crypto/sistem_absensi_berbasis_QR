# Daftar Fitur Aplikasi Absensi Sekolah QR Code

Dokumen ini berfungsi sebagai ringkasan fitur yang telah diimplementasikan pada proyek ini. Fokusnya adalah menguraikan fungsi utama per modul, per folder, serta file-file yang menjadi penggerak fitur tersebut.

## 1. Gambaran umum proyek

Project ini adalah aplikasi absensi sekolah berbasis Laravel 13 yang menggabungkan:

- sistem login dan role user,
- data siswa, kelas, jurusan, guru, dan petugas,
- pencatatan absensi siswa dan guru,
- pemindaian QR untuk absensi masuk/pulang,
- laporan PDF/CSV,
- pengaturan sekolah,
- pengajuan izin/sakit publik,
- dashboard wali kelas,
- backup/restore database dan file foto,
- kalender hari libur sekolah.

Aplikasi mengikuti struktur Laravel standar, dengan fokus pada fitur operasional sekolah dan alat bantu admin untuk memantau kehadiran siswa secara real time.

## 2. Struktur folder utama dan fungsi utamanya

### 2.1 Folder app/
Folder ini berisi bagian inti aplikasi, yaitu logika bisnis, model, controller, dan middleware.

#### app/Http/Controllers/
Kontroller utama aplikasi:

- `AttendanceController.php`
  - Mengelola halaman absensi siswa dan review pengajuan izin.
  - Memastikan akses sesuai user role.
  - Menyediakan filter kelas dan tanggal.

- `DashboardController.php`
  - Menampilkan dashboard admin.
  - Menampilkan jumlah siswa, statistik hadir, izin, sakit, alfa.
  - Menampilkan grafik 7 hari terakhir dan daftar absensi terkini.

- `MasterController.php`
  - Mengelola data master siswa, kelas, jurusan, guru, dan data pelengkap sekolah.
  - CRUD data siswa, kelas, jurusan, teacher, serta import/bulk delete.

- `QrController.php`
  - Menghasilkan QR Code tiap siswa.
  - Menampilkan halaman scanner QR.
  - Menangani proses scan untuk absensi berangkat dan pulang.

- `ReportController.php`
  - Menangani dashboard laporan.
  - Menyediakan ekspor PDF dan CSV kehadiran siswa.

- `PublicController.php`
  - Form pengajuan izin/sakit publik.
  - Form cek kehadiran publik berdasarkan NIS.

- `WaliController.php`
  - Dashboard wali kelas.
  - Menampilkan data kelas/guru dan absensi siswa sesuai kelas yang dibina.

- `SettingsController.php`
  - Menyimpan nama sekolah, tahun ajaran, copyright, dan logo sekolah.

- `BackupController.php`
  - Backup database SQLite dan folder foto.
  - Restore database dari file unggahan.

- `SchoolHolidayController.php`
  - CRUD tanggal hari libur sekolah.

- `LoginController.php`
  - Login form dan proses autentikasi.

- `PetugasController.php`
  - Data petugas/user dengan struktur role superadmin/admin dan penetapan kelas untuk wali kelas.

- `AuthController.php`
  - Alternatif autentikasi umum; fungsinya mirip `LoginController.php`.

#### app/Http/Middleware/
- `RoleMiddleware.php`
  - Middleware utama untuk validasi role pengguna.
  - Menormalisasi role (`superadmin`, `admin`, `scanner`, `guru`, dsb.).
  - Mengunci akses halaman dan fitur berdasarkan role dan class_id.

#### app/Models/
Model utama aplikasi:

- `User.php` — model autentikasi dengan role, class_id, teacher_id.
- `Student.php` — model siswa dengan relasi ke kelas dan absensi.
- `Teacher.php` — model data guru.
- `SchoolClass.php` — model kelas
- `Major.php` — model jurusan
- `StudentAttendance.php` — absensi siswa
- `TeacherAttendance.php` — absensi guru
- `PermissionRequest.php` — pengajuan izin/sakit
- `SchoolHoliday.php` — data hari libur
- `Setting.php` — penyimpanan pengaturan aplikasi

### 2.2 Folder routes/
- `web.php`
  - Merupakan pusat routing aplikasi.
  - Membagi rute berdasarkan role:
    - public untuk izin dan cek kehadiran,
    - authenticated untuk admin/petugas,
    - wali kelas,
    - login/logout,
    - api-like page di akses web.

### 2.3 Folder resources/views/
Folder ini berisi tampilan Blade yang dibagi berdasarkan modul.

- `admin/` — dashboard dan halaman admin.
- `attendance/` — halaman absensi siswa.
- `auth/` — halaman login.
- `backup/` — halaman backup & restore.
- `holidays/` — halaman hari libur.
- `master/` — halaman data siswa, kelas, jurusan, petugas.
- `public/` — halaman pengajuan izin dan cek kehadiran publik.
- `qr/` — halaman generator dan scanner QR.
- `reports/` — halaman laporan PDF/CSV.
- `settings/` — halaman pengaturan sekolah.
- `wali/` — dashboard dan aktivitas wali kelas.
- `layouts/` — layout utama aplikasi.

### 2.4 Folder database/
Berisi struktur data dan data awal aplikasi.

- `migrations/`
  - `000000_create_teachers_table.php` — tabel guru
  - `000001_create_users_table.php` — tabel users
  - `000002_create_school_data_tables.php` — jurusan, kelas, siswa
  - `000003_create_attendance_tables.php` — absensi dan izin
  - `000004_create_settings_and_sessions.php` — settings dan sesi login
  - `2026_10_11_043440_create_school_holidays_table.php` — hari libur
  - `2026_10_11_211440_add_role_access_to_users_table.php` — perbaikan role access untuk users
  - … juga ada file migrasi tambahan untuk QR/class dan sync data.

- `seeders/DatabaseSeeder.php`
  - Menyediakan data awal: guru, kelas, jurusan, siswa, akun demo, pengaturan sekolah, absensi awal.

### 2.5 Folder public/
- `css/` dan `js/`
  - Asset front-end untuk styling dan interaksi UI.
- `images/` — asset visual seperti logo atau hero.

### 2.6 Folder config/
Mengatur konfigurasi aplikasi Laravel, serta setting koneksi database, app, session, dan penyimpanan.

## 3. Fitur utama yang sudah ditambahkan

### 3.1 Autentikasi dan otorisasi
Fitur ini memungkinkan aplikasi membatasi akses halaman berdasarkan role pengguna.

Role yang digunakan:

- `superadmin`
- `admin`
- `guru` (wali kelas)
- `scanner`
- `kepsek`

Implementasi:

- `app/Http	extbackslash Middleware	extbackslash RoleMiddleware.php`
- `routes/web.php`
- `app/Models/User.php`

Fungsi:

- login dan logout,
- redirect jika user tidak login,
- akses halaman dibatasi sesuai role,
- pengecekan `class_id` untuk akun wali kelas dan petugas spesifik,
- larangan wali kelas masuk halaman pemindai QR.

### 3.2 Dashboard admin
Fitur dashboard utama ditampilkan melalui `DashboardController.php` dan `resources/views/admin/dashboard.blade.php`.

Yang ditampilkan:

- total siswa,
- total kelas,
- jumlah hadir, izin, sakit, alfa hari ini,
- persentase kehadiran,
- grafik 7 hari terakhir,
- absensi terbaru,
- daftar kelas teraktif.

### 3.3 Data master sekolah
Modul ini menangani struktur sekolah.

#### Data siswa
- CRUD siswa
- filter kelas
- bulk delete
- validasi NIS unik
- generate QR Code tiap siswa
- relasi ke kelas dan jurusan

File utama:

- `MasterController.php`
- `Student.php`
- `database/migrations/000002_create_school_data_tables.php`

#### Data guru
- CRUD guru
- validasi NUPTK unik
- relasi ke akun user dan kelas

#### Data kelas dan jurusan
- menambah/menghapus kelas
- menambah/menghapus jurusan
- menghubungkan kelas ke jurusan
- menetapkan wali kelas

#### Data petugas
- CRUD akun petugas
- pengaturan role
- mapping akun ke guru tertentu
- pengaturan `class_id` untuk akun wali kelas

### 3.4 Absensi siswa
Fitur utama aplikasi.

Fungsi:

- login user admin/petugas/scanner melakukan absensi siswa,
- memilih tanggal absensi,
- auto-create record Alfa jika belum ada,
- memperbarui status: Hadir, Sakit, Izin, Alfa,
- menambah jam masuk, jam pulang, dan catatan,
- membatasi akses kelas untuk petugas tertentu.

File utama:

- `AttendanceController.php`
- `StudentAttendance.php`
- `database/migrations/000003_create_attendance_tables.php`
- `resources/views/attendance/students.blade.php`

### 3.5 Pengajuan izin dan sakit
Pengguna publik dapat mengajukan izin/sakit melalui form. Admin kemudian meninjau statusnya.

Fitur:

- form publik di `/izin`
- detail siswa, tanggal mulai, tanggal selesai, jenis, alasan
- status: Menunggu, Disetujui, Ditolak
- review oleh admin

File utama:

- `PublicController.php`
- `AttendanceController.php`
- `PermissionRequest.php`
- `resources/views/public/izin.blade.php`

### 3.6 Dashboard wali kelas
Fitur khusus untuk guru yang bertindak sebagai wali kelas.

Fungsi:

- hanya untuk akun dengan role `guru`,
- melihat siswa dalam kelas tertentu,
- melihat rekap kehadiran hari ini,
- melihat data absensi siswa per tanggal,
- mencari siswa berdasarkan nama atau NIS,
- membatasi akses ke data kelas sendiri.

File utama:

- `WaliController.php`
- `resources/views/wali/`
- `RoleMiddleware.php`

### 3.7 QR Code dan scanner absensi
Modul ini menjadi fitur unggulan proyek.

Fungsi:

- generate QR Code per siswa,
- halaman untuk melihat QR siswa satu per satu maupun semua siswa,
- scanner QR untuk absensi berangkat dan pulang,
- memastikan `check_in` dan `check_out` dicatat pada data absensi yang sama,
- mencegah scan pulang tanpa berangkat,
- memvalidasi QR token.

File utama:

- `QrController.php`
- `resources/views/qr/`
- `database/migrations/000002_create_school_data_tables.php`
- `composer.json` (package `chillerlan/php-qrcode`)

### 3.8 Laporan kehadiran
Aplikasi menyediakan laporan kehadiran siswa.

Jenis output:

- PDF per bulan
- CSV hasil absensi untuk export
- filter per bulan dan kelas

File utama:

- `ReportController.php`
- `resources/views/reports/index.blade.php`
- `composer.json` (package `barryvdh/laravel-dompdf`)

### 3.9 Pengaturan sekolah
Pengaturan umum untuk identitas sekolah.

Yang bisa diatur:

- nama sekolah,
- tahun ajaran,
- copyright,
- logo sekolah

File utama:

- `SettingsController.php`
- `Setting.php`
- `resources/views/settings/index.blade.php`

### 3.10 Backup & restore
Aplikasi mendukung backup database dan arsip foto.

Fungsi:

- backup database SQLite ke folder `storage/app/backups/database`,
- backup folder storage/public dalam format ZIP,
- restore database dari file `.sqlite`,
- validasi integritas database sebelum restore,
- auto backup sebelum restore.

File utama:

- `BackupController.php`
- `resources/views/backup/index.blade.php`

### 3.11 Hari libur sekolah
Aplikasi memiliki kalender hari libur yang dapat ditambah/dihapus.

Fungsi:

- menyimpan tanggal libur,
- menandai hari Sabtu/Minggu dan tanggal khusus sebagai hari libur,
- digunakan untuk mempermudah pemrosesan attendance dan logika kalender sekolah.

File utama:

- `SchoolHolidayController.php`
- `SchoolHoliday.php`
- `database/migrations/2026_10_11_043440_create_school_holidays_table.php`

### 3.12 Cek kehadiran publik
Aplikasi menyediakan halaman publik untuk mengecek status kehadiran siswa berdasarkan NIS.

Fungsi:

- input NIS,
- mencari data siswa,
- menampilkan daftar absensi terakhir siswa.

File utama:

- `PublicController.php`
- `resources/views/public/cek.blade.php`
- `resources/views/public/cek-result.blade.php`

## 4. Fitur berdasarkan role pengguna

### Superadmin
- akses full ke semua modul,
- CRUD semua data master,
- review izin/sakit,
- kelola petugas,
- kelola kelas/jurusan,
- untuk scanner/QR,
- laporan dan pengaturan.

### Admin
- akses hampir sama dengan superadmin,
- mengelola data siswa, kelas, jurusan, laporan, settings,
- dapat melakukan absensi siswa,
- review pengajuan izin.

### Scanner / Petugas Absensi
- akses absensi siswa,
- membuka halaman QR scanner,
- update status kehadiran harian.

### Wali Kelas / Guru
- hanya melihat kelasnya sendiri,
- melihat dashboard wali kelas,
- melihat absensi siswa di kelasnya.

### Publik
- halaman izin/sakit,
- cek kehadiran berdasarkan NIS,
- tidak perlu login untuk mengakses.

## 5. Rangkuman folder utama dan tugasnya

- `app/` — logika aplikasi
- `routes/` — route web
- `resources/views/` — halaman web
- `database/migrations/` — struktur tabel
- `database/seeders/` — data awal demo
- `public/` — asset frontend
- `config/` — konfigurasi aplikasi
- `bootstrap/` — bootstrap Laravel
- `storage/` — cache, log, backup, file upload
- `vendor/` — dependency Laravel dan library pihak ketiga

## 6. Kesimpulan

Fitur yang sudah ditambahkan pada proyek ini mencakup seluruh kebutuhan operasional absensi sekolah digital dari sisi admin, petugas, wali kelas, dan publik. Aplikasi ini bukan sekadar absensi harian, tetapi juga mencakup:

- manajemen data sekolah,
- otorisasi multirole,
- kepemilikan data per kelas,
- QR-based attendance,
- laporan PDF/CSV,
- backup-restore,
- pengaturan sekolah,
- kelola izin umum dan cek kehadiran publik.

Dengan demikian, proyek sudah berjalan sebagai sistem absensi berbasis web yang siap dipakai untuk kebutuhan sekolah modern.
