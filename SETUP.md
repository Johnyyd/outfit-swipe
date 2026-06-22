# Quick Start Guide

## Cấu trúc dự án

```
outfit-swipe/
├── mobile/                    # Flutter app (iOS + Android)
│   ├── lib/
│   │   ├── models/           # Data models (ClothingItem, Outfit)
│   │   ├── screens/          # UI screens (Home, Swipe, Wardrobe, Profile)
│   │   ├── widgets/          # Reusable widgets (OutfitCard, ClothingItemCard)
│   │   ├── services/         # API, ML, Outfit Recommendation services
│   │   └── providers/        # State management (Provider)
│   └── assets/               # ML models, images, fonts
├── server/                    # Node.js + Express backend
│   ├── src/
│   │   ├── models/           # MongoDB models (User, ClothingItem, Outfit)
│   │   ├── routes/           # API routes (auth, wardrobe, outfit, upload)
│   │   └── middleware/       # JWT authentication
│   └── uploads/              # Uploaded images
└── README.md
```

## Bước cài đặt

### 1. Backend Server

```bash
cd server

# Tạo file .env
cp .env.example .env
# Chỉnh sửa .env với MongoDB URI và JWT secret

# Cài dependencies
npm install

# Chạy server
npm run dev
```

Server sẽ chạy tại http://localhost:3000

### 2. Mobile App (Flutter)

```bash
cd mobile

# Cài dependencies
flutter pub get

# Chạy trên Android
flutter run -d android

# Chạy trên iOS
flutter run -d ios
```

### 3. ML Model

Để sử dụng tính năng nhận diện quần áo, bạn cần:

1. Tải model TFLite từ TensorFlow Hub hoặc tự training
2. Đặt file `clothing_model.tflite` vào thư mục `mobile/assets/models/`
3. Xem hướng dẫn trong `mobile/assets/models/README.md`

## Tính năng chính

### 📸 Chụp ảnh quần áo
- Mở camera từ màn hình Wardrobe
- Ứng dụng tự động nhận diện loại, màu sắc, phong cách
- Lưu vào tủ đồ cá nhân

### 🎯 Gợi ý outfit
- AI phân tích tủ đồ và gợi ý kết hợp phù hợp
- Dựa trên lý thuyết màu sắc và compatibility phong cách
- Hiển thị % match score

### 👆 Swipe Interface
- Vuốt phải = Thích outfit
- Vuốt trái = Bỏ qua
- Nút Star = Super like (lưu vào favorites)

### 👗 Quản lý tủ đồ
- Phân loại theo danh mục (top, bottom, shoes, accessory...)
- Tìm kiếm và lọc
- Chỉnh sửa thông tin item

## API Endpoints

| Method | Endpoint | Mô tả |
|--------|----------|--------|
| POST | /api/auth/register | Đăng ký |
| POST | /api/auth/login | Đăng nhập |
| GET | /api/wardrobe | Lấy danh sách tủ đồ |
| POST | /api/wardrobe | Thêm item mới |
| POST | /api/outfit/recommend | Lấy gợi ý outfit |
| POST | /api/outfit/:id/like | Thích outfit |
| POST | /api/outfit/:id/favorite | Đánh dấu yêu thích |

## Tech Stack

- **Mobile**: Flutter 3.x, Provider, TFLite, Camera
- **Backend**: Node.js, Express, MongoDB, TensorFlow.js
- **ML**: TFLite (offline), TensorFlow.js (server)
- **Auth**: JWT tokens
- **Storage**: MongoDB Atlas (hoặc local)

## License

MIT
