# Ruang Kuis — prototipe Next.js + TypeScript

Prototipe beberapa kuis dengan kode masuk: soal pilihan ganda dan esai, upload gambar, batas waktu keseluruhan, login admin, serta daftar dan penilaian hasil. Folder ini disiapkan untuk Vercel dengan Neon dan Cloudinary. **Belum diaudit untuk penggunaan produksi atau ujian berisiko tinggi.**

## Persyaratan

Node.js 20.9 atau lebih baru, database PostgreSQL Neon, dan akun Cloudinary. Siapkan environment terpisah untuk pengujian dan produksi. Jangan berikan kredensial kepada orang lain atau unggah `.env.local` ke GitHub.

## Pemasangan lokal

1. Buka SQL Editor Neon, lalu jalankan seluruh isi `schema.sql` pada database baru. Skrip ditujukan untuk database baru; tidak menggantikan sistem migrasi.
2. Salin `.env.example` menjadi `.env.local`. Isi `DATABASE_URL` menggunakan connection string Neon; isi tiga variabel Cloudinary dari dashboard Cloudinary. Masukkan username admin yang diinginkan.
3. Jalankan `npm ci`, kemudian `npm run admin-hash`. Masukkan kata sandi unik minimal 12 karakter dan salin hasil hash ke `ADMIN_PASSWORD_HASH`. **Input kata sandi terlihat pada terminal**, jadi pastikan layar tidak dibagikan. Jangan masukkan kata sandi mentah dalam environment.
4. Buat secret acak dengan `node -e "console.log(require('node:crypto').randomBytes(32).toString('hex'))"`, lalu masukkan ke `SESSION_SECRET`.
5. Jalankan `npm run dev` dan buka `http://localhost:3000`. Masuk ke Admin → Kelola kuis, buat kuis dengan kode unik 6–12 huruf/angka dan atur durasi dalam detik. Pilih Kelola soal untuk menambahkan soal, aktifkan kuis, lalu lakukan tes dari jendela browser lain dengan nama dan kode kuis.

## Memperbarui database dari versi satu kuis

Jika Anda sudah menjalankan `schema.sql` versi awal dan memiliki data, cadangkan database terlebih dahulu lalu jalankan `migration-multiquiz.sql` satu kali melalui SQL Editor Neon. Kuis lama akan memakai kode awal `LAMA2026` dan berada dalam status nonaktif. Masuk sebagai admin, ubah kode dan aktifkan bila diperlukan. Jika ini database baru, gunakan `schema.sql` saja; jangan jalankan skrip migrasi.

## Vercel

Push kode (tanpa `.env.local`, `node_modules`, dan `.next`) ke repository pribadi Anda; import repository ke Vercel sebagai proyek Next.js. Tambahkan semua variabel pada `.env.example` di Project Settings → Environment Variables. Tandai nilai rahasia sebagai sensitif/secret dan pilih environment yang sesuai. Deploy, lalu uji dengan database dan Cloudinary pengujian terlebih dahulu. Vercel menyediakan environment variables untuk konfigurasi server; jangan beri prefix `NEXT_PUBLIC_` pada rahasia.

## Penilaian

Semua soal memiliki bobot yang sama. Pilihan ganda mendapat 0 atau 100; esai dinilai admin 0–100. Akurasi adalah rata-rata nilai soal dibagi 100. Skor akhir = 100 × akurasi × (0,8 + 0,2 × proporsi sisa waktu). Waktu diukur pada server dan dibatasi hingga tenggat. Skor esai belum lengkap sampai semua esai diberi nilai. Soal pada percobaan disalin pada saat dimulai agar perubahan bank soal tidak mengubah percobaan berjalan.

## Batasan yang harus ditangani sebelum produksi

- Jawaban baru dikirim ke server ketika peserta menekan kirim atau browser mencapai batas waktu; pemulihan sementara menggunakan sessionStorage. Jika browser tertutup atau jaringan terputus saat waktu habis, jawaban mungkin tidak tersimpan di server dan percobaan dapat tertinggal dalam status aktif. Perlu autosimpan di server dan proses finalisasi kedaluwarsa yang andal.
- Login memakai satu akun environment dan pembatasan login global sederhana; ini dapat dimanfaatkan untuk mengunci akses admin. Gunakan sistem autentikasi yang matang, MFA, pembatasan per identitas/IP yang dapat dipercaya, proteksi abuse pada endpoint publik, dan prosedur pemulihan sebelum produksi. Cookie admin tidak dapat dicabut satu per satu; rotasi `SESSION_SECRET` mencabut seluruh sesi.
- Kode kuis merupakan kode akses bersama, bukan autentikasi atau kata sandi yang menjamin kerahasiaan. Kode dapat dibagikan dan ditebak; endpoint akses publik belum memiliki pembatasan percobaan yang memadai. Gunakan kode acak yang kuat dan proteksi abuse sebelum produksi.
- Nama saja tidak memverifikasi identitas, mencegah peserta memulai berulang, ataupun mencegah kolaborasi. Peserta dapat memanipulasi jam perangkat, meskipun tenggat penerimaan ditentukan server.
- Hasil esai hanya tersedia di dashboard admin. Peserta tidak dapat melihat hasil akhir setelah esai diperiksa.
- Gambar Cloudinary bersifat publik; penghapusan gambar dari soal tidak otomatis menghapus aset di Cloudinary. Jangan unggah informasi sensitif.
- Batasi akses ke dashboard Neon/Cloudinary, siapkan backup, kebijakan retensi, proteksi permintaan dan pemantauan, serta lakukan pengujian keamanan dan end-to-end dengan layanan sesungguhnya sebelum penggunaan publik.

## Privasi

Sampaikan tujuan pengumpulan nama dan hasil kepada peserta, tentukan masa penyimpanan, dan hapus data ketika tidak diperlukan. Jangan gunakan data nyata untuk pengujian awal.
