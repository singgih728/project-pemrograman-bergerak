# Panduan StokKu: dari Nol sampai Jalan di Windows dan APK di HP

Isi paket: folder `lib/` (kode aplikasi) dan panduan ini. Kode ditulis untuk Flutter versi stabil terbaru. Catatan jujur: kode ini belum pernah dikompilasi oleh saya (tidak ada Flutter di lingkungan saya), jadi kalau ada error saat `flutter run`, salin pesan errornya ke Claude dan kita perbaiki bersama.

Penyimpanan data memakai `shared_preferences` (data JSON lokal), bukan SQLite, supaya langsung jalan di Windows, Android, dan web tanpa pengaturan tambahan. Barang dan transaksi yang Anda masukkan disimpan di perangkat/browser yang sama dan tetap ada setelah aplikasi ditutup. Data tidak disinkronkan antar perangkat. Jangan menghapus data aplikasi atau penyimpanan browser jika ingin mempertahankan data; fitur pencadangan belum tersedia.

Instalasi baru dimulai dengan daftar barang dan transaksi kosong—aplikasi tidak lagi mengisi data contoh. Data lama yang sudah tersimpan tetap dipertahankan agar data pengguna tidak terhapus otomatis. Jika data tersimpan tidak dapat dibaca, aplikasi menampilkan pesan dan tidak menimpanya dengan data baru.

---

## Tahap 1. Pasang alat (sekali saja)

1. **Git for Windows**: https://git-scm.com/download/win (pilih pengaturan bawaan).
2. **Flutter SDK**: ikuti https://docs.flutter.dev/get-started/install/windows . Ekstrak ke `C:\src\flutter` (jangan di folder yang butuh izin admin, misalnya Program Files). Tambahkan `C:\src\flutter\bin` ke **PATH** (Edit environment variables, Path, New).
3. **Visual Studio 2022 Community** (bukan VS Code): https://visualstudio.microsoft.com/ . Saat instalasi centang workload **Desktop development with C++**. Ini wajib untuk menjalankan aplikasi di Windows.
4. **Android SDK tanpa Android Studio** (hanya alat baris perintah):
   1. Pasang **JDK 17**: buka PowerShell lalu jalankan `winget install EclipseAdoptium.Temurin.17.JDK`. Atau unduh dari https://adoptium.net . Saat instalasi, aktifkan opsi **Set JAVA_HOME variable**. Cek dengan `java -version`.
   2. Unduh **Command line tools only** (file zip untuk Windows) dari https://developer.android.com/studio#command-line-tools-only .
   3. Buat folder `C:\Android\cmdline-tools\latest`, lalu ekstrak isi zip ke situ sampai terbentuk `C:\Android\cmdline-tools\latest\bin\sdkmanager.bat`. Nama folder **latest** wajib persis begitu.
   4. Atur variabel lingkungan: buat **ANDROID_HOME** = `C:\Android`, lalu tambahkan dua baris ini ke **Path**: `C:\Android\cmdline-tools\latest\bin` dan `C:\Android\platform-tools`. Tutup dan buka lagi PowerShell.
   5. Pasang komponen yang dibutuhkan:
      ```
      sdkmanager --licenses
      sdkmanager "platform-tools" "platforms;android-36" "build-tools;36.0.0"
      ```
      Jika nanti `flutter build apk` meminta versi platform atau build-tools lain, pesan errornya menyebut nama persisnya. Pasang dengan `sdkmanager "nama-yang-diminta"` lalu ulangi build.
   6. Beri tahu Flutter lokasinya:
      ```
      flutter config --android-sdk C:\Android
      ```
      Jika `flutter doctor` mengeluh soal Java, tambahkan `flutter config --jdk-dir "<folder JDK 17>"` (biasanya di `C:\Program Files\Eclipse Adoptium\jdk-17...`).
5. **VS Code** + ekstensi **Flutter** (otomatis memasang ekstensi Dart).
6. Buka **PowerShell** baru, lalu jalankan:
   ```
   flutter doctor --android-licenses
   flutter doctor -v
   ```
   Tekan `y` untuk semua lisensi. Targetnya tanda centang hijau untuk Flutter, Windows, dan Android toolchain. Baris **Android Studio** boleh tidak ada (not installed): itu hanya peringatan dan tidak menghalangi build. Kalau ada tanda silang, ikuti petunjuk yang ditampilkan `flutter doctor`.
7. **Developer Mode Windows** (dibutuhkan plugin): jalankan `start ms-settings:developers` lalu aktifkan **Developer Mode**.

## Tahap 2. Buat proyek dan masukkan kode

```
cd C:\
mkdir projek
cd projek
flutter create --org com.contoh --platforms=android,windows stokku
cd stokku
flutter pub add provider shared_preferences intl google_fonts
code .
```

Lalu di VS Code:
1. **Hapus folder `lib` bawaan** (klik kanan, Delete), kemudian salin folder `lib` dari paket ini ke dalam proyek `stokku` (hasilnya `stokku\lib\main.dart`, `stokku\lib\screens\...`, dst).
2. **Hapus file `test\widget_test.dart`** (file bawaan itu memanggil kelas yang sudah tidak ada).

Susunan akhirnya:
```
lib/
  main.dart            titik awal, tema, provider
  theme.dart           warna dan font (mode terang dan gelap)
  models.dart          Product dan Tx
  state.dart           logika bisnis, simpan dan muat data lokal
  utils.dart           format Rupiah, tanggal, angka
  screens/             splash, shell, beranda, barang, riwayat, laporan
  widgets/             komponen umum dan panel form (sheets)
```

## Tahap 3. Jalankan di Windows

```
flutter run -d windows
```
Build pertama memakan waktu beberapa menit. Aplikasi tampil dengan lebar mirip HP di tengah jendela. Di VS Code Anda juga bisa memilih perangkat **Windows (windows-x64)** di pojok kanan bawah lalu menekan **F5**.

Saat aplikasi berjalan, tekan `r` di terminal untuk hot reload setelah mengedit kode.

## Tahap 3.5. Jalankan versi web

Untuk mencoba aplikasi di browser, jalankan dari folder proyek:
```
flutter run -d chrome
```

Jangan membuka `build\web\index.html` dengan klik ganda (`file://`); Flutter Web perlu dijalankan melalui server HTTP. Untuk rilis, jalankan `flutter build web`, lalu unggah seluruh isi `build\web` ke hosting web statis.

## Tahap 4. Jalankan di HP Android (kabel USB)

1. Di HP: **Pengaturan, Tentang ponsel**, ketuk **Nomor build** 7 kali sampai muncul "Anda sekarang developer".
2. **Pengaturan, Opsi developer**, aktifkan **USB debugging**.
3. Sambungkan HP ke laptop dengan kabel data, pilih **Izinkan** pada pop-up "Allow USB debugging", dan pilih mode **Transfer file** bila diminta.
4. Cek HP terbaca:
   ```
   flutter devices
   ```
5. Jalankan:
   ```
   flutter run -d <id-perangkat-dari-daftar>
   ```

## Tahap 5. Siapkan agar font tampil di APK

Font diunduh dari internet saat pertama kali dibuka, dan versi rilis Android belum punya izin internet. Buka `android\app\src\main\AndroidManifest.xml` dan tambahkan baris ini **di atas** tag `<application`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
```
Di tag `<application` yang sama, ubah `android:label` menjadi `"StokKu"` agar nama aplikasi di HP benar.

## Tahap 6. Buat APK

```
flutter build apk --release
```
Hasilnya di:
```
build\app\outputs\flutter-apk\app-release.apk
```
Pindahkan file itu ke HP (kabel, WhatsApp ke diri sendiri, atau Google Drive), buka, lalu izinkan **instal dari sumber tidak dikenal** bila diminta. APK ini ditandatangani dengan kunci debug sehingga cukup untuk dipakai pribadi dan dikumpulkan sebagai tugas, tetapi belum untuk Google Play. Untuk ukuran lebih kecil: `flutter build apk --split-per-abi` (pakai berkas `app-arm64-v8a-release.apk` untuk HP modern).

## Masalah umum

| Gejala | Solusi |
|---|---|
| `flutter` tidak dikenali | PATH belum benar. Tutup dan buka lagi PowerShell, cek `C:\src\flutter\bin` ada di PATH. |
| Windows: "Building with plugins requires symlink support" | Aktifkan Developer Mode (Tahap 1 langkah 7). |
| `flutter doctor` menandai Visual Studio | Pasang workload **Desktop development with C++**. |
| HP tidak muncul di `flutter devices` | Ganti kabel (harus kabel data), aktifkan USB debugging, pilih mode Transfer file. |
| Error lisensi Android | Jalankan `flutter doctor --android-licenses` dan `sdkmanager --licenses`. |
| `sdkmanager` tidak dikenali | Folder harus `C:\\Android\\cmdline-tools\\latest\\bin`, dan Path sudah ditambahkan (buka PowerShell baru). |
| Gradle: "SDK location not found" atau JDK error | Cek `ANDROID_HOME` dan `JAVA_HOME`, pastikan memakai JDK 17. |
| Error di kode (tanda merah) | Salin pesan lengkap dari terminal ke Claude. |
| Font tampil polos di HP | Pastikan izin INTERNET sudah ditambahkan (Tahap 5) dan HP online saat pertama dibuka. |

## Uji cepat setelah aplikasi jalan

1. Tambah barang dengan stok awal 10, lalu cek Riwayat mencatat "Stok awal".
2. Stok keluar 11 harus ditolak dengan pesan jelas.
3. Stok keluar 3 membuat stok menjadi 7.
4. SKU yang sama harus ditolak.
5. Nonaktifkan barang: hilang dari daftar, riwayat lama tetap ada.
6. Ganti mode gelap di Pengaturan (ketuk avatar di Beranda).

## Pengembangan berikutnya (minta ke Claude satu per satu)

- Migrasi penyimpanan ke basis data lokal SQLite (`sqflite` untuk Android dan `sqflite_common_ffi` untuk Windows).
- Foto produk dengan `image_picker`.
- Ekspor PDF dan Excel dengan paket `pdf` dan `excel`.
- Grafik dengan `fl_chart`, notifikasi stok menipis, scan barcode.
