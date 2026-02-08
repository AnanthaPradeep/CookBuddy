# CookBuddy (Flutter + MongoDB)

## Prerequisites
- Flutter (stable)
- Node.js 18+
- MongoDB running locally (mongodb://localhost:27017)

## Backend setup (MongoDB direct)

1) Configure environment variables in backend/.env

```
MONGODB_URI="mongodb://localhost:27017/cookbuddy"
PORT=4000
```

2) Install dependencies

```
cd backend
npm install
```

3) Seed data

```
npm run seed
```

4) Start API

```
npm run dev
```

API health: http://localhost:4000/health

## Frontend setup

```
cd frontend
flutter pub get
flutter run
```

## Notes
- Change API base URL in frontend/lib/core/constants/app_constants.dart if needed.
- Dish content is fully backend-driven with multi-language support.
