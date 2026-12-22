# Product Requirements Document (PRD)
## KebiasaanKu — Aplikasi Pelacak Kebiasaan Harian (Habit Tracker)

**Versi Dokumen:** 1.0.0  
**Referensi Modul:** Modul Praktikum Pemrograman Mobile (BAB VII–XIV) — **Soal F: KebiasaanKu (Habit Tracker)**  
**Platform Target:** Android (Flutter Stable & Dart)  
**Tanggal:** 2026  

---

## 1. Ringkasan Eksekutif & Latar Belakang

### 1.1. Masalah
Mahasiswa sering kesulitan membangun dan mempertahankan kebiasaan positif yang konsisten—seperti belajar rutin, berolahraga, dan tidur teratur—karena tidak adanya pencatatan harian yang praktis, kurangnya visibilitas progres (streak & capaian mingguan), serta tidak adanya pengingat berkala.

### 1.2. Solusi
**KebiasaanKu** adalah aplikasi mobile Android berbasis Flutter yang membantu mahasiswa membuat daftar kebiasaan harian, melakukan centang harian (*daily check-in*), memantau hitungan beruntun (*streak*) dan statistik mingguan, mendapatkan kutipan motivasi harian dari REST API, serta menerima pengingat melalui Firebase Cloud Messaging (FCM). Aplikasi dirancang dengan arsitektur **offline-first** (SQLite + `shared_preferences`) yang tersinkronisasi secara realtime dengan **Cloud Firestore** per pengguna.

### 1.3. Ruang Lingkup (Kesesuaian Modul Proyek Akhir BAB XIV)
Dokumen ini dirancang agar memenuhi **100% Persyaratan Khusus Soal F (Subbab 14.4.6)** dan **Persyaratan Teknis Minimum (Tabel 14.2)** dari Praktikum 6 hingga Praktikum 12:
- **Praktikum 6:** Navigasi multi-halaman (≥ 6 halaman), `BottomNavigationBar` + `Drawer`, passing object model via constructor.
- **Praktikum 7:** State management `Provider` (`MultiProvider`, ≥ 2 `ChangeNotifier`, penggunaan tepat `watch`/`select`/`read`/`Consumer`/`Selector`).
- **Praktikum 8:** Konsumsi REST API (service terpisah, `fromJson`/`toJson`, minimal 1 `GET` dan 1 operasi tulis `POST`, penanganan loading/error/kosong/timeout dengan `FutureBuilder`).
- **Praktikum 9:** Penyimpanan lokal (`shared_preferences` ≥ 2 preferensi, SQLite ≥ 2 tabel CRUD *parameterized query*, pola offline-first & sinkronisasi).
- **Praktikum 10:** Firebase (`Authentication` + `AuthGate`, `Cloud Firestore` realtime `StreamBuilder` per `uid`, `Security Rules` tervalidasi, `FCM` foreground/background/terminated).
- **Praktikum 11:** Pengujian & Debugging (`flutter analyze` bersih, ≥ 8 unit test, ≥ 4 widget test, ≥ 1 integration test, observasi 4 panel Flutter DevTools).
- **Praktikum 12:** Build & Deployment (App icon, splash screen, versi `1.0.0+1`, keystore latihan, signing release, APK & AAB release, skrip quality gate).

---

## 2. Target Pengguna & User Stories

### 2.1. Persona Utama
- **Nama:** Mahasiswa Aktif (18–24 tahun)
- **Kebutuhan:** Ingin membangun rutinitas belajar, olahraga, dan tidur teratur di tengah jadwal kuliah yang padat, tetap bisa mencentang kebiasaan saat tidak ada sinyal (offline), dan melihat progres mingguan secara visual.

### 2.2. Daftar User Stories (10 User Stories — Syarat Minimal: 8)

| ID | Sebagai... | Saya ingin... | Agar... |
| :--- | :--- | :--- | :--- |
| **US-01** | Mahasiswa baru | Mendaftar akun menggunakan nama, NIM, email, dan kata sandi | Data kebiasaan saya tersimpan aman di akun pribadi dan tidak tercampur dengan pengguna lain. |
| **US-02** | Pengguna terdaftar | Masuk dengan email dan kata sandi, tetap login saat aplikasi dibuka ulang, serta mereset kata sandi bila lupa | Saya tidak perlu login berulang kali setiap hari dan dapat memulihkan akses akun. |
| **US-03** | Pengguna | Menambah, mengubah, dan menghapus kebiasaan (nama, kategori, target/minggu, jam pengingat) | Saya dapat menyesuaikan rutinitas belajar, olahraga, dan tidur sesuai jadwal saya. |
| **US-04** | Pengguna | Mencentang (atau membatalkan centang) kebiasaan hari ini dengan satu ketukan | Pencatatan harian terasa cepat dan memuaskan. |
| **US-05** | Pengguna | Melihat hitungan beruntun (*current streak* & *best streak*) serta riwayat centang pada halaman detail kebiasaan | Saya termotivasi untuk tidak memutus rantai kebiasaan baik saya. |
| **US-06** | Pengguna | Melihat statistik capaian mingguan (grafik 7 hari & persentase terhadap target mingguan) | Saya dapat mengevaluasi konsistensi saya setiap minggu. |
| **US-07** | Pengguna | Melihat kutipan motivasi harian di beranda dan membagikan/mengirim catatan motivasi ke komunitas (REST API) | Saya mendapat dorongan semangat setiap membuka aplikasi. |
| **US-08** | Pengguna saat offline | Tetap melihat daftar kebiasaan, kutipan terakhir, dan melakukan centang harian tanpa internet, lalu menyinkronkannya saat online | Aktivitas pencatatan tidak terhenti saat jaringan kampus/kos sedang bermasalah. |
| **US-09** | Pengguna | Menerima notifikasi pengingat melalui FCM (baik saat aplikasi terbuka, di latar belakang, maupun tertutup) | Saya tidak lupa menyelesaikan kebiasaan sesuai jam pengingat. |
| **US-10** | Pengguna | Mengubah mode gelap/terang, preferensi pengingat, profil pribadi, dan melihat status cache lokal di halaman Pengaturan | Tampilan nyaman di mata dan penyimpanan perangkat dapat saya kelola dengan mudah. |

---

## 3. Spesifikasi Fungsional & Pemetaan Halaman

Aplikasi terdiri dari **9 halaman utama** (melebihi syarat minimum 6 halaman):

| No | Nama Halaman | File | Fungsi Utama & Materi Terkait |
| :---: | :--- | :--- | :--- |
| 1 | **Welcome Page** | `pages/welcome_page.dart` | Branding aplikasi, ilustrasi singkat, tombol **Masuk** dan **Daftar**. |
| 2 | **Login Page** | `pages/login_page.dart` | Form email & password, auto-fill email terakhir (`shared_preferences`), tombol **Lupa kata sandi?**, link ke Register. |
| 3 | **Register Page** | `pages/register_page.dart` | Form registrasi (Nama, NIM, Email, Kata Sandi) dengan validator dan loading state, langsung masuk ke Home via `AuthGate`. |
| 4 | **Main Shell / Home Page** | `pages/home_page.dart` | `BottomNavigationBar` (Beranda, Statistik, Motivasi, Profil) + `Drawer`. Tab **Beranda** berisi: Kartu Kutipan Motivasi (API + fallback `shared_preferences`), Ringkasan Progres Hari Ini (circular/linear progress), Banner mode offline & badge sinkronisasi, Daftar Kebiasaan dengan tombol centang harian & badge *streak*. |
| 5 | **Habit Form Page** | `pages/habit_form_page.dart` | Tambah atau Edit kebiasaan (Nama, Kategori: Belajar/Olahraga/Tidur/Lainnya, Target per minggu 1–7, Jam Pengingat `TimePicker`, Warna/Ikon). Menerima `Habit?` opsional melalui constructor. |
| 6 | **Habit Detail Page** | `pages/habit_detail_page.dart` | Menerima objek `Habit` melalui **constructor (passing data)**. Menampilkan *Current Streak*, *Longest Streak*, progres target minggu ini, kalender/grid riwayat centang 30 hari terakhir, tombol Edit & Hapus. |
| 7 | **Statistics Page** | `pages/stats_page.dart` | Statistik mingguan: Total centang minggu ini, tingkat penyelesaian (%), grafik batang aktivitas 7 hari (Sen–Min), daftar pencapaian target per kebiasaan. |
| 8 | **Quotes / Motivasi Page** | `pages/quotes_page.dart` | Konsumsi REST API dengan `FutureBuilder` (loading, error + tombol Coba Lagi, kosong, data) untuk daftar kutipan motivasi + pencarian lokal, serta tombol **Kirim Refleksi/Kutipan** (request `POST` + fallback draf offline SQLite). |
| 9 | **Settings & Edit Profile** | `pages/settings_page.dart`, `pages/edit_profile_page.dart`, `pages/history_page.dart` | Edit nama & usia (email read-only), Mode Gelap (`ThemeState`), Preferensi Jam Pengingat Default (`shared_preferences`), Status cache SQLite & pending sync, Riwayat Aktivitas, dan Logout dengan dialog konfirmasi. |

### 3.1. Alur Navigasi (Navigation Flow)

```mermaid
flowchart TD
    A["main.dart + MultiProvider"] --> B["AuthGate (StreamBuilder authStateChanges)"]
    B -- "Belum Login" --> C["WelcomePage"]
    C --> D["LoginPage"]
    C --> E["RegisterPage"]
    D <--> E
    B -- "Sudah Login" --> F["HomePage (Main Shell)"]
    
    F --> G["Tab 1: Beranda (Habit List + Quote)"]
    F --> H["Tab 2: Statistik Mingguan"]
    F --> I["Tab 3: Motivasi (REST API)"]
    F --> J["Drawer Menu"]
    
    G -- "FAB (+)" --> K["HabitFormPage (Tambah)"]
    G -- "Tap Item (Passing Habit)" --> L["HabitDetailPage"]
    L -- "Tombol Edit (Passing Habit)" --> K2["HabitFormPage (Edit)"]
    I -- "FAB Kirim (POST)" --> M["CreateReflectionPage / Modal"]
    
    J --> N["EditProfilePage"]
    J --> O["HistoryPage (Riwayat Aktivitas)"]
    J --> P["SettingsPage (Tema, Pengingat, Cache)"]
    J -- "Logout + AlertDialog" --> B
```

---

## 4. Arsitektur Teknis & Struktur Data

### 4.1. Arsitektur Aplikasi
Mengikuti pola layered architecture sesuai modul praktikum:
- **UI Layer (`pages/`, `widgets/`):** Stateless/Stateful widgets, `StreamBuilder` (Firestore), `FutureBuilder` (REST API), `Consumer`/`Selector`/`context.select`/`context.read`.
- **State Layer (`state/`):**
  1. `AccountState extends ChangeNotifier`: Mengelola sesi Firebase Auth, profil Firestore, `fcmToken`, dan riwayat aktivitas (maks. 20 entri). Mendukung *Dependency Injection* (`AuthService`, `ProfileService`, `tokenProvider`) untuk unit test.
  2. `ThemeState extends ChangeNotifier`: Mengelola `ThemeMode` (Light/Dark) yang persisten via `SettingsStorage`.
  3. `HabitState extends ChangeNotifier`: Mengelola daftar kebiasaan, aksi centang harian (offline-first), kalkulasi *streak* & statistik mingguan, serta jumlah *pending sync* (`pendingSyncCount`).
- **Service & Repository Layer (`services/`, `messaging/`):**
  - `AuthService`: Wrapper Firebase Auth dengan `AuthUser` sederhana dan penerjemah pesan error `messageFor()`.
  - `ProfileService`: CRUD dokumen `users/{uid}` di Firestore.
  - `HabitService`: CRUD & realtime stream `users/{uid}/habits` dan `users/{uid}/logs` di Firestore.
  - `QuoteApiService`: Request HTTP `GET` kutipan motivasi (`dummyjson.com/quotes/random` & `/quotes?limit=15`) + request `POST` kirim catatan motivasi (`jsonplaceholder.typicode.com/posts`) dengan timeout 10 detik.
  - `HabitRepository`: Menggabungkan `HabitService` (Firestore) + `DatabaseHelper` (SQLite) untuk pola **offline-first** dan sinkronisasi log centang (`syncPendingLogs()`).
  - `MessagingService`: Inisialisasi FCM, izin notifikasi Android 13+, pengambilan `deviceToken`, listener foreground `onMessage`.
- **Storage Layer (`storage/`):**
  - `SettingsStorage`: `SharedPreferencesAsync` untuk preferensi ringan.
  - `DatabaseHelper`: Singleton `sqflite` (`kebiasaanku.db`).

### 4.2. Rancangan Struktur Data

#### A. Model Dart (`lib/models/`)
1. **`User` (`user.dart`):** `name`, `nim`, `email`, `age`, `role` (`copyWith`, `toMap`, `fromMap` — tanpa password).
2. **`Habit` (`habit.dart`):** `id` (String), `name` (String), `category` (String: Belajar/Olahraga/Tidur/Lainnya), `targetPerWeek` (int: 1–7), `reminderTime` (String: `"HH:mm"`), `colorHex` (int), `createdAt` (String/Timestamp). Metode: `copyWith`, `toMap`, `fromMap`.
3. **`HabitLog` (`habit_log.dart`):** `id` (String, format `"{habitId}_{yyyy-MM-dd}"`), `habitId` (String), `date` (String: `"yyyy-MM-dd"`), `completed` (bool), `synced` (bool, disimpan `0`/`1` di SQLite), `updatedAt` (String). Metode: `toMap`, `fromMap`.
4. **`Quote` (`quote.dart`):** `id` (int), `quote` (String), `author` (String). Metode: `fromJson`, `toJson`.
5. **`MotivationPost` (`motivation_post.dart`):** `id` (int?), `title` (String), `body` (String), `userId` (int), `synced` (bool). Metode: `fromJson`, `toJson`, `toMap`, `fromMap`.

#### B. Struktur Cloud Firestore
Seluruh data pengguna ditempatkan di bawah `users/{uid}` agar Security Rules sederhana, aman, dan tanpa indeks komposit rumit:

```text
users (collection)
  └── {uid} (document)
        ├── name: String
        ├── nim: String
        ├── email: String
        ├── age: int
        ├── role: String
        ├── fcmToken: String?
        ├── createdAt: Timestamp
        │
        ├── habits (subcollection)
        │     └── {habitId} (document)
        │           ├── name: String
        │           ├── category: String
        │           ├── targetPerWeek: int (1..7)
        │           ├── reminderTime: String ("07:00")
        │           ├── colorHex: int
        │           └── updatedAt: Timestamp
        │
        └── habit_logs (subcollection)
              └── {habitId}_{yyyy-MM-dd} (document)
                    ├── habitId: String
                    ├── date: String ("2026-12-22")
                    ├── completed: bool
                    └── updatedAt: Timestamp
```

#### C. Firestore Security Rules (Rancangan)
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid} {
      allow read, write: if request.auth != null && request.auth.uid == uid;

      match /habits/{habitId} {
        allow read, delete: if request.auth != null && request.auth.uid == uid;
        allow create, update: if request.auth != null
          && request.auth.uid == uid
          && request.resource.data.name is string
          && request.resource.data.name.size() > 0
          && request.resource.data.name.size() <= 80
          && request.resource.data.targetPerWeek is int
          && request.resource.data.targetPerWeek >= 1
          && request.resource.data.targetPerWeek <= 7;
      }

      match /habit_logs/{logId} {
        allow read, delete: if request.auth != null && request.auth.uid == uid;
        allow create, update: if request.auth != null
          && request.auth.uid == uid
          && request.resource.data.habitId is string
          && request.resource.data.date is string
          && request.resource.data.completed is bool;
      }
    }
  }
}
```

#### D. Struktur Database Lokal SQLite (`kebiasaanku.db` — 3 Tabel)
1. **Tabel `habits_cache`**: Menyimpan salinan daftar kebiasaan agar tampil saat offline.
   - `id TEXT PRIMARY KEY`, `name TEXT NOT NULL`, `category TEXT NOT NULL`, `target_per_week INTEGER NOT NULL`, `reminder_time TEXT NOT NULL`, `color_hex INTEGER NOT NULL`, `updated_at TEXT NOT NULL`
2. **Tabel `habit_logs`**: Menyimpan riwayat centang harian dan status sinkronisasi.
   - `id TEXT PRIMARY KEY` (`{habitId}_{yyyy-MM-dd}`), `habit_id TEXT NOT NULL`, `date TEXT NOT NULL`, `completed INTEGER NOT NULL`, `synced INTEGER NOT NULL DEFAULT 0`, `updated_at TEXT NOT NULL`
3. **Tabel `draft_posts`**: Menyimpan catatan motivasi (operasi tulis `POST`) yang gagal terkirim saat offline.
   - `id INTEGER PRIMARY KEY AUTOINCREMENT`, `title TEXT NOT NULL`, `body TEXT NOT NULL`, `created_at TEXT NOT NULL`, `synced INTEGER NOT NULL DEFAULT 0`

#### E. Preferensi Lokal (`shared_preferences` — 5 Kunci)
1. `dark_mode` (`bool`) — Mode gelap/terang.
2. `last_email` (`String`) — Email terakhir saat login.
3. `last_quote_text` (`String`) & `last_quote_author` (`String`) — Cache kutipan motivasi terakhir.
4. `reminder_enabled` (`bool`) — Status aktif pengingat harian.
5. `default_reminder_time` (`String`) — Jam pengingat default (mis. `"20:00"`).

### 4.3. Logika Inti: Perhitungan Streak & Statistik Mingguan
- **Current Streak:** Dihitung mundur dari hari ini (`today`). Jika hari ini sudah dicentang, mulai hitung dari `today`; jika hari ini belum dicentang, mulai cek dari `yesterday`. Tambahkan `+1` untuk setiap tanggal berturut-turut dengan `completed == true` hingga menemukan hari yang terlewat.
- **Longest Streak:** Mengurutkan semua tanggal unik dengan `completed == true` secara menaik, lalu mencari rangkaian tanggal berurutan terpanjang.
- **Statistik Mingguan:** Mengambil rentang 7 hari terakhir (atau Senin–Minggu minggu berjalan), menghitung jumlah centang per hari untuk grafik batang, serta rasio `jumlahCentangMingguIni / targetPerWeek` untuk tiap kebiasaan.

---

## 5. Rancangan Desain UI/UX (Design System & Wireframe)

### 5.1. Arah Visual & Karakteristik Desain
Aplikasi mengusung gaya **Minimalist Monochrome + Blue Accent** — bersih, tajam, kontras tinggi, minim distraksi, dengan aksen biru elektrik lembut untuk interaksi utama, serta dukungan penuh **Light Mode** dan **Dark Mode** berbasis Material 3.

### 5.2. Palet Warna (Color Tokens)

| Token | Light Mode | Dark Mode | Kegunaan |
| :--- | :--- | :--- | :--- |
| **Primary (Accent Blue)** | `#2563EB` | `#60A5FA` | Tombol utama, status centang aktif, grafik, tab aktif |
| **Primary Soft** | `#EFF6FF` | `#1E3A5F` | Latar chip aktif, highlight kartu kutipan, badge |
| **Background** | `#F8FAFC` | `#09090B` | Latar belakang layar utama |
| **Surface / Card** | `#FFFFFF` | `#18181B` | Permukaan kartu, input field, bottom bar |
| **Border / Divider** | `#E4E4E7` | `#27272A` | Garis tepi kartu, input border, divider tipis |
| **Text Primary** | `#09090B` | `#FAFAFA` | Judul, nama kebiasaan, angka statistik utama |
| **Text Secondary** | `#71717A` | `#A1A1AA` | Subjudul, jam pengingat, label sekunder |
| **Streak Accent** | `#2563EB` / `#09090B` | `#60A5FA` / `#FAFAFA` | Badge *Streak* beruntun & pencapaian |
| **Error / Offline** | `#DC2626` / `#52525B` | `#F87171` / `#A1A1AA` | Validasi form & banner mode offline |

**Warna Kategori Kebiasaan (Monochrome + Blue Accent):**
- **Belajar:** Blue Accent (`#2563EB`)
- **Olahraga:** Slate Dark (`#18181B`)
- **Tidur:** Steel Blue (`#3B82F6`)
- **Lainnya:** Neutral Gray (`#52525B`)

### 5.3. Tipografi & Spacing
- **Font Family:** `Plus Jakarta Sans` atau `Inter` (fallback: sistem Roboto / Material 3 default).
- **Skala Tipografi:**
  - Headline / Sapaan: `24sp` Bold
  - Section Title: `18sp` SemiBold
  - Habit Card Title: `16sp` SemiBold
  - Body / Quote: `14sp` Regular
  - Caption / Badge: `12sp` Medium
- **Spacing & Radius:** Grid dasar `8dp`, padding layar `16dp`, jarak antar kartu `12dp`, border radius kartu `16dp`, border radius tombol/input `12dp`.

### 5.4. Blueprint Wireframe (6 Layar Utama — Syarat Minimal: 5)

#### Screen 1: Welcome Page
- **Atas:** Logo KebiasaanKu + Ilustrasi kebiasaan harian (minimalis).
- **Tengah:** Judul *"Bangun Kebiasaan Baik, Satu Hari Sekali"*, subjudul singkat.
- **Bawah:** Tombol Primary penuh **Mulai / Daftar** + Tombol Outlined **Masuk**.

#### Screen 2: Login & Register Page
- **Header:** Tombol kembali, judul halaman, subjudul ramah.
- **Form:** Input ber-border (`OutlineInputBorder`, radius 12dp) dengan ikon prefix & toggle visibilitas password.
- **Aksi:** Tombol **Lupa kata sandi?** (di Login), tombol Submit lebar penuh dengan `CircularProgressIndicator` saat loading, tautan beralih antar Login/Register.

#### Screen 3: Home Page (Beranda Harian)
- **AppBar:** Sapaan *"Halo, [Nama]"*, tanggal hari ini, Chip/Badge jumlah aktivitas atau tombol Sinkronisasi (muncul saat ada pending offline).
- **Banner (Kondisional):** `MaterialBanner` saat offline (*"Mode offline: data tersimpan di perangkat"*).
- **Kartu Motivasi:** Kartu lembut beraksen Primary berisi kutipan motivasi harian dari API (`dummyjson.com`) + nama penulis + tombol refresh kecil.
- **Ringkasan Hari Ini:** Kartu progres berisi *"3 dari 5 kebiasaan selesai hari ini"* + `LinearProgressIndicator` + total streak tertinggi (ikon api 🔥).
- **Daftar Kebiasaan:** Kartu-kartu kebiasaan (`ListView`):
  - Kiri: Ikon kategori berwarna.
  - Tengah: Nama kebiasaan, chip jam pengingat (`07:00`), chip streak (`🔥 5 hari`).
  - Kanan: Tombol centang bulat besar (animasi hijau saat selesai).
- **FAB:** `+ Kebiasaan` (`FloatingActionButton.extended`).
- **BottomNavigationBar:** Beranda | Statistik | Motivasi | Pengaturan.

#### Screen 4: Habit Detail Page
- **AppBar:** Nama kebiasaan + tombol Edit & Hapus.
- **Kartu Metrik (2 Kolom):** *Streak Saat Ini* (🔥 X hari) & *Streak Terpanjang* (🏆 Y hari).
- **Kartu Target Mingguan:** Progress bar *"4 / 5 hari minggu ini"* + jam pengingat.
- **Kalender Riwayat 30 Hari:** Grid kotak-kotak 7 kolom (seperti *contribution heatmap*) menandai hari selesai (hijau) vs belum (abu-abu), bisa diketuk untuk toggle tanggal tertentu.

#### Screen 5: Statistics Page (Statistik Mingguan)
- **Kartu Ringkasan:** Persentase konsistensi minggu ini (mis. `82%`), total centang minggu ini, kebiasaan paling konsisten.
- **Grafik Batang 7 Hari (Sen–Min):** Custom bar chart ringan tanpa library berat (atau `fl_chart`) menampilkan jumlah kebiasaan selesai per hari.
- **Breakdown per Kebiasaan:** Daftar setiap kebiasaan dengan progress bar terhadap target mingguannya.

#### Screen 6: Motivasi (REST API) & Pengaturan
- **Motivasi:** Kolom pencarian lokal di atas, daftar kartu kutipan dari API (`FutureBuilder` + `RefreshIndicator`), dan FAB **Kirim Refleksi** (membuka form `POST` + dukungan draf offline).
- **Pengaturan:** Switch Mode Gelap, Switch Pengingat & Jam Default, Kartu Status Penyimpanan Lokal (jumlah kebiasaan di cache, jumlah log belum tersinkron, jumlah draf), tombol **Sinkronkan Sekarang**, **Hapus Cache**, dan **Keluar**.

---

## 6. Struktur Folder Proyek (Sesuai Subbab 14.6)

```text
kebiasaanku/
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart
│   ├── auth_gate.dart
│   ├── theme/
│   │   └── app_theme.dart            # AppColors, Light & Dark ThemeData
│   ├── models/
│   │   ├── user.dart
│   │   ├── habit.dart
│   │   ├── habit_log.dart
│   │   ├── quote.dart
│   │   └── motivation_post.dart
│   ├── state/
│   │   ├── account_state.dart        # ChangeNotifier 1
│   │   ├── theme_state.dart          # ChangeNotifier 2
│   │   └── habit_state.dart          # ChangeNotifier 3
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── profile_service.dart
│   │   ├── habit_service.dart        # Firestore CRUD & Stream
│   │   ├── habit_repository.dart     # Offline-first (Firestore + SQLite)
│   │   └── quote_api_service.dart    # REST API GET & POST
│   ├── storage/
│   │   ├── settings_storage.dart     # SharedPreferencesAsync
│   │   └── database_helper.dart      # SQLite (sqflite)
│   ├── messaging/
│   │   └── messaging_service.dart    # FCM setup & token
│   ├── pages/
│   │   ├── welcome_page.dart
│   │   ├── login_page.dart
│   │   ├── register_page.dart
│   │   ├── home_page.dart
│   │   ├── habit_form_page.dart
│   │   ├── habit_detail_page.dart
│   │   ├── stats_page.dart
│   │   ├── quotes_page.dart
│   │   ├── create_motivation_page.dart
│   │   ├── edit_profile_page.dart
│   │   ├── history_page.dart
│   │   └── settings_page.dart
│   └── widgets/
│       ├── habit_card.dart
│       ├── quote_banner_card.dart
│       └── weekly_bar_chart.dart
├── test/
│   ├── helpers/
│   │   └── fakes.dart
│   ├── unit/
│   │   ├── models_test.dart
│   │   ├── streak_calculator_test.dart
│   │   ├── auth_messages_test.dart
│   │   ├── account_state_test.dart
│   │   ├── theme_state_test.dart
│   │   └── habit_repository_test.dart
│   └── widget/
│       ├── register_page_test.dart
│       ├── edit_profile_page_test.dart
│       ├── home_page_test.dart
│       └── habit_form_page_test.dart
├── integration_test/
│   └── app_test.dart
├── tool/
│   └── release.ps1
├── assets/
│   └── icon/
│       ├── app_icon.png
│       └── splash.png
└── README.md
```

---

## 7. Rencana Pengujian & Quality Gate (Praktikum 11 & 12)

### 7.1. Target Automated Testing
- **Static Analysis:** `flutter analyze` → `No issues found!`.
- **Unit Tests (Target: ≥ 12 test cases — Syarat min. 8):**
  1. Serialisasi `User`, `Habit`, `HabitLog`, `Quote` (`toMap`/`fromMap`/`fromJson`/`toJson`).
  2. Kalkulasi *Current Streak* & *Longest Streak* (termasuk edge case: hari ini belum centang tapi kemarin centang, rantai putus, log kosong).
  3. `AuthService.messageFor()` untuk seluruh kode error Firebase.
  4. `AccountState` (register, login, logout, updateProfile, batas 20 aktivitas).
  5. `ThemeState` (load & setDark).
  6. `HabitRepository` offline-first (online load, offline dengan cache, centang offline -> pending -> sync berhasil/gagal).
- **Widget Tests (Target: ≥ 4 file — Syarat min. 4):**
  1. `register_page_test.dart` (validasi form kosong, submit valid, email duplikat).
  2. `edit_profile_page_test.dart` (pre-fill data, validasi usia, simpan).
  3. `home_page_test.dart` (tampil daftar kebiasaan, toggle centang harian, dialog logout & switch mode gelap).
  4. `habit_form_page_test.dart` (validasi nama kosong, tambah kebiasaan baru).
- **Integration Test (1 file):**
  - `integration_test/app_test.dart`: End-to-end Welcome → Register → Tambah Kebiasaan → Centang Harian → Logout → Kembali ke Welcome.

### 7.2. Rencana Build & Release
- **Application ID:** `id.ac.ith.kebiasaanku` (atau sesuai ketentuan kelas).
- **Version:** `1.0.0+1`.
- **Security:** `android/key.properties` dan `*.jks` wajib terdaftar di `.gitignore` dan diverifikasi dengan `git check-ignore`.
- **Quality Gate Script (`tool/release.ps1`):** Menjalankan `flutter analyze` → `flutter test` → `flutter build apk --release` & `flutter build appbundle --release`.

---

## 8. Roadmap Pelaksanaan (Mengikuti Tabel 14.1)

| Tahap | Fokus | Target Keluaran |
| :--- | :--- | :--- |
| **Pertemuan 1** | Perancangan & Fondasi | PRD, 10 User Story, Desain/Wireframe, Struktur proyek, Navigasi, kerangka `Provider`, setup Firebase (`flutterfire configure`). |
| **Pertemuan 2** | Fitur Inti, API, Data Lokal | CRUD Kebiasaan, Centang Harian, Streak & Statistik Mingguan, REST API Kutipan + POST Refleksi, `shared_preferences` + SQLite offline-first. |
| **Pertemuan 3** | Cloud & Kualitas Kode | Firebase Auth (`AuthGate`), Firestore Realtime + Security Rules, FCM, Unit/Widget Test, `flutter analyze` bersih, observasi DevTools (*Feature Freeze*). |
| **Pertemuan 4** | Build, Release & Demo | App Icon, Splash Screen, Keystore & Signing, Build APK & AAB Release, Integration Test, Laporan PDF, Video Demo 3–5 menit, Presentasi. |
