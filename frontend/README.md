# HealthTrack - Flutter Frontend

Aplikasi Flutter untuk HealthTrack - aplikasi pemantauan kesehatan harian.

## Fitur

- ✅ Authentication (Login/Register)
- ✅ Input Data Kesehatan (Tekanan Darah, Gula Darah, Berat Badan, Mood)
- ✅ Riwayat Data Kesehatan
- ✅ Grafik Progres (data untuk charting)
- ✅ Saran Kesehatan (Health Advice/Recommendations)

## Setup

### 1. Install Dependencies

```bash
cd frontend
flutter pub get
```

### 2. Konfigurasi Base URL

Edit file `lib/utils/constants.dart` dan sesuaikan `baseUrl`:

```dart
// Untuk Android Emulator: http://10.0.2.2:3000
// Untuk iOS Simulator: http://localhost:3000
// Untuk device fisik: http://192.168.x.x:3000 (IP komputer Anda)
// Untuk web: http://localhost:3000
static const String baseUrl = 'http://10.0.2.2:3000';
```

**PENTING**: 
- Jika menggunakan emulator Android: `http://10.0.2.2:3000`
- Jika menggunakan device fisik: Ganti dengan IP komputer Anda (cek dengan `ipconfig` di Windows atau `ifconfig` di Mac/Linux)
- Pastikan backend sudah running di `http://localhost:3000`

### 3. Jalankan Aplikasi

```bash
flutter run
```

Atau di VS Code: Tekan `F5` atau pilih device dari device selector.

## Struktur Project

```
frontend/
├── lib/
│   ├── main.dart                 # Entry point
│   ├── models/                   # Data models
│   │   ├── user.dart
│   │   ├── health_record.dart
│   │   ├── api_response.dart
│   │   └── advice_response.dart
│   ├── services/                 # API & Services
│   │   ├── api_service.dart
│   │   └── token_service.dart
│   ├── screens/                  # UI Screens
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   ├── dashboard_screen.dart
│   │   ├── input_record_screen.dart
│   │   ├── history_screen.dart
│   │   ├── charts_screen.dart
│   │   └── advice_screen.dart
│   └── utils/                    # Utilities
│       └── constants.dart
├── pubspec.yaml                  # Dependencies
└── README.md
```

## Dependencies

- `http`: HTTP client untuk API calls
- `dio`: Alternatif HTTP client (lebih powerful)
- `shared_preferences`: Local storage untuk token
- `fl_chart`: Library untuk grafik/charts
- `intl`: Date formatting
- `provider`: State management

## Troubleshooting

### Error: "Connection refused" atau "Failed to connect"
- Pastikan backend sudah running (`npm run dev` di folder backend)
- Cek `baseUrl` di `lib/utils/constants.dart` sudah benar
- Jika pakai device fisik, pastikan smartphone dan komputer di WiFi yang sama

### Error: "No devices found"
- Pastikan emulator sudah running atau device fisik sudah terhubung
- Cek dengan: `flutter devices`

### Error: "Package not found"
- Jalankan: `flutter pub get`

## Next Steps

1. Pastikan backend sudah running
2. Sesuaikan `baseUrl` sesuai setup Anda
3. Jalankan aplikasi dengan `flutter run`
4. Register akun baru atau login dengan akun yang sudah ada



