# en — Maybe Finance (ทดลอง)

## คืออะไร
repo ทดลองที่เก็บแอป Flutter ชื่อ **Maybe Finance** (`maybe_app/`) — แอปจัดการเงินส่วนตัว (บัญชี, รายรับ-รายจ่าย, แดชบอร์ด, auth) ภายในมีอีกโฟลเดอร์ชื่อ `maybe/` ที่ว่างเปล่า
**ยังไม่ยืนยัน** เจตนาเดิมของ repo นี้ (ชื่อ `en` ไม่สื่อความ) และยังไม่ยืนยันความสัมพันธ์กับโปรเจกต์อื่น

## สถานะ
**ยังไม่ยืนยัน / หยุดไว้** · โค้ดล่าสุด ธ.ค. 2025 · default branch ของ repo เป็นชื่อ branch ของ Claude (`claude/mobile-app-conversion-...`) ไม่ใช่ `main`
⚠️ `flutter pub get` **ไม่ผ่าน** ในรอบตรวจ 4 ธ.ค. 2026 — dependency ขัดกัน: `form_builder_validators ^9.1.0` ต้องการ `intl ^0.18.1` แต่โปรเจกต์ pin `intl ^0.19.0`

## เทคโนโลยี
Flutter / Dart · `provider` · `dio` (HTTP) · `shared_preferences` · `flutter_secure_storage` · `fl_chart` · `flutter_svg` · `cached_network_image` · `json_annotation` · รองรับหลายภาษา (`l10n.yaml`)

## รันในเครื่อง
```bash
cd maybe_app
flutter pub get    # ❌ ไม่ผ่าน (dependency conflict ตามด้านบน)
flutter run        # ทำไม่ได้จนกว่าจะแก้ constraint
```
แนวทางแก้ (ยังไม่ได้ทำ เพราะเป็นงานใหม่): ลด `intl` เป็น `^0.18.1` หรืออัป `form_builder_validators`

## ไฟล์ลับที่ต้องมีแต่ไม่อยู่ใน git
**ยังไม่ยืนยัน** — ยังไม่พบไฟล์ env ในรอบตรวจ (`api_service.dart` น่าจะต้องมี base URL/คีย์ แต่ยังไม่ยืนยัน)

## โครงสร้างโฟลเดอร์หลัก
```
maybe/            โฟลเดอร์ว่าง
maybe_app/        แอป Flutter
  lib/{config,l10n,models,providers,screens,services,widgets}
  lib/main.dart
```
