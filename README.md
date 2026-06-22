# OutfitMatch - AI-Powered Outfit Recommendation App

A mobile app that uses Deep Learning to recognize clothes and suggest outfit combinations with a Tinder-like swipe interface.

## Features

- **AI Clothing Detection**: Take photos of your clothes and the app automatically identifies category, colors, and style
- **Smart Outfit Recommendations**: AI-powered mix & match suggestions based on color theory and style compatibility
- **Tinder-like Swipe Interface**: Swipe right to like outfits, left to skip
- **Wardrobe Management**: Organize and search your digital wardrobe
- **Hybrid ML**: Works offline with TFLite and online with server-based models

## Tech Stack

### Mobile (Flutter)
- Flutter 3.x with Dart
- Provider for state management
- TFLite for on-device ML inference
- Camera and image picker for photo capture

### Backend (Node.js)
- Express.js REST API
- MongoDB with Mongoose
- TensorFlow.js for ML processing
- Sharp for image processing
- JWT authentication

## Project Structure

```
outfit-swipe/
├── mobile/                    # Flutter app
│   ├── lib/
│   │   ├── models/           # Data models
│   │   ├── screens/          # UI screens
│   │   ├── widgets/          # Reusable widgets
│   │   ├── services/         # API and ML services
│   │   └── providers/        # State management
│   └── pubspec.yaml
├── server/                    # Node.js backend
│   ├── src/
│   │   ├── models/           # MongoDB models
│   │   ├── routes/           # API routes
│   │   ├── middleware/        # Auth middleware
│   │   └── services/         # Business logic
│   └── package.json
└── README.md
```

## Setup Instructions

### Prerequisites

- Flutter SDK 3.x
- Node.js 18+
- MongoDB 6+
- Android Studio / Xcode

### Backend Setup

```bash
cd server
npm install
npm run dev
```

### Mobile Setup

```bash
cd mobile
flutter pub get
flutter run
```

### Environment Variables

Create `.env` file in server directory:

```
PORT=3000
MONGODB_URI=mongodb://localhost:27017/outfit-swipe
JWT_SECRET=your-secret-key
```

## API Endpoints

### Auth
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login
- `GET /api/auth/me` - Get current user

### Wardrobe
- `GET /api/wardrobe` - Get all items
- `POST /api/wardrobe` - Add new item
- `PUT /api/wardrobe/:id` - Update item
- `DELETE /api/wardrobe/:id` - Delete item

### Outfits
- `POST /api/outfit/recommend` - Get recommendations
- `POST /api/outfit/:id/like` - Like outfit
- `POST /api/outfit/:id/favorite` - Toggle favorite

## ML Model

The app uses a pre-trained model for clothing detection. To train your own model:

1. Collect and label clothing images
2. Train using TensorFlow/Keras
3. Convert to TFLite format
4. Place in `mobile/assets/models/`

## License

MIT
