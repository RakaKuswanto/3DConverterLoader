function forceRegister() {
    const base = Process.getModuleByName("3dconverter.exe").base;
    
    // Alamat fungsi pembanding lisensi
    const fCompare = base.add(0x9B04);

    Interceptor.attach(fCompare, {
        onLeave: function (retval) {
            // sub_409B04 biasanya mengembalikan 0 jika salah, 1 jika benar (atau sebaliknya)
            // Kita paksa return value-nya menjadi 1 (True)
            console.log("[!] Mendeteksi pengecekan lisensi... Memaksa hasil: VALID");
            retval.replace(1); 
        }
    });

    // Kita juga perlu mematikan potensi pembagian dengan nol (Division by Zero)
    // yang kita temukan di fungsi utama 0x7D8878
    // (Jika ada error division by zero setelah klik OK, kita akan tangani di sini)

    console.log("[+] System Ready. Masukkan NAMA & SERIAL BEBAS, lalu klik OK.");
}

forceRegister();