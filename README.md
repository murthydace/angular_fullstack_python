# 🚀 Angular + FastAPI Sample Application

A full-stack sample application with:
- **Frontend**: Angular 17 (standalone components, routing, HttpClient)
- **Backend**: Python FastAPI (CRUD APIs, auto-generated Swagger docs)

## 📁 Project Structure

```
NewApp/
├── backend/          # FastAPI Python backend
│   ├── main.py       # API routes (Users, Products, Health, Stats)
│   ├── requirements.txt
│   └── start.bat     # Windows start script
└── frontend/         # Angular 17 frontend
    └── src/app/
        ├── components/
        │   ├── dashboard/   # Stats & health overview
        │   ├── users/       # Users CRUD
        │   ├── products/    # Products CRUD
        │   └── navbar/      # Navigation bar
        ├── services/
        │   └── api.service.ts  # HTTP client service
        └── models/
            └── api.models.ts   # TypeScript interfaces
```

## 🛠️ Getting Started

### 1. Start the Backend

```bash
cd backend
pip install -r requirements.txt
uvicorn main:app --reload --port 8000
```

Or simply run `start.bat` on Windows.

- API Base URL: http://localhost:8000
- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

### 2. Start the Frontend

```bash
cd frontend
npm install
npm start
```

- App URL: http://localhost:4200

## 📡 API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/` | Welcome message |
| GET | `/health` | Health check |
| GET | `/stats` | Application statistics |
| GET | `/users` | List all users |
| POST | `/users` | Create a user |
| GET | `/users/{id}` | Get user by ID |
| PUT | `/users/{id}` | Update user |
| DELETE | `/users/{id}` | Delete user |
| GET | `/products` | List all products |
| POST | `/products` | Create a product |
| GET | `/products/{id}` | Get product by ID |
| PUT | `/products/{id}` | Update product |
| DELETE | `/products/{id}` | Delete product |

## 🎨 Features

- **Dashboard**: Real-time stats, health check, API links
- **Users**: Full CRUD with role management (Admin, Manager, User, Viewer)
- **Products**: Full CRUD with stock status indicators
- **Dark theme** with glassmorphism design
- **Responsive** layout for mobile and desktop
- **Skeleton loaders** while data loads
- **Modal forms** for create/edit operations
