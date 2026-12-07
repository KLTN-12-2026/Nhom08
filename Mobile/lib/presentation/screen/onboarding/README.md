# Onboarding Screens - Trove App

## Overview
Hai màn hình onboarding được thiết kế với brand signature màu vàng (#FFB700) của Trove, mang lại trải nghiệm đầu tiên ấn tượng cho người dùng.

## Screens

### 1. OnboardingScreen (Simple & Clean)
📁 `onboarding_screen.dart`

**Design Philosophy:**
- Minimal, clean, professional
- Focus vào nội dung
- Smooth page transitions

**Features:**
- ✅ 3 slides với icon lớn và mô tả rõ ràng
- ✅ Gradient backgrounds nhẹ nhàng
- ✅ Animated page indicators (expand khi active)
- ✅ Skip button ở góc phải
- ✅ Next/Bắt Đầu button màu vàng signature

**Layout:**
```
┌─────────────────────────┐
│         [Bỏ qua]       │
│                         │
│                         │
│        🗺️               │
│    (Icon in circle)    │
│                         │
│   Khám Phá Địa Điểm    │
│                         │
│   Tìm kiếm và khám...  │
│                         │
│                         │
│      ● ━━ ○ ○          │
│                         │
│   [Tiếp Theo →]        │
└─────────────────────────┘
```

### 2. OnboardingAnimatedScreen (Premium & Dynamic)
📁 `onboarding_animated_screen.dart`

**Design Philosophy:**
- Premium, lively, engaging
- Rich animations
- Color-coded slides

**Features:**
- ✅ **Animations:**
  - Icon rotation + scale với elastic effect
  - Fade + slide transitions cho text
  - Background gradient động theo slide
  
- ✅ **Visual Design:**
  - Logo "Trove" ở header
  - Mỗi slide có màu riêng (Yellow, Blue, Pink)
  - Icon lớn (72px) với shadow đẹp
  - Title 2 dòng (chữ đen + chữ màu)
  
- ✅ **Navigation:**
  - Back button (từ slide 2)
  - Next/Bắt Đầu Ngay button
  - Colorful indicators theo màu slide
  - Skip button

**Layout:**
```
┌─────────────────────────┐
│ Trove         [Bỏ qua] │
│                         │
│      ⟳🗺️⟲              │
│   (Rotating icon)       │
│                         │
│    Khám Phá            │
│    Địa Điểm Mới        │
│   (2-line gradient)     │
│                         │
│ Tìm kiếm hàng ngàn...  │
│                         │
│    ● ━━ ○ ○            │
│                         │
│ [Quay lại][Tiếp Theo]  │
└─────────────────────────┘
```

## Slides Content

### Slide 1: Khám Phá
- **Icon:** 📍 Map Location
- **Colors:** Yellow (FFB700) + Lemon
- **Message:** Tìm kiếm địa điểm mới

### Slide 2: Lập Kế Hoạch
- **Icon:** 📅 Calendar
- **Colors:** Blue (009ABF) + Sky  
- **Message:** AI giúp lập kế hoạch

### Slide 3: Chia Sẻ
- **Icon:** ❤️ Heart
- **Colors:** Pink (F6A7D7) + Blush
- **Message:** Lưu và chia sẻ trải nghiệm

## Color Palette

### Primary (Signature)
- **Yellow:** `#FFB700` (primary500)
- **Bright Yellow:** `#FFD000` (primary400)

### Secondary
- **Blue:** `#009ABF` (bffBlue)
- **Sky:** `#97CAEB` (sky)
- **Pink:** `#F6A7D7` (hustle)
- **Blush:** `#F7DEE1` (blush)
- **Lemon:** `#FDDA64` (lemon)

### Neutral
- **Black:** `#0F0F0F` (primaryBlack)
- **Dark Grey:** `#2A2929` (textSecondary)
- **White:** `#FFFFFF`

## Implementation

### Route Setup
Add to router configuration:

```dart
GoRoute(
  path: '/onboarding',
  builder: (context, state) => const OnboardingAnimatedScreen(),
  // or OnboardingScreen() for simple version
),
```

### First Launch Detection
```dart
// Check if first launch
final prefs = await SharedPreferences.getInstance();
final hasSeenOnboarding = prefs.getBool('seen_onboarding') ?? false;

if (!hasSeenOnboarding) {
  context.go('/onboarding');
} else {
  context.go('/auth');
}

// Save flag when finished
await prefs.setBool('seen_onboarding', true);
```

### Usage in main.dart
```dart
// Initial route logic
String getInitialRoute() {
  final hasSeenOnboarding = // check SharedPreferences
  return hasSeenOnboarding ? '/auth' : '/onboarding';
}
```

## Animations Timeline

### OnboardingAnimatedScreen
```
Icon Animation (800ms):
├─ 0-700ms: Rotation (0 → 360°)
└─ Full duration: Scale with elastic curve

Text Animation (500ms):
├─ Title: Fade + SlideUp (0-500ms)
└─ Description: Fade + SlideUp (150-500ms)

Background:
└─ Gradient transition (600ms)
```

## User Flow

```
App Launch
    ↓
First Time? 
    ├─ Yes → Onboarding (3 slides)
    │         ↓
    │    [Tiếp Theo] × 2
    │         ↓
    │    [Bắt Đầu]
    │         ↓
    ├─ No ──→ Auth Screen
    │
    └─ [Bỏ qua] ──→ Auth Screen
```

## Choosing a Version

### Use OnboardingScreen if:
- ✅ Muốn UI đơn giản, clean
- ✅ Performance là ưu tiên
- ✅ Thiết bị cũ/low-end
- ✅ Minimal design language

### Use OnboardingAnimatedScreen if:
- ✅ Muốn wow factor
- ✅ Premium brand image
- ✅ Modern/young target audience
- ✅ Showcase app personality

**Recommendation:** `OnboardingAnimatedScreen` cho phiên bản production để tạo ấn tượng mạnh! 🎨

## Testing

```bash
# Run the app
flutter run

# Force show onboarding (clear storage)
flutter run --dart-define=FORCE_ONBOARDING=true

# Or clear app data manually
```

## Files Structure

```
lib/
└── presentation/
    └── screen/
        └── onboarding/
            ├── onboarding_screen.dart              # Simple version
            ├── onboarding_animated_screen.dart     # Premium version
            └── README.md                           # This file
```

## Dependencies Used

- ✅ `flutter/material.dart` - Core widgets
- ✅ `go_router` - Navigation
- ✅ `font_awesome_flutter` - Icons
- ✅ App colors from `core/config/themes/app_colors.dart`

## Future Enhancements

- [ ] Add lottie animations
- [ ] Swipe gestures tutorial
- [ ] Video backgrounds
- [ ] Confetti effects on final slide
- [ ] Sound effects (optional)
- [ ] Haptic feedback

## Screenshots

### OnboardingScreen
- Clean, minimal design
- Yellow signature color
- Simple animations

### OnboardingAnimatedScreen  
- Rich animations
- Colorful slides
- Premium feel
- Elastic effects

---

**Created for Trove App** 🎨
Version: 1.0.2+16
