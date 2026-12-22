# Donway Apps — Email/Password Auth

Paket ini mempertahankan fitur toko dan dashboard admin dari source asli, dengan perubahan utama:
- Menghapus alur `signInAnonymously()`.
- Registrasi dan login pelanggan memakai email + password.
- Session Supabase dipersistenkan dan dipulihkan saat website dibuka kembali.
- Profil ditautkan ke `auth.users.id`.
- Riwayat pesanan tetap menggunakan `orders.user_id`.
- Subscription realtime pesanan pelanggan dibersihkan sebelum dibuat ulang.
- Dashboard admin tetap menggunakan email/password dan pemeriksaan `admin_roles`.

## Pengaturan Supabase yang WAJIB

1. Buka Supabase Dashboard.
2. Masuk ke **Authentication → Providers → Email**.
3. Matikan **Confirm email**.
4. Simpan perubahan.

Dengan pengaturan ini, pelanggan bisa langsung masuk setelah mendaftar tanpa verifikasi email. Jika Confirm email masih aktif, Supabase tidak akan memberikan session langsung dan aplikasi akan menampilkan pesan petunjuk.

## Database

- `supabase.sql` adalah setup SQL dari proyek sumber yang diperbarui keterangannya.
- SQL menambahkan `orders.quantity` dan `orders.total_price` dengan `ADD COLUMN IF NOT EXISTS` karena frontend mengirim kedua kolom itu.
- Jalankan SQL di Supabase SQL Editor hanya jika memang perlu. Perintah `CREATE TABLE IF NOT EXISTS` tidak memperbaiki tabel lama yang strukturnya berbeda; periksa schema existing sebelum menjalankan setup penuh.
- SQL tidak menghapus data transaksi.
- Jangan pernah memasukkan `service_role key` ke `config.js` atau frontend.

## Deploy

1. Ekstrak ZIP.
2. Pastikan `config.js` berisi Supabase Project URL dan anon/public key.
3. Deploy folder proyek ke Vercel seperti sebelumnya.
4. Uji registrasi akun pelanggan baru.
5. Tutup dan buka kembali website, lalu pastikan session dan profil tetap dikenali.
6. Uji logout lalu login lagi dengan email/password yang sama.
7. Buat pesanan, ubah status dari dashboard admin, lalu periksa riwayat pelanggan.

## Catatan migrasi

Akun anonymous lama tidak otomatis berubah menjadi akun email/password. Pengguna harus mendaftar sebagai akun baru. Karena proyek masih tahap testing dan data lama tidak penting, ini sesuai dengan keputusan saat ini. Jangan menghapus tabel `orders` atau `profiles` untuk melakukan perubahan autentikasi.

## File penting

- `index.html` — aplikasi storefront dan dashboard admin.
- `config.js` — konfigurasi Supabase (disediakan/dibuat terpisah, jangan masukkan service role key).
- `supabase.sql` — setup database.
- `vercel.json`, `package.json`, `build.js` — konfigurasi deploy asli.
