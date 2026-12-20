# Donway Apps

Starter website toko produk digital untuk workflow SPCK Editor + GitHub + Vercel + Supabase.

## Isi
- `index.html` — frontend pelanggan + dashboard admin.
- `supabase.sql` — tabel, RLS policies, kategori awal, dan Realtime orders.

## Setup Supabase
1. Buat project Supabase.
2. Buka Authentication > Providers, aktifkan **Anonymous Sign-ins** untuk pelanggan.
3. Buka SQL Editor, jalankan seluruh isi `supabase.sql`.
4. Di Project Settings > API, salin Project URL dan anon/publishable key.
5. Buka website pertama kali, masukkan URL dan anon/publishable key pada layar setup.
6. Buat akun admin melalui Authentication > Users (Add user).
7. Jalankan query terakhir pada `supabase.sql` dengan mengganti email admin.
8. Login admin melalui `https://DOMAIN-KAMU.vercel.app/adminlog`.

## Setup GitHub + Vercel
1. Buat repository GitHub baru.
2. Upload `index.html` ke root repository.
3. Import repository di Vercel.
4. Framework Preset: **Other**. Build Command dan Output Directory dikosongkan.
5. Deploy. Untuk SPA statis ini, `index.html` dilayani langsung oleh Vercel.

## Catatan penting
- Frontend hanya menggunakan anon/publishable key. **Jangan pernah memasukkan service_role/secret key ke HTML, GitHub, atau Vercel frontend.**
- RLS wajib aktif; jangan menonaktifkan RLS.
- Fitur gambar pada starter ini menerima URL gambar. Untuk upload langsung ke Supabase Storage, perlu penambahan bucket dan UI upload yang aman.
- Admin dapat mengelola produk, banner, update, pengumuman, promo, status order, dan melihat pengguna.
- Starter ini memakai Supabase Anonymous Auth untuk profil pelanggan. Simpan data login dengan bijak; membersihkan data browser dapat membuat sesi anonim tidak dapat dipulihkan.
- Sebelum dipakai transaksi sungguhan, uji seluruh policy, alur order, dan status pesanan. Klik order menyimpan pesanan terlebih dahulu lalu membuka WhatsApp.
