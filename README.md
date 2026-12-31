# PlantCare – Mobile

Ứng dụng Flutter cho người trồng cây trong hệ thống PlantCare: theo dõi cây, ghi nhật ký chăm sóc, hỏi trợ lý AI và nhắn tin với chuyên gia.

Các phần khác của hệ thống:

- Backend: [PRM_Plant_BE_Microservice](https://github.com/TanhLuu/PRM_Plant_BE_Microservice)
- Web cho quản trị viên và chuyên gia: [Plant_FE_Web](https://github.com/TanhLuu/Plant_FE_Web)

## Chức năng

- Đăng ký, đăng nhập, quên mật khẩu bằng mã gửi qua email
- Quản lý cây, loài cây, triệu chứng và nhật ký chăm sóc
- Chat với trợ lý AI
- Gửi yêu cầu tư vấn, chat thời gian thực với chuyên gia, đánh giá sau tư vấn
- Thông báo thời gian thực

## Công nghệ

Flutter, BLoC, GetIt, Dio, GoRouter, SignalR, flutter_secure_storage. Mỗi tính năng trong `lib/features` chia thành `data`, `domain` và `presentation`.

## Chạy dự án

Cần Flutter 3.44. Khởi động backend trước, sau đó:

```bash
flutter pub get
flutter run
```

Mặc định app gọi gateway tại `http://10.0.2.2:52020` (máy chủ nhìn từ Android emulator). Đổi địa chỉ khi dùng thiết bị thật:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:52020
```

## Kiểm tra

```bash
flutter analyze
flutter test
```

## Bản phát hành

Bản release chỉ cho phép HTTPS và cần khóa ký riêng. Tạo `android/key.properties` (đã nằm trong `.gitignore`):

```properties
storeFile=upload-keystore.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://api.example.com
```

`storeFile` tính từ thư mục `android/`. Thiếu tệp này thì bản build sẽ không được ký.

## Bảo mật

- Token lưu trong `flutter_secure_storage`; các request cùng hết hạn dùng chung một lần làm mới token.
- Log chỉ bật ở chế độ debug và không ghi nội dung request, token hay tin nhắn.
