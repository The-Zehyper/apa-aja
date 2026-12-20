# Donway Apps — Vercel build

## Environment Variables di Vercel
Tambahkan dua variabel berikut pada Project Settings → Environment Variables:

- `SUPABASE_URL` = Project URL dari Supabase
- `SUPABASE_ANON_KEY` = Supabase anon/public key atau publishable key

Pilih environment Production (dan Preview/Development jika diperlukan), lalu Save.

## Pengaturan deployment Vercel
- Framework Preset: Other
- Build Command: `npm run build`
- Output Directory: `dist`
- Install Command: default (boleh dibiarkan kosong/default)

Setelah menyimpan Environment Variables, lakukan Redeploy agar nilainya masuk ke hasil build. Vercel tidak menyuntikkan Environment Variables ke HTML statis secara otomatis; `build.js` membuat `dist/config.js` saat proses build.

## Alur pelanggan
Pengunjung baru akan langsung diarahkan ke halaman pembuatan profil (nama, WhatsApp, alamat opsional). Pengunjung yang sudah punya sesi dan profil akan masuk ke aplikasi.

## Catatan keamanan
`SUPABASE_ANON_KEY` / publishable key memang akan terlihat di browser. Itu normal untuk frontend Supabase. Keamanan data wajib ditegakkan dengan Row Level Security (RLS) dan policy yang benar. Jangan pernah menggunakan `service_role` key di frontend atau Environment Variables yang dipakai build frontend.
