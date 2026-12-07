# Premium Screen - In-App Purchase

## Overview
Màn hình Premium mới hiển thị các gói đăng ký từ RevenueCat với UI đẹp mắt và trải nghiệm người dùng mượt mà.

## Features

### ✅ Load Offerings Thực từ RevenueCat
- BLoC tự động load offerings từ RevenueCat
- Convert offerings sang ProPackage model
- Hiển thị tất cả các gói có sẵn (Monthly, Annual, Weekly, Lifetime)

### ✅ Premium UI Design
- **Header**: Crown icon với gradient background
- **Features List**: 4 tính năng chính với icons đẹp
  - Tạo kế hoạch không giới hạn
  - Lưu địa điểm yêu thích không giới hạn
  - Truy cập tính năng mới sớm
  - Không quảng cáo

### ✅ Package Cards
- **Popular Badge**: Gói phổ biến nhất có badge vàng
- **Border Highlight**: Border màu vàng + shadow cho gói popular
- **Price Display**: Hiển thị giá + chu kỳ (/tháng, /năm, etc.)
- **Description**: Mô tả từ RevenueCat
- **Subscribe Button**: Call-to-action rõ ràng

### ✅ Purchase Flow
- Loading state khi đang mua
- Success toast + auto close màn hình
- Error handling với toast
- Restore purchases button

## Usage

```dart
// Navigate to premium screen
context.push('/premium');
```

## File Structure

```
lib/
├── presentation/
│   ├── bloc/
│   │   └── in_app/
│   │       ├── in_app_bloc.dart     // ✅ Updated: Load from RevenueCat
│   │       ├── in_app_state.dart
│   │       └── in_app_event.dart
│   └── screen/
│       └── premium/
│           └── premium_screen.dart  // ✅ New: Premium UI
```

## Changes Made

### 1. InAppBloc - Load Real Offerings
**Before (Hardcoded):**
```dart
final packages = [
  const ProPackage(
    id: 'premium_monthly2',
    title: 'Trove Pro',
    price: '25.000 ₫',
    period: '/tháng',
    isPopular: true,
  ),
];
```

**After (From RevenueCat):**
```dart
final offerings = await _revenueCatService.getOfferings();
final packages = offerings.current!.availablePackages.map((package) {
  return ProPackage(
    id: package.storeProduct.identifier,
    title: package.storeProduct.title,
    price: package.storeProduct.priceString,
    period: _getPeriodFromPackage(package),
    isPopular: package.packageType.toString().contains('MONTHLY'),
    description: package.storeProduct.description,
  );
}).toList();
```

### 2. Premium Screen - New UI

**Components:**
- **Header Section**: Icon + Title + Subtitle
- **Features Section**: 4 tính năng với icons
- **Packages Section**: Dynamic cards từ offerings
- **Footer**: Restore button + Terms

**States Handled:**
- ✅ InAppLoading → CircularProgressIndicator
- ✅ InAppError → Error message + Retry button
- ✅ InAppLoaded → Content with packages
- ✅ InAppPurchasing → Loading on button
- ✅ InAppPurchaseSuccess → Success toast + close
- ✅ InAppPurchaseError → Error toast

## Package Type Detection

```dart
String _getPeriodFromPackage(dynamic package) {
  final packageType = package.packageType.toString();
  if (packageType.contains('MONTHLY')) return '/tháng';
  if (packageType.contains('ANNUAL')) return '/năm';
  if (packageType.contains('WEEKLY')) return '/tuần';
  if (packageType.contains('LIFETIME')) return 'Mua 1 lần';
  return '';
}
```

## RevenueCat Setup Required

### Entitlements
- Entitlement ID: `premium` (hoặc tùy chỉnh)

### Products
Configure trong RevenueCat Dashboard:
- Monthly subscription
- Annual subscription (optional)
- Weekly subscription (optional)
- Lifetime purchase (optional)

### Offerings
- Current offering phải có ít nhất 1 package
- Package identifier phải match với store (App Store / Play Store)

## Testing

### Test Mode
1. Use RevenueCat sandbox environment
2. Test users trong App Store Connect / Play Console
3. Verify offerings load correctly
4. Test purchase flow
5. Test restore purchases

### Production
1. Switch to production environment
2. Verify entitlements
3. Test with real account (one-time)

## UI Preview

```
┌─────────────────────────────────────┐
│  [X]                                │
│                                     │
│         👑                          │
│   Nâng cấp lên Premium              │
│ Trải nghiệm đầy đủ tính năng       │
│                                     │
│  ∞  Tạo kế hoạch không giới hạn    │
│  📍 Lưu địa điểm không giới hạn    │
│  ✨ Truy cập tính năng mới sớm     │
│  ⊗  Không có quảng cáo              │
│                                     │
│  ┌─────────────────────────────┐   │
│  │ [PHỔ BIẾN NHẤT]             │   │
│  │ Trove Pro                   │   │
│  │                             │   │
│  │ 25.000 ₫ /tháng            │   │
│  │                             │   │
│  │ Đăng ký hàng tháng...      │   │
│  │                             │   │
│  │   [Đăng ký ngay]           │   │
│  └─────────────────────────────┘   │
│                                     │
│     Khôi phục gói đã mua           │
│                                     │
│  Khi đăng ký, bạn đồng ý...       │
└─────────────────────────────────────┘
```

## Next Steps

1. ✅ Add route to navigation
2. ✅ Test with RevenueCat sandbox
3. ✅ Verify purchase flow
4. ✅ Test error cases
5. ✅ Deploy to production
