# Trove – Hệ Thống Lên Kế Hoạch Gặp Gỡ Dựa Trên AI & Dữ Liệu Trải Nghiệm Cộng Đồng

<div align="center">

![Laravel](https://img.shields.io/badge/Laravel-12.x-FF2D20?style=for-the-badge&logo=laravel&logoColor=white)
![React](https://img.shields.io/badge/React-18.x-61DAFB?style=for-the-badge&logo=react&logoColor=black)
![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-SQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![AI](https://img.shields.io/badge/AI-Integration-8A2BE2?style=for-the-badge&logo=googlegemini&logoColor=white)

**Khóa luận tốt nghiệp – Xây dựng hệ thống Trove lên kế hoạch gặp gỡ tích hợp AI và dữ liệu trải nghiệm cộng đồng**

**Đại học Duy Tân · Trường Trí tuệ Nhân tạo và Thông tin · Khoa Công nghệ Thông tin**

[📖 Tài Liệu](#-tài-liệu) | [🚀 Cài Đặt](#-cài-đặt) | [✨ Tính Năng](#-tính-năng) | [👥 Nhóm Phát Triển](#-nhóm-phát-triển)

</div>

---

## 📋 Giới Thiệu Dự Án

Trong cuộc sống hiện đại, việc tổ chức một buổi gặp gỡ bạn bè, gia đình hay đồng nghiệp thường mất nhiều thời gian để tìm kiếm địa điểm, đọc hàng loạt bình luận và thống nhất sở thích, ngân sách của nhiều người.

**Trove** ra đời nhằm giải quyết bài toán này bằng cách kết hợp **Trí tuệ nhân tạo (AI)** và **dữ liệu trải nghiệm thực tế từ cộng đồng**:
- Hỗ trợ tìm kiếm, lọc và khám phá địa điểm theo mục đích gặp gỡ, thời gian, ngân sách, khoảng cách và sở thích.
- Ứng dụng AI tiếp nhận yêu cầu bằng ngôn ngữ tự nhiên để tư vấn địa điểm và đề xuất lịch trình gặp gỡ thông minh.
- Tổng hợp trải nghiệm, bình luận và đánh giá cộng đồng giúp người dùng đưa ra quyết định nhanh chóng, tin cậy.
- Hỗ trợ lập kế hoạch cá nhân, điều phối kế hoạch nhóm nhiều người và quay địa điểm ngẫu nhiên.
- Xây dựng đồng bộ trên **3 nền tảng**: **Web Quản trị (Admin)**, **Web Khách hàng (Customer)** và **Ứng dụng Di động (Mobile App)**.

---

## ✨ Tính Năng

Hệ thống được xây dựng xoay quanh **25 chức năng cốt lõi** theo quy trình **Agile / SCRUM**:

### 👤 Khách Vãng Lai (Guest)
- Đăng ký tài khoản mới.
- Tìm kiếm địa điểm, xem thông tin chi tiết địa điểm.
- Trải nghiệm trợ lý Tư vấn AI.

### 🎯 Khách Hàng (Web & Mobile App)
- **Xác thực & Tài khoản:** Đăng nhập, Đăng ký, Đăng xuất, Quên mật khẩu, Đổi mật khẩu, Quản lý hồ sơ cá nhân.
- **Khám phá & Đóng góp Địa điểm:** Tìm kiếm & lọc đa tiêu chí, Bản đồ tương tác, Xem chi tiết địa điểm, Đăng địa điểm mới *(tích hợp Camera trên Mobile)*, Đánh giá & Bình luận, Quản lý bài viết cá nhân, Quản lý địa điểm yêu thích.
- **Lên Kế Hoạch Thông Minh & AI:** Lên kế hoạch cá nhân & điều phối kế hoạch nhóm, Quay địa điểm ngẫu nhiên (Spin Wheel), Trợ lý Tư vấn AI (ChatBox AI).
- **Tiện ích & Gói VIP:** Nhận thông báo hệ thống, Đóng góp ý tưởng / Gửi phản hồi, Quản lý gói đăng ký cá nhân và Thanh toán nâng cấp VIP.

### 🛡️ Quản Trị Viên (Admin Web)
- Đăng nhập, Đăng xuất, Trang chủ điều hành (Dashboard & Command Search `Ctrl+K`).
- **Quản lý Người dùng:** Tìm kiếm, lọc, thêm mới, xem chi tiết, chỉnh sửa, chặn/mở chặn và xóa hàng loạt.
- **Quản lý Địa điểm:** Thêm, sửa, xóa, phê duyệt/từ chối nhanh bằng công tắc và xử lý hàng loạt.
- **Thống kê & Báo cáo:** KPI tổng quan, biểu đồ xu hướng doanh thu/người dùng/địa điểm, bảng xếp hạng địa điểm nổi bật.
- **Quản lý Cấu hình:** Thẻ (Tags), Danh mục, Nhóm hoạt động, Trích dẫn, Cài đặt hệ thống.
- **Vận hành & Doanh thu:** Quản lý Thông báo (Thông báo chung & Gửi thông báo), Phản hồi & Hỗ trợ (Tickets), Quản lý gói đăng ký VIP và Dòng tiền.

---

## 🛠️ Công Nghệ Sử Dụng

| Phân hệ | Ngôn ngữ | Framework & Công nghệ chính |
| :--- | :--- | :--- |
| **Web Client (Admin & Customer)** | JavaScript / TypeScript | ReactJS 18, Ant Design, Tailwind CSS, Zustand, React Router |
| **Mobile Client** | Dart | Flutter 3, BLoC, GoRouter, Hive, Mapbox / Google Maps, Firebase, RevenueCat |
| **Backend API** | PHP `>= 8.2` | Laravel 12, Laravel Sanctum, Cloudinary, L5-Swagger |
| **Cơ sở dữ liệu** | SQL | PostgreSQL *(tương thích MySQL qua Laravel Eloquent)* |
| **Công cụ & Quy trình** | — | Windows, Visual Studio Code, Git/GitHub, Agile / SCRUM |

---

## 📁 Cấu Trúc Thư Mục

```text
Nhom08/
├── BE/                      # Backend RESTful API (Laravel 12, PHP 8.2+)
├── FE/                      # Web Portal cho Khách hàng & Admin (ReactJS)
├── Mobile/                  # Ứng dụng Di động đa nền tảng (Flutter)
├── TaiLieu/                 # Bộ tài liệu đặc tả dự án (Proposal, Plan, UI, DB, Test Case...)
├── BaoCaoTienDo_Theo_Tuan/  # Báo cáo tiến độ định kỳ (Lần 1 → Lần 8 chốt)
└── README.md                # Tài liệu giới thiệu & hướng dẫn cài đặt
```

---

## 📖 Tài Liệu

Toàn bộ tài liệu kỹ thuật và quản lý dự án được lưu trữ trong thư mục [`TaiLieu/`](./TaiLieu) và [`BaoCaoTienDo_Theo_Tuan/`](./BaoCaoTienDo_Theo_Tuan):

- `SCI_SE_01.ProjectProposal.docx` – Đề xuất dự án
- `SCI_SE_02.ProjectPlan.docx` – Kế hoạch dự án
- `SCI_SE_03.ProjectUserStory.docx` – Đặc tả User Story
- `SCI_SE_04.ProjectProductBacklog.docx` – Product Backlog
- `SCI_SE_05.ProjectUserInterfaceDesign.docx` – Thiết kế giao diện (UI Design)
- `SCI_SE_06.ProjectDatabase.docx` – Thiết kế cơ sở dữ liệu (Database Design)
- `SCI_SE_7.ProjectTestPlan.docx` – Kế hoạch kiểm thử (Test Plan)
- `SCI_SE_8.1.ProjectTestCaseSprint1.xlsx` & `SCI_SE_8.2.ProjectTestCaseSprint2.xlsx` – Bộ Test Case kiểm thử
- `SCI_SE_10.ProjectSprintBacklog.xlsx` – Bảng theo dõi Sprint Backlog
- `BaoCaoTienDo_Theo_Tuan/` – 8 kỳ báo cáo tiến độ hoàn chỉnh (Lần 1 → Lần 8 chốt)

---

## 🚀 Cài Đặt

### Yêu Cầu Môi Trường
- **Backend (`BE/`):** PHP `>= 8.2`, Composer, **PostgreSQL** *(hoặc MySQL/XAMPP)*.
- **Frontend (`FE/`):** Node.js `>= 18.x`, `npm`.
- **Mobile (`Mobile/`):** Flutter SDK `>= 3.10.0` (Dart `>= 3.0.0 < 4.0.0`), Android Studio / Android Emulator hoặc thiết bị thật.

### 1. Cài đặt & chạy Backend (`BE/`)

```bash
cd BE
composer install
```

Tạo và cấu hình file `BE/.env`:
```env
APP_NAME=Trove
APP_ENV=local
APP_DEBUG=true
APP_URL=http://127.0.0.1:8000

# Cấu hình PostgreSQL (mặc định theo thiết kế hệ thống)
DB_CONNECTION=pgsql
DB_HOST=127.0.0.1
DB_PORT=5432
DB_DATABASE=trove_db
DB_USERNAME=postgres
DB_PASSWORD=your_password

# (Tùy chọn) Nếu sử dụng MySQL/XAMPP: đổi DB_CONNECTION=mysql và DB_PORT=3306

CLOUDINARY_URL=cloudinary://your_api_key:your_api_secret@your_cloud_name
GEMINI_API_KEY=your_gemini_api_key
```

Khởi tạo khóa ứng dụng, bảng dữ liệu và chạy server:
```bash
php artisan key:generate
php artisan migrate --seed
php artisan storage:link
php artisan serve
```
> Backend chạy tại `http://127.0.0.1:8000` (`http://127.0.0.1:8000/api`). Nếu kết nối từ điện thoại thật qua mạng LAN, chạy: `php artisan serve --host=0.0.0.0 --port=8000`.

---

### 2. Cài đặt & chạy Frontend Web (`FE/`)

```bash
cd FE
npm install
```

Tạo file `FE/.env`:
```env
REACT_APP_GEMINI_API_KEY=your_gemini_api_key_here
```

Khởi chạy ứng dụng Web:
```bash
npm start
```
- **Web Khách hàng:** `http://localhost:3000/`
- **Web Quản trị (Admin):** `http://localhost:3000/admin/login`

Build bản Production *(tùy chọn)*:
```powershell
# Windows PowerShell
$env:DISABLE_ESLINT_PLUGIN="true"; npm run build
```

---

### 3. Cài đặt & chạy Mobile App (`Mobile/`)

```bash
cd Mobile
flutter pub get
```

Tạo file cấu hình môi trường từ file mẫu:
```powershell
# Windows PowerShell
Copy-Item lib\core\config\.env.example lib\core\config\.env
```
Điền các khóa API vào `Mobile/lib/core/config/.env`:
```env
MAPBOX_ACCESS_TOKEN=your_mapbox_token_here
REVENUECAT_IOS_API_KEY=your_ios_api_key_here
REVENUECAT_ANDROID_API_KEY=your_android_api_key_here
CLOUDINARY_CLOUD_NAME=your_cloud_name_here
CLOUDINARY_UPLOAD_PRESET=your_upload_preset_here
CLOUDINARY_API_KEY=your_api_key_here
CLOUDINARY_API_SECRET=your_api_secret_here
```

Chạy ứng dụng trên máy ảo hoặc thiết bị thật:
```bash
flutter devices
flutter run
```
> **Lưu ý:** Trên Android Emulator, địa chỉ localhost của máy tính là `http://10.0.2.2:8000/api`.  
> Đóng gói file cài đặt Android APK: `flutter build apk --release`

---

## 🎯 Kết Quả & Hướng Phát Triển

### Kết Quả Đạt Được
- Hoàn thiện 100% các phân hệ cốt lõi của hệ thống Trove trên **Web Admin**, **Web Khách hàng**, **Mobile App** và **Backend API**.
- Tích hợp thành công AI hỗ trợ tư vấn, phân tích yêu cầu và gợi ý kế hoạch gặp gỡ kết hợp dữ liệu cộng đồng.
- Vận hành tốt quy trình **Agile / SCRUM** cùng đầy đủ bộ tài liệu và kiểm thử sản phẩm.

### Hướng Phát Triển
- Tối ưu hóa cấu trúc cơ sở dữ liệu, hiệu năng truy vấn và khả năng mở rộng hệ thống.
- Nâng cao khả năng phân tích ngữ cảnh và cá nhân hóa đề xuất của AI theo lịch sử trải nghiệm người dùng.
- Mở rộng thuật toán tổng hợp sở thích đa thành viên cho các buổi gặp gỡ nhóm quy mô lớn và tăng cường bảo mật.

---

## 👥 Nhóm Phát Triển

- **Giảng viên hướng dẫn:** TS. Đặng Việt Hùng
- **Nhóm thực hiện:** Nhom08 – Đại học Duy Tân (Đà Nẵng, 12/2026)

| STT | Thành viên | Mã số sinh viên |
| :-: | :--- | :--- |
| 1 | **Trần Nguyễn Minh Công** | `29211546785` |
| 2 | **Phạm Nguyễn Quốc Việt** | `28211153837` |
| 3 | **Trần Quang Tuấn Anh** | `28211103974` |
| 4 | **Phạm Minh Toàn** | `28210203103` |
