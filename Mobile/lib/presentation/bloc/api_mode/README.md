# API Mode Component

Component quản lý và hiển thị API mode hiện tại của app (Production/Dev/Local) để hỗ trợ debugging và testing.

## Cấu trúc

- `api_mode.dart` - Enum định nghĩa các API modes
- `api_mode_bloc.dart` - BLoC quản lý state và logic
- `api_mode_event.dart` - Events cho BLoC
- `api_mode_state.dart` - States cho BLoC
- `api_mode_badge.dart` - Widget hiển thị badge
- `custom_app_bar.dart` - Custom AppBar với tích hợp badge

## Cách sử dụng

### 1. ApiModeBloc đã được provide ở root level

ApiModeBloc đã được tích hợp vào `main.dart` và tự động khởi tạo khi app start.

### 2. Sử dụng ApiModeBadge trong AppBar

#### Cách 1: Sử dụng CustomAppBar (khuyến nghị)

```dart
import 'package:trove/presentation/widgets/custom_app_bar.dart';

Scaffold(
  appBar: CustomAppBar(
    title: 'My Screen',
    actions: [
      IconButton(
        icon: Icon(Icons.settings),
        onPressed: () {},
      ),
    ],
  ),
  body: YourContent(),
)
```

#### Cách 2: Tích hợp trực tiếp vào AppBar title

```dart
import 'package:trove/presentation/widgets/api_mode_badge.dart';

Scaffold(
  appBar: AppBar(
    title: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ApiModeBadge(), // Badge ở đây
        const Text('My Screen'), // Title ở dưới
      ],
    ),
  ),
  body: YourContent(),
)
```

### 3. Switch API Mode

Để switch giữa các API modes, dispatch `ApiModeSwitch` event:

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trove/presentation/bloc/api_mode/api_mode_bloc.dart';

// Switch mode (production → dev → local → production)
context.read<ApiModeBloc>().add(const ApiModeSwitch());
```

### 4. Detect API Mode từ URL

```dart
context.read<ApiModeBloc>().add(
  ApiModeDetectFromUrl('http://10.0.2.2:8000/api/'),
);
```

## Behavior

- **Production mode**: Badge không hiển thị
- **Dev mode**: Badge hiển thị với text "MODE: DEV"
- **Local mode**: Badge hiển thị với text "MODE: LOCAL"

Badge tự động cập nhật khi API mode thay đổi nhờ `BlocBuilder`.

## API Modes

| Mode | Display Name | Base URL |
|------|--------------|----------|
| `production` | PRODUCTION | `https://vxtc.obdoc.link/api/` |
| `dev` | DEV | `https://vxtc.obdoc.link/api/` |
| `local` | LOCAL | `http://10.0.2.2:8000/api/` |

## Persistence

API mode được lưu vào `SharedPreferences` với key `'api_mode'` và tự động restore khi app restart.

## Integration với ApiClient

Khi API mode thay đổi, `ApiModeBloc` tự động cập nhật `ApiClient.baseUrl` thông qua `serviceProvider.apiClient.updateBaseUrl()`.

## Testing

Để test component:

1. **Production mode**: Badge không hiển thị
2. **Dev mode**: Badge hiển thị "MODE: DEV"
3. **Local mode**: Badge hiển thị "MODE: LOCAL"
4. **Switch mode**: Tap vào version 10 lần hoặc dispatch `ApiModeSwitch` event
5. **Persistence**: Restart app và kiểm tra mode được restore

## Notes

- Badge chỉ hiển thị khi `state is ApiModeLoaded` và `currentMode != ApiMode.production`
- Badge tự động ẩn khi bloc chưa được provide hoặc state chưa load
- Màu sắc badge: Purple (Colors.purple.shade100 với opacity 0.9)
- Badge có border radius pill shape (999)








