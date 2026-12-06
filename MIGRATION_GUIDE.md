# MIGRATION_GUIDE.md

## Urutan database
1. `create_teachers_table`
2. `create_users_table`
3. `create_school_data_tables`
4. `create_attendance_tables`
5. `create_settings_and_sessions`

## Fresh install
```bash
php artisan migrate:fresh --seed
```

## Hanya migration
```bash
php artisan migrate
```

## Seeder
Seeder membuat:
- 8 contoh guru
- 6 jurusan
- 8 kelas
- contoh siswa
- 3 akun pengguna
- data absensi hari ini
- konfigurasi sekolah

## Jika database rusak saat development
```bash
php artisan migrate:fresh --seed
php artisan optimize:clear
```

## Import CSV
### Siswa
Header:
```csv
nis,nama,jenis_kelamin,class_id,no_hp
0146886,Almira Pratiwi,Perempuan,1,084015337550
```
`class_id` harus sudah ada.

### Guru
Header:
```csv
nuptk,nama,jenis_kelamin,no_hp,alamat
1727253756902494,Anastasia Pertiwi,Perempuan,080420171748,Jalan contoh
```

Jenis kelamin yang dinormalisasi: `L`, `P`, `laki`, `laki-laki`, `perempuan`, `cewe`, dan variasi umum lainnya.
