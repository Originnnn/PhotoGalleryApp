# Photo Gallery App

Ứng dụng Flutter cho phép chụp ảnh bằng camera và hiển thị trong gallery dạng lưới.

## Tính năng

- Chụp ảnh bằng camera thiết bị
- Hiển thị ảnh trong lưới responsive
- Lưu ảnh vào bộ nhớ cục bộ
- Xử lý quyền truy cập camera và bộ nhớ
- Giao diện đơn giản, dễ sử dụng
- Hỗ trợ Android và iOS

## Cài đặt và chạy

1. Đảm bảo đã cài đặt Flutter SDK
2. Clone hoặc tải project
3. Chạy `flutter pub get` để cài đặt dependencies
4. Chạy `flutter run` để khởi động app

## Quyền cần thiết

App yêu cầu các quyền sau:
- Camera: Để chụp ảnh
- Storage: Để lưu ảnh vào bộ nhớ cục bộ

## Cấu trúc code

- `main.dart`: File chính chứa toàn bộ logic của app
- Sử dụng `image_picker` để chụp ảnh
- Sử dụng `permission_handler` để xin quyền
- Sử dụng `GridView` để hiển thị ảnh
- Lưu ảnh trong thư mục documents/photos

## Lưu ý

- Ảnh được lưu với tên file là timestamp để tránh trùng lặp
- App xử lý lỗi khi không có quyền hoặc không chụp được ảnh
- Giao diện responsive, hoạt động tốt trên nhiều kích thước màn hình