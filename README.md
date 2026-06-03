# Kvadrat Funksiya Grafigi (Quadratic Function Graph)

Flutter yordamida yaratilgan kvadrat funksiya (`y = ax² + bx + c`) grafigini vizuallashtiruvchi mobil ilova.

## Loyihaning maqsadi

Ushbu loyiha o'quvchilar va matematika ixlosmandlari uchun kvadrat funksiya grafigini interaktiv tarzda chizish va tahlil qilish imkonini beradi. Ilova orqali foydalanuvchi:

- `a`, `b`, `c` koeffitsiyentlarini kiritib, parabola grafigini real vaqtda ko'rishi mumkin
- Grafikni masshtabini o'zgartirib, turli oralqlarda funksiyaning harakatini kuzatishi mumkin
- Funksiya tenglamasini avtomatik formatlangan holda ko'rishi mumkin
- Cho'qqi nuqtasini (vertex) grafikda belgilangan holda ko'rishi mumkin

## Texnologik jarayonlar

### 1. Arxitektura

- **Dasturlash tili:** Dart
- **Framework:** Flutter (Material Design 3)
- **UI paradigmasi:** Widget-based deklarativ UI

### 2. Asosiy struktura

```
lib/
  main.dart                 # Barcha kod (Single-file architecture)
test/
  widget_test.dart           # Widget testlar
```

### 3. Komponentlar

| Komponent | Vazifasi |
|-----------|----------|
| `QuadraticGraphApp` | Ilovaning ildiz widgeti, MaterialApp va tema sozlamalari |
| `GraphScreen` | Asosiy ekran, StatefulWidget (holat boshqaruvi) |
| `_GraphScreenState` | Barcha UI elementlar, holat va logika |
| `GraphPainter` | CustomPainter — Canvas ga grafik, katakchalar, o'qlar va raqamlarni chizish |

### 4. Foydalanuvchi interfeysi

- **AppBar:** Ilova sarlavhasi
- **Parametrlar kartasi:**
  - `a =`, `b =`, `c =` kiritish maydonlari (ustun shaklida)
  - `keyboardType: signed` — manfiy sonlarni kiritish imkoniyati
  - Dinamik funksiya tenglamasi (masalan: `y = 2x² - 3x + 5`)
  - "Grafikni chizish" tugmasi
- **Grafik maydoni:**
  - Katakchalar (grid lines)
  - X va Y o'qlari
  - Masshtab raqamlari (dinamik qadam bilan)
  - Parabola grafigi
  - Cho'qqi nuqtasi (qizil nuqta)

### 5. Zoom va masshtab boshqaruvi

- **Slayder:** 0.2 px dan 100 px gacha logarifmik masshtab
- **Zoom in/out tugmalari:** Har bosishda 1.3x kattalashtirish/kichiklashtirish
- **Pinch-to-zoom:** Ikki barmoq bilan grafikni kattalashtirish/kichiklashtirish
- **Masshtab oralig'i:**
  - Minimal: ~0.2 px/birlik → X: ±1000, Y: ±1000
  - Maksimal: ~100 px/birlik → X: ±2, Y: ±2

### 6. Dinamik raqam qadami (`_niceStep`)

Grafik masshtabiga qarab o'qlardagi raqamlar orasidagi masofa avtomatik hisoblanadi:

| Masshtab | Qadam |
|----------|-------|
| 0.2 – 1 px | 50, 100, 200, 500 |
| 1 – 5 px | 10, 20, 50 |
| 5 – 20 px | 2, 5, 10 |
| 20 – 100 px | 1, 2, 5 |

### 7. Validatsiya

- **Noto'g'ri son kiritilsa:** Qizil snackbar — "Iltimos, barcha maydonlarga to'g'ri son kiriting."
- **a = 0 kiritilsa:** To'q sariq snackbar — "a ≠ 0 bo'lishi kerak! Kvadrat funksiya uchun a noldan farqli bo'lishi shart."

### 8. Matematik hisob-kitoblar

Grafikni chizish uchun `GraphPainter.paint()` metodida quyidagi jarayonlar amalga oshiriladi:

1. **Koordinatalar konvertatsiyasi:** Matematik (x, y) → Ekran (px, py)
   ```dart
   px = centerX + x * scale;
   py = centerY - y * scale; // Y o'qi teskari yo'nalishda
   ```
2. **Parabola nuqtalari:** Ekranning chap chetidan o'ng chetigacha 0.05 qadam bilan
   ```dart
   for (double x = startX; x <= endX; x += step) {
     y = a * x * x + b * x + c;
   }
   ```
3. **Cho'qqi nuqtasi (Vertex):** `x = -b / (2a)`, `y = a·x² + b·x + c`
4. **Tenglama formatlash:** Koeffitsiyentlarni chiroyli matnga aylantirish

### 9. Tema

- Material Design 3 (Material You)
- `ColorScheme.fromSeed` — Indigo rang asosida dinamik ranglar palitrasi
- Grafik rangi ilovaning asosiy rangiga moslashadi

## Ishga tushirish

```bash
# Flutter SDK o'rnatilgan bo'lishi kerak
flutter pub get
flutter run
```

## Qurilish (Build)

```bash
# Android APK
flutter build apk

# iOS
flutter build ios

# Web
flutter build web
```

## Test

```bash
flutter test
```

## Litsenziya

Ushbu loyiha ta'lim maqsadlari uchun yaratilgan.