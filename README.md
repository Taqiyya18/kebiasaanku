# KebiasaanKu — Habit Tracker (Proyek Akhir Soal F)

Aplikasi pelacak kebiasaan harian (*Habit Tracker*) berbasis Flutter untuk membantu mahasiswa membangun kebiasaan belajar, olahraga, dan tidur teratur dengan centang harian, hitungan beruntun (*streak*), statistik mingguan, kutipan motivasi (REST API), penyimpanan lokal *offline-first* (SQLite & `shared_preferences`), serta integrasi Firebase (Authentication, Cloud Firestore + Security Rules, dan FCM).

## Fitur Utama
- **Autentikasi & Profil (Firebase Auth + AuthGate):** Registrasi, login email/password, sesi persisten, lupa kata sandi, dan edit profil.
- **Pelacakan Kebiasaan Harian:** Tambah, edit, hapus kebiasaan (nama, kategori, target/minggu, jam pengingat) & centang harian satu ketukan.
- **Streak & Statistik Mingguan:** Hitungan *current streak*, *longest streak*, kalender riwayat 28 hari, grafik batang aktivitas 7 hari, dan persentase konsistensi mingguan.
- **Motivasi (REST API):** `GET` kutipan motivasi (`https://dummyjson.com/quotes/random` & `/quotes?limit=15`) + pencarian lokal, serta operasi tulis `POST` refleksi (`https://jsonplaceholder.typicode.com/posts`) dengan draf offline.
- **Offline-First & Sinkronisasi:** Cache kebiasaan & riwayat centang di SQLite (`kebiasaanku.db`), preferensi tema/pengingat/kutipan terakhir di `shared_preferences`, serta sinkronisasi ke Firestore saat online.
- **Notifikasi Pengingat (FCM):** Izin notifikasi, penyimpanan `fcmToken`, *SnackBar* saat *foreground*, dan *notification tray* saat *background* / *terminated*.

## Struktur Data
- **Firestore:**
  - `users/{uid}` (`name`, `nim`, `email`, `age`, `role`, `fcmToken`, `createdAt`)
  - `users/{uid}/habits/{habitId}` (`name`, `category`, `targetPerWeek`, `reminderTime`, `updatedAt`)
  - `users/{uid}/habit_logs/{logId}` (`habitId`, `date`, `completed`, `updatedAt`)
- **SQLite (`kebiasaanku.db`):**
  - `habits_cache`, `habit_logs` (`synced` 0/1), `draft_posts` (`synced` 0/1)
- **Security Rules:** Tersedia di `firestore.rules`.

## Cara Menjalankan Aplikasi
1. Install dependensi:
   ```bash
   flutter pub get
   ```
2. Hubungkan project Firebase Anda melalui FlutterFire CLI:
   ```bash
   flutterfire configure
   ```
   Lalu aktifkan `DefaultFirebaseOptions.currentPlatform` pada `lib/main.dart`, aktifkan **Email/Password** di Firebase Authentication, buat **Firestore Database**, dan publikasikan `firestore.rules`.
3. Jalankan aplikasi:
   ```bash
   flutter run
   ```

## Cara Menjalankan Pengujian & Quality Gate
```bash
flutter analyze
flutter test -r expanded
flutter test --coverage
flutter test integration_test/app_test.dart -d <id_perangkat> -r expanded
```
Untuk membangun APK & AAB release setelah menyiapkan `android/key.properties`:
```powershell
powershell -ExecutionPolicy Bypass -File tool/release.ps1
```
