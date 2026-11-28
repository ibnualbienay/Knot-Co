# 🧶 KNOT & CO. - E-Commerce UMKM Rajutan

KNOT & CO. adalah aplikasi *mobile e-commerce* (berbasis Flutter) yang dirancang khusus untuk membantu pelaku UMKM di bidang kerajinan rajutan (handmade) dalam mengelola toko dan menerima pesanan secara digital.

Aplikasi ini tidak hanya menjual produk yang sudah jadi, tetapi juga memiliki fitur unggulan **Custom Request**, di mana pembeli dapat memesan rajutan karakter khusus (seperti boneka atau pakaian dengan desain sendiri) langsung kepada Pengrajin.

## 🚀 Fitur Utama

Aplikasi ini memiliki dua aktor utama dengan hak akses yang berbeda (Role-Based Access Control):

### 👤 Pembeli (Customer)
- **Katalog Produk**: Melihat daftar produk rajutan beserta detail harga dan stok.
- **Keranjang & Checkout**: Memasukkan produk ke keranjang, memilih barang yang ingin dibeli, dan melakukan simulasi pembayaran.
- **Custom Request**: Mengajukan permintaan rajutan custom dengan mengunggah foto referensi dan menentukan budget.
- **Riwayat Pesanan**: Melacak status pesanan (Pending, Diproses, Selesai).
- **Profil**: Mengubah foto profil, bio, dan melihat riwayat.

### 👩‍🎨 Pengrajin (Owner/Seller)
- **Verifikasi Akun**: Fitur simulasi unggah KTP untuk mendapatkan badge "Terverifikasi".
- **Kelola Produk (CRUD)**: Menambah, mengedit, dan menghapus produk rajutan dari etalase toko.
- **Multi-Store**: Setiap pengrajin hanya dapat melihat dan mengelola pesanan dari tokonya sendiri.
- **Kelola Transaksi**: Memproses pesanan (mengubah status) dan menerima/menolak permintaan *Custom Request* dari pembeli.

## 💻 Tech Stack (Teknologi yang Digunakan)

**Frontend (Mobile App):**
- Flutter (Dart)
- State Management: `setState` & `Singleton` (CartManager)
- HTTP Request: `http` package

**Backend (REST API):**
- Node.js & Express.js (TypeScript)
- Autentikasi: JWT (JSON Web Token) & Bcrypt
- Upload File: Multer & Cloudinary

**Database:**
- MySQL

## 📂 Struktur Repositori

Proyek ini dibagi menjadi dua folder utama:
- `/backend` : Berisi kode sumber REST API (Node.js).
- `/frontend`: Berisi kode sumber aplikasi mobile (Flutter).

## ⚙️ Cara Menjalankan Proyek (How to Run)

### 1. Prasyarat
- Pastikan terinstal: **Node.js**, **Flutter SDK**, dan **MySQL**.
- Buat database baru di MySQL dengan nama `knot_co` dan import file `.sql` (jika ada).

### 2. Setup Backend
```bash
cd backend
npm install