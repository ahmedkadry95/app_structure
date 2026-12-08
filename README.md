# إيصال — تطبيق الكاشير (POS) للـ iPad

تطبيق Flutter للكاشير، مبني على هيكل [app_structure](https://github.com/ahmedkadry95/app_structure)
(Clean Architecture + Cubit + get_it + go_router + l10n من ملفات arb).

- شاشة كاشير واحدة: شريط الأقسام، شبكة أصناف بأزرار كبيرة، ولوحة فاتورة فيها البنود و+/−، خدمة 12٪، ضريبة 14٪، الإجمالي وزرار الدفع.
- تعليق الطلب ورجوعه، مسح الطلب، وشاشة دفع بسيطة (كاش بالباقي / كارت).
- عربي أولاً (RTL) مع زرار تبديل للإنجليزي.
- نهار هادي / ليل هادي بألوان البراند من `branding/theme/wasl-tokens.json`.
- بيتأقلم مع كل مقاسات الـ iPad: بالعرض المنيو والفاتورة جنب بعض، وبالطول الفاتورة تحت المنيو.

## التشغيل

المطلوب: Flutter 3.47+ وXcode وسيميوليتور iPad.

1. نزّل الباكدجات:

   ```bash
   flutter pub get
   ```

2. افتح سيميوليتور iPad (أي مقاس):

   ```bash
   open -a Simulator
   ```

3. شغّل التطبيق — لازم `--flavor` زي ما الهيكل الأصلي بيطلب:

   ```bash
   flutter run --flavor staging
   ```

4. الاختبارات:

   ```bash
   flutter test
   ```

> أول build للـ iOS بياخد وقت (CocoaPods + Xcode). الخطوط (Alexandria و IBM Plex Sans Arabic)
> بتتحمّل أول مرة من Google Fonts عن طريق باكدج `google_fonts`. للكاشير اللي ممكن يشتغل من غير نت،
> حط ملفات الخطوط في `assets/fonts/` وسجّلها في `pubspec.yaml` — `google_fonts` هيستخدمها من غير تحميل.

## اللوجين

الكاشير بيفتح على طول من غير لوجين لحد ما نقرر شكل الدخول على الـ iPad.
شاشة اللوجين الأصلية لسه موجودة؛ ترجع بـ:

```bash
flutter run --flavor staging --dart-define=REQUIRE_LOGIN=true
```

## فين الحاجات

| الحاجة | المكان |
|---|---|
| اسم المنتج (مكان واحد) | `lib/core/config/app_brand.dart` |
| ألوان البراند | `lib/core/theme/brand_colors.dart` |
| الثيم والخطوط | `lib/core/theme/app_theme.dart` |
| نهار/ليل | `lib/core/theme/theme_cubit.dart` |
| النصوص عربي/إنجليزي | `lib/l10n/app_ar.arb` و `lib/l10n/app_en.arb` |
| شاشة الكاشير | `lib/features/pos/presentation/pages/pos_screen.dart` |
| حساب الفاتورة (خدمة/ضريبة) | `lib/features/pos/domain/entities/order.dart` |
| البيانات الوهمية | `lib/features/pos/data/datasources/mock_pos_data_source.dart` |

الفلوس كلها بالقرش (`int`) عشان مفيش أخطاء تقريب. الضريبة 14٪ بتتحسب على (الإجمالي الفرعي + الخدمة 12٪).

## ربط الـ API الحقيقي

الشاشة بتكلم `PosRepository` (واجهة في `domain/repositories`)، ودلوقتي بتتنفذ بـ `MockPosDataSource`.

الـ API الحقيقي هو RestaurantSystem2 (`/Users/ahmed/Desktop/Sejil/RestaurantSystem2`):

- محلياً على `http://localhost:5105`، والـ Swagger على `/swagger`.
- المنيو: `GET /api/v1/pos/menu` — بيرجّع `TouchMenuDto` (المنيو بالأسعار والإضافات والتوافر لفرع اليوزر). محتاج لوجين وصلاحية `pos.view`.
- الشيكات: `/api/v1/pos/checks/...`.

خطوات الربط لما العقد يتحسم:

1. اعمل `PosRemoteDataSource` في `features/pos/data/datasources/` بنفس دوال `MockPosDataSource`، بيستخدم `sl<ApiClient>().dio`.
2. عدّل `menu_models.dart` على شكل `TouchMenuDto`.
3. غيّر `baseUrl` في `lib/core/config/app_env.dart` (لسه بيشاور على سيرفر الهيكل الأصلي).
4. بدّل التسجيل في `lib/core/di/injection.dart` (في `TODO(api)` هناك). الشاشة مش هتتغير.

ملحوظة: الـ API layer الموجود في الهيكل (التوكن، الـ interceptors، شكل الأخطاء) معمول لسيرفر تاني،
فلازم نراجعه على طريقة اللوجين بتاعة RestaurantSystem2 قبل الربط.
