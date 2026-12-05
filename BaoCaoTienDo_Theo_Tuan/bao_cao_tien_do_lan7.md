# BÁO CÁO TIẾN ĐỘ LẦN 7

- **Đề tài:** Xây dựng Trove – hệ thống lên kế hoạch gặp gỡ dựa trên AI và dữ liệu trải nghiệm cộng đồng
- **Nhóm:** Nhom08
- **GVHD:** TS. Đặng Việt Hùng
- **Ngày báo cáo:** 05/12/2026

---

## 1. Tổng quan công việc đã hoàn thành trong đợt 7 (Hoàn thiện gần xong Sprint 3 - Phân hệ Ứng dụng Di động / Trove Mobile App)

Trong tuần làm việc vừa qua, nhóm đã tăng tốc triển khai và **hoàn thiện gần như toàn bộ các chức năng cốt lõi của Sprint 3 (Ứng dụng Di động Flutter)**. Sau khi hoàn tất module Xác thực (Auth) và Địa điểm (Places) ở đợt 6, đợt này nhóm đã hoàn chỉnh thêm 7 phân hệ quan trọng gồm: **Vòng quay địa điểm ngẫu nhiên, Lên kế hoạch cá nhân & nhóm, Quản lý tài khoản cá nhân, Quản lý bài viết cá nhân, Nhận thông báo, Quản lý địa điểm yêu thích và Đóng góp ý tưởng**.

Hiện tại Sprint 3 chỉ còn **2 chức năng cuối cùng** là **Tư vấn AI** và **Thanh toán nâng cấp thành viên VIP**. Nhóm dự kiến sẽ **hoàn thiện toàn bộ sản phẩm từ ngày 10/12/2026**.

---

## 2. Chi tiết các module tính năng đã hoàn thiện trong đợt 7

### 2.1. Tính năng Quay địa điểm ngẫu nhiên (Mobile Spin Wheel)
- **Giao diện Vòng quay & Hẹn hò (`spin_screen.dart`, `date_screen.dart`, `weather_widget.dart`):**
  - Thiết kế bánh xe vòng quay may mắn trực quan, hỗ trợ chọn lọc các địa điểm tham gia quay từ danh sách yêu thích, hiệu ứng xoay giảm tốc và hiển thị hộp thoại công bố kết quả.
  - Tích hợp widget hiển thị thông tin thời tiết khu vực giúp gợi ý địa điểm phù hợp.
- **Quản lý trạng thái & Lưu trữ cục bộ (`SpinBloc`, `SpinHistory`):**
  - Triển khai đầy đủ `SpinBloc`, `SpinEvent`, `SpinState` xử lý tải danh sách yêu thích, thêm/xóa từng địa điểm hoặc thêm toàn bộ vào vòng quay.
  - Xây dựng mô hình `SpinHistory` và `SpinHistoryAdapter` lưu trữ lịch sử quay cục bộ bằng Hive thông qua `SpinHistoryService`.

### 2.2. Tính năng Lên kế hoạch cá nhân, AI Planner & Điều phối nhóm (Mobile Planning)
- **Lên kế hoạch cá nhân (`plan_screen.dart`, `create_plan_screen.dart`, `detail_plan_screen.dart`):**
  - Quản lý danh sách kế hoạch, tạo lịch trình theo khung giờ/ngân sách/nhóm hoạt động kèm hộp thoại xem trước (`plan_preview_dialog.dart`) và xem chi tiết từng chặng.
- **Trợ lý lập kế hoạch thông minh (`smart_ai_planner_screen.dart`):**
  - Tự động gợi ý lịch trình gặp gỡ dựa trên sở thích, ngân sách và thời gian của người dùng.
- **Lập kế hoạch nhóm (`group_plan/`):**
  - Hoàn thiện tạo kế hoạch nhóm (`create_group_plan_screen.dart`), chia sẻ mã mời (`share_plan_dialog.dart`), tham gia kế hoạch (`group_plan_join_screen.dart`), xem chi tiết bình chọn (`group_plan_detail_screen.dart`) và vòng quay chốt phương án chung (`decision_spin_dialog.dart`).
- **BLoC & Dịch vụ API:** Đồng bộ hoàn chỉnh `PlanBloc`, `PlanDetailBloc`, `CreatePlanBloc`, `GroupPlanBloc`, `PlanService` và `GroupPlanService`.

### 2.3. Quản lý Tài khoản cá nhân (Mobile Account Management)
- **Giao diện hồ sơ & Chỉnh sửa thông tin (`account_screen.dart`, `edit_user_info_screen.dart`):**
  - Hiển thị thông tin cá nhân (`user_info_card.dart`), thẻ gói thành viên (`subscription_card.dart`), ví cá nhân (`wallet_card.dart`) và danh sách lối tắt chức năng.
  - Cho phép cập nhật thông tin hồ sơ (họ tên, số điện thoại, giới tính, ảnh đại diện) và đổi mật khẩu an toàn.
- **BLoC & Mô hình dữ liệu:** Hoàn thiện `AccountBloc`, `ChangePasswordBloc` và model `User` kết nối đồng bộ với `AccountService`.

### 2.4. Quản lý Bài viết cá nhân (Mobile My Posts)
- **Danh sách bài viết theo trạng thái (`my_posts_screen.dart`):**
  - Cho phép người dùng theo dõi toàn bộ địa điểm/bài viết đã đóng góp theo từng tab trạng thái kiểm duyệt (Chờ duyệt, Đã duyệt, Từ chối).
- **Chỉnh sửa bài viết (`place_edit_screen.dart`, `PlaceEditBloc`):**
  - Cung cấp đầy đủ giao diện và BLoC cho phép cập nhật lại nội dung, danh mục, đánh giá và hình ảnh của bài viết cá nhân.

### 2.5. Chức năng Nhận thông báo (Mobile Notifications & Announcements)
- **Màn hình thông báo (`notification_screen.dart`, `announcement_screen.dart`):**
  - Hiển thị danh sách thông báo cá nhân và các thông báo chung do Admin phát hành.
- **BLoC & Dịch vụ:** Triển khai `AnnouncementsBloc` đồng bộ với `AnnouncementService`, `AnnouncementRepository` và dịch vụ thông báo đẩy `NotificationService`.

### 2.6. Quản lý Địa điểm yêu thích (Mobile Favorite Places)
- **Giao diện & BLoC (`favorite_places_screen.dart`, `FavoriteBloc`):**
  - Hiển thị danh sách các địa điểm người dùng đã lưu yêu thích, hỗ trợ kéo làm mới, xem nhanh chi tiết và bỏ yêu thích trực tiếp qua `FavoriteService`.

### 2.7. Đóng góp ý tưởng & Phản hồi (Mobile Feedback / Support Ticket)
- **Giao diện & BLoC (`submit_ticket_screen.dart`, `TicketTypeBloc`, `TicketType`):**
  - Cho phép khách hàng chọn phân loại góp ý (Đề xuất tính năng, Báo lỗi, Khiếu nại, Góp ý chung), nhập nội dung chi tiết kèm kiểm tra hợp lệ và gửi trực tiếp về hệ thống quản trị Backend.

---

## 3. Đánh giá tiến độ dự án

| Hạng mục / Phân hệ | Kế hoạch ban đầu | Tiến độ thực tế | Trạng thái |
|---|---|---|---|
| **Sprint 1: Phân hệ Quản trị (Admin Web)** | Tuần 1 - Tuần 3 | Hoàn tất 100% | **Đạt yêu cầu** |
| **Sprint 2: Phân hệ Khách hàng (Customer Web)** | Tuần 4 - Tuần 5 | Hoàn tất 100% (Tính năng + Testing) | **Đạt yêu cầu** |
| **Sprint 3: Ứng dụng Di động (Mobile App)** | Tuần 6 - Tuần 8 | Hoàn tất ~90% (Còn Tư vấn AI & Thanh toán VIP) | **Đúng lộ trình** |

---

## 4. Hạng mục còn lại & Kế hoạch hoàn thiện sản phẩm (Dự kiến từ ngày 10/12/2026)

Trong những ngày tới, nhóm sẽ tập trung dứt điểm 2 chức năng cuối cùng của Sprint 3 và hoàn thiện tổng thể sản phẩm:

1. **Hoàn thiện chức năng Tư vấn AI trên Mobile (AI Chatbot Assistant):**
   - Triển khai màn hình hội thoại với trợ lý ảo Trove AI tư vấn địa điểm ăn uống, hẹn hò dựa trên dữ liệu thực tế của hệ thống.
2. **Hoàn thiện chức năng Thanh toán & Chuyển đổi tài khoản VIP (Mobile Payment / VIP Upgrade):**
   - Hoàn thiện giao diện chọn gói VIP (Vàng / Kim Cương), luồng thanh toán và đồng bộ trạng thái đặc quyền thành viên VIP giữa Mobile, Web và Backend.
3. **Kiểm thử tích hợp & Hoàn thiện sản phẩm (Dự kiến hoàn thành từ ngày 10/12/2026):**
   - Thực hiện kiểm thử chéo toàn hệ thống (Admin Web – Customer Web – Mobile App – Backend API).
   - Rà soát lỗi giao diện, tối ưu hiệu năng và chuẩn bị tài liệu, bản build hoàn chỉnh phục vụ bảo vệ khóa luận.
