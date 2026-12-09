# BÁO CÁO TIẾN ĐỘ LẦN 8 (CHỐT)

- **Đề tài:** Xây dựng Trove – hệ thống lên kế hoạch gặp gỡ dựa trên AI và dữ liệu trải nghiệm cộng đồng
- **Nhóm:** Nhom08
- **GVHD:** TS. Đặng Việt Hùng
- **Ngày báo cáo:** 09/12/2026

---

## 1. Tổng quan kết quả hoàn thành toàn bộ dự án (Chốt sản phẩm & tài liệu)

Tính đến ngày **09/12/2026** (sớm hơn 01 ngày so với mốc dự kiến 10/12/2026), nhóm **Nhom08** đã chính thức **hoàn thành 100% toàn bộ sản phẩm phần mềm và bộ tài liệu khóa luận tốt nghiệp**.

Trong đợt chốt lần 8, nhóm đã dứt điểm **2 chức năng cuối cùng của Sprint 3 (Mobile App)** là **Thanh toán nâng cấp thành viên VIP** và **Tư vấn AI (Trove AI Chatbot)**, đồng thời khắc phục toàn bộ lỗi biên dịch trên Mobile, kiểm thử tích hợp toàn hệ thống (Backend – Web Admin – Web Customer – Mobile App) và hoàn tất đóng gói toàn bộ bộ tài liệu chuyên môn kèm hướng dẫn cài đặt chi tiết trong `README.md`.

---

## 2. Các công việc hoàn thiện trong đợt 8 (Chốt Sprint 3 & Hoàn thiện hệ thống)

### 2.1. Hoàn thiện 2 chức năng cuối cùng của Sprint 3 (Mobile App)
1. **Thanh toán & Nâng cấp thành viên VIP (Mobile Payment / VIP Subscription):**
   - Hoàn thiện màn hình chọn gói thành viên VIP (`customer_premium_screen.dart`, `in_app_screen.dart`, `premium_screen.dart`), màn hình xác nhận thanh toán (`payment_screen.dart`), thẻ trạng thái thành viên (`premium_status_card.dart`) và màn hình cảm ơn sau kích hoạt (`premium_thank_you_screen.dart`).
   - Triển khai `InAppBloc` (`in_app_bloc.dart`, `in_app_event.dart`, `in_app_state.dart`) đồng bộ với `RevenueCatService` và API kiểm tra trạng thái VIP từ Backend.
2. **Tư vấn AI trên Mobile (Trove AI Chatbot):**
   - Hoàn thiện màn hình hội thoại thông minh `chatbox_screen.dart` kết nối trực tiếp với API `/api/v1/ai/generate`, hỗ trợ hỏi đáp bằng tiếng Việt, gợi ý địa điểm và lập lịch trình gặp gỡ.
   - Tích hợp hoàn chỉnh tab **Trợ lý AI (`/chatbox`)** trên thanh điều hướng chính (`app_router.dart`).

### 2.2. Khắc phục lỗi, Kiểm thử & Đóng gói toàn hệ thống
- **Mobile App (Flutter):** Bổ sung đầy đủ các file model, BLoC, widget dùng chung, chạy `flutter pub get` (258 packages) và kiểm tra bằng `dart analyze lib` đạt **0 lỗi biên dịch (0 errors)**.
- **Frontend Web (React):** Xác nhận biên dịch production thành công (`npm run build` đạt Exit Code 0), kiểm thử đầy đủ cả 2 phân hệ Quản trị viên (Admin) và Khách hàng (Customer).
- **Backend API (Laravel 12):** Toàn bộ RESTful API xác thực (Sanctum), địa điểm, đánh giá, kế hoạch cá nhân/nhóm, thông báo, yêu thích, đóng góp ý tưởng, gói VIP và AI đều vận hành ổn định, chuẩn hóa phản hồi JSON và phân quyền chặt chẽ.
- **Tài liệu hướng dẫn triển khai:** Viết hoàn chỉnh hướng dẫn cài đặt & vận hành cho cả 3 phân hệ **BE – FE – Mobile** tại file `README.md` ở thư mục gốc dự án.

---

## 3. Tổng kết toàn bộ sản phẩm phần mềm đã bàn giao

| Phân hệ | Công nghệ chính | Phạm vi chức năng hoàn thành | Tiến độ |
|---|---|---|---|
| **Backend API (`BE/`)** | Laravel 12, PHP 8.2+, MySQL, Laravel Sanctum, Cloudinary, L5-Swagger | Hệ thống RESTful API, phân quyền Admin/Customer, lọc địa điểm GPS (Haversine), Review Policy, Plan Policy, TicketType, Thông báo, Subscription & AI endpoints | **100%** |
| **Sprint 1 – Web Quản trị (`FE/` Admin)** | React 18, Ant Design, Tailwind CSS, Zustand | Đăng nhập Admin, Dashboard & Thống kê, Quản lý Người dùng, Quản lý & Duyệt Địa điểm, Danh mục, Nhóm hoạt động, Thẻ (Tags), Trích dẫn, Thông báo, Yêu cầu hỗ trợ (Tickets), Dòng tiền & Gói VIP, Cài đặt hệ thống | **100%** |
| **Sprint 2 – Web Khách hàng (`FE/` Customer)** | React 18, Ant Design, Tailwind CSS, Google Gemini AI | Master Layout (Đa ngôn ngữ VI/EN, Dark/Light mode), Đăng nhập/Đăng ký/Quên mật khẩu, Trang chủ, Tìm kiếm & Lọc địa điểm đa tiêu chí, Xem chi tiết & Đăng địa điểm, Đánh giá/Bình luận, Vòng quay may mắn, Lên kế hoạch & Điều phối nhóm, Quản lý tài khoản, Bài viết cá nhân, Địa điểm yêu thích, Nhận thông báo, Đóng góp ý tưởng, Chatbot Tư vấn AI, Thanh toán VietQR VIP, Bản đồ & Phim rạp | **100%** |
| **Sprint 3 – Ứng dụng Di động (`Mobile/`)** | Flutter, Dart 3, BLoC, GoRouter, Hive, Mapbox/Google Maps, Firebase, RevenueCat | Đăng nhập/Đăng ký/Quên & Đổi mật khẩu, Khám phá/Tìm kiếm/Xem chi tiết/Đăng & Chỉnh sửa địa điểm, Camera chụp ảnh, Bình luận & Đánh giá, Vòng quay ngẫu nhiên (lưu lịch sử Hive), Lên kế hoạch cá nhân/AI/nhóm, Tài khoản cá nhân, Bài viết cá nhân, Địa điểm yêu thích, Nhận thông báo, Đóng góp ý tưởng, Tư vấn AI Chatbot, Thanh toán nâng cấp VIP | **100%** |

---

## 4. Tổng kết bộ tài liệu dự án đã hoàn thiện (`TaiLieu/` & `BaoCaoTienDo_Theo_Tuan/`)

1. **Bộ tài liệu kỹ thuật & quản lý dự án (`TaiLieu/`):**
   - `SCI_SE_01.ProjectProposal.docx` – Đề xuất dự án (Project Proposal)
   - `SCI_SE_02.ProjectPlan.docx` – Kế hoạch dự án (Project Plan)
   - `SCI_SE_03.ProjectUserStory.docx` – Đặc tả User Story
   - `SCI_SE_04.ProjectProductBacklog.docx` – Danh sách Product Backlog
   - `SCI_SE_05.ProjectUserInterfaceDesign.docx` – Tài liệu thiết kế giao diện (UI Design)
   - `SCI_SE_06.ProjectDatabase.docx` – Tài liệu thiết kế cơ sở dữ liệu (Database Design)
   - `SCI_SE_7.ProjectTestPlan.docx` – Kế hoạch kiểm thử (Test Plan)
   - `SCI_SE_8.1.ProjectTestCaseSprint1.xlsx` – Bộ Test Case kiểm thử Sprint 1
   - `SCI_SE_8.2.ProjectTestCaseSprint2.xlsx` – Bộ Test Case kiểm thử Sprint 2
   - `SCI_SE_10.ProjectSprintBacklog.xlsx` – Bảng theo dõi Sprint Backlog
2. **Báo cáo tiến độ định kỳ (`BaoCaoTienDo_Theo_Tuan/`):**
   - Đầy đủ 8 kỳ báo cáo tiến độ từ lần 1 đến lần 8 (chốt).
3. **Hướng dẫn cài đặt & vận hành (`README.md`):**
   - Hướng dẫn cài đặt môi trường, cấu hình `.env`, khởi tạo cơ sở dữ liệu và chạy ứng dụng cho cả **BE, FE và Mobile**.

---

## 5. Kết luận

Toàn bộ sản phẩm phần mềm (Backend, Web Admin, Web Customer, Mobile App) và hệ thống tài liệu của nhóm **Nhom08** đã hoàn thiện **100%**, đáp ứng đầy đủ các yêu cầu nghiệp vụ, kỹ thuật và tiến độ đề ra, sẵn sàng cho công tác tổng duyệt và bảo vệ Khóa luận Tốt nghiệp.
