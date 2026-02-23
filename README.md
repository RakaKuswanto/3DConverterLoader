# 3D Object Converter Memory Loader (VB6)

Project ini adalah sebuah **Dynamic Memory Patcher** (Loader) yang dibuat menggunakan Visual Basic 6.0. Kegunaan utamanya adalah untuk mengaktifkan status registrasi pada aplikasi `3dconverter.exe` secara *real-time* di dalam memori (RAM) tanpa memodifikasi file original di media penyimpanan (Harddisk).

---

## 📝 Deskripsi Project

Aplikasi 3D Object Converter menggunakan sistem validasi lisensi berbasis algoritma. Loader ini bekerja dengan cara menjalankan aplikasi target, lalu melakukan intervensi pada alamat memori tertentu untuk mengubah alur logika program (Logic Hijacking) agar status aplikasi berubah menjadi **Registered**.

---

## 🔍 Detail Analisis Memori (Offsets)

Alamat memori yang digunakan dalam kode ini didapatkan melalui proses *Reverse Engineering* menggunakan alat analisis dinamis (Frida) dan statis (IDA Pro).

### 1. Fungsi Validasi Lisensi (`0x409B04`)
* **Tujuan:** Memaksa fungsi pembanding lisensi untuk selalu mengembalikan nilai "Sukses".
* **Logika Asli:** Fungsi ini melakukan komparasi string antara input user dengan serial yang dihasilkan algoritma. Jika tidak cocok, fungsi mengembalikan nilai `0` ke register `EAX`.
* **Modifikasi (Patch):** Kita menimpa instruksi awal fungsi dengan:
    - `MOV EAX, 1` (Mengatur status sukses)
    - `RET` (Keluar dari fungsi)
* **Byte Code (Opcode):** `B8 01 00 00 00 C3`

### 2. Registration Flag (`0x1358071`)
* **Tujuan:** Mengubah status aktivasi internal aplikasi secara instan.
* **Logika Asli:** Ini adalah variabel global (Boolean) yang diperiksa aplikasi saat *startup* untuk menentukan apakah akan memunculkan jendela "About/Register" atau tidak.
* **Modifikasi (Patch):** Kita langsung menuliskan nilai `1` (True) ke alamat ini sesaat setelah aplikasi dimuat.

---

## 🛠 Metodologi Riset (Cara Mencari Alamat)

Jika aplikasi diperbarui dan alamat memori berubah, ikuti panduan riset ini:

### A. Analisis Dinamis dengan Frida
Gunakan skrip `Interceptor.attach` pada alamat fungsi yang dicurigai sebagai pembanding. 
- Cari fungsi yang memiliki dua argumen pointer string di register `EAX` dan `EDX`.
- Jika salah satu string adalah serial palsu yang kamu masukkan, maka itu adalah fungsi targetnya.



### B. Analisis Statis (IDA Pro / Ghidra)
- Cari *Strings* seperti `"Invalid License"` atau `"Registered to:"`.
- Lihat *Cross-References* (Xrefs) dari string tersebut untuk menemukan fungsi yang mengontrol alur percabangan (`JZ` / `JNZ`).

### C. Memory Scanning (Cheat Engine)
- Scan nilai `0` (byte) saat aplikasi masih Trial.
- Gunakan Loader/Frida untuk memaksa status menjadi Registered.
- Cari alamat yang berubah nilainya menjadi `1`. Alamat tersebut biasanya adalah **Registration Flag**.

---

## 🚀 Cara Penggunaan

1. **Persiapan:** Pastikan Visual Basic 6.0 terinstall di sistem kamu.
2. **Setup:** Letakkan file `3dconverter.exe` di folder yang sama dengan project VB6 ini.
3. **Konfigurasi:** Jika ingin mengubah nama user, ganti variabel `UserName` di dalam kode `Module1.bas`.
4. **Compile:** Klik menu **File > Make Project1.exe**.
5. **Jalankan:** Gunakan file `.exe` hasil compile tadi untuk membuka aplikasi.

---

## ⚠️ Informasi Penting

- **Hak Akses:** Loader membutuhkan hak akses **Administrator** untuk menulis ke memori proses lain (`WriteProcessMemory`).
- **Antivirus:** Karena melakukan injeksi memori, beberapa antivirus mungkin memberikan peringatan *False Positive*. Hal ini wajar untuk sebuah loader/patcher.
- **Integritas File:** Metode ini 100% aman bagi file asli. Jika ingin mengembalikan aplikasi ke kondisi semula, cukup hapus loader-nya dan jalankan aplikasi secara normal.

---

## 👨‍💻 Tech Stack
- **Language:** Visual Basic 6.0 (VB6)
- **API:** Windows API (Kernel32.dll)
- **Debugger:** Frida, x64dbg
- **Disassembler:** IDA Pro