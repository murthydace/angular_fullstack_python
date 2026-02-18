from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, EmailStr
from typing import Optional, List
from datetime import datetime
import uuid

app = FastAPI(
    title="Sample API",
    description="A sample FastAPI backend with CRUD operations for Users and Products",
    version="1.0.0",
)

# ─── CORS ────────────────────────────────────────────────────────────────────
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:4200",       # Angular dev server
        "http://16.16.26.113",         # EC2 production server
        "http://16.16.26.113:80",
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ─── In-memory "database" ─────────────────────────────────────────────────────
users_db: dict = {}
products_db: dict = {}

# Seed some initial data
_seed_users = [
    {"id": "u1", "name": "Alice Johnson", "email": "alice@example.com", "role": "Admin", "created_at": "2024-01-15T09:00:00"},
    {"id": "u2", "name": "Bob Smith",    "email": "bob@example.com",   "role": "User",  "created_at": "2024-02-20T11:30:00"},
    {"id": "u3", "name": "Carol White",  "email": "carol@example.com", "role": "User",  "created_at": "2024-03-05T14:00:00"},
]
_seed_products = [
    {"id": "p1", "name": "Wireless Headphones", "price": 79.99,  "category": "Electronics", "stock": 150, "created_at": "2024-01-10T08:00:00"},
    {"id": "p2", "name": "Ergonomic Chair",      "price": 299.99, "category": "Furniture",   "stock": 40,  "created_at": "2024-01-12T10:00:00"},
    {"id": "p3", "name": "Mechanical Keyboard",  "price": 129.99, "category": "Electronics", "stock": 85,  "created_at": "2024-02-01T09:30:00"},
    {"id": "p4", "name": "Standing Desk",        "price": 499.99, "category": "Furniture",   "stock": 25,  "created_at": "2024-02-14T12:00:00"},
    {"id": "p5", "name": "USB-C Hub",            "price": 49.99,  "category": "Electronics", "stock": 200, "created_at": "2024-03-01T11:00:00"},
]

for u in _seed_users:
    users_db[u["id"]] = u
for p in _seed_products:
    products_db[p["id"]] = p


# ─── Schemas ──────────────────────────────────────────────────────────────────
class UserCreate(BaseModel):
    name: str
    email: str
    role: Optional[str] = "User"

class UserUpdate(BaseModel):
    name: Optional[str] = None
    email: Optional[str] = None
    role: Optional[str] = None

class ProductCreate(BaseModel):
    name: str
    price: float
    category: str
    stock: int = 0

class ProductUpdate(BaseModel):
    name: Optional[str] = None
    price: Optional[float] = None
    category: Optional[str] = None
    stock: Optional[int] = None


# ─── Root ─────────────────────────────────────────────────────────────────────
@app.get("/", tags=["Root"])
def root():
    return {
        "message": "Welcome to the Sample FastAPI Backend!",
        "docs": "/docs",
        "version": "1.0.0",
    }


# ─── Health ───────────────────────────────────────────────────────────────────
@app.get("/health", tags=["Health"])
def health_check():
    return {
        "status": "healthy",
        "timestamp": datetime.utcnow().isoformat(),
        "users_count": len(users_db),
        "products_count": len(products_db),
    }


# ─── Stats ────────────────────────────────────────────────────────────────────
@app.get("/stats", tags=["Stats"])
def get_stats():
    total_stock = sum(p["stock"] for p in products_db.values())
    categories = list({p["category"] for p in products_db.values()})
    avg_price = (
        sum(p["price"] for p in products_db.values()) / len(products_db)
        if products_db else 0
    )
    return {
        "total_users": len(users_db),
        "total_products": len(products_db),
        "total_stock": total_stock,
        "average_product_price": round(avg_price, 2),
        "categories": categories,
    }


# ─── Users CRUD ───────────────────────────────────────────────────────────────
@app.get("/users", tags=["Users"])
def list_users():
    return {"data": list(users_db.values()), "total": len(users_db)}

@app.get("/users/{user_id}", tags=["Users"])
def get_user(user_id: str):
    if user_id not in users_db:
        raise HTTPException(status_code=404, detail="User not found")
    return users_db[user_id]

@app.post("/users", status_code=201, tags=["Users"])
def create_user(payload: UserCreate):
    user_id = str(uuid.uuid4())
    user = {
        "id": user_id,
        "name": payload.name,
        "email": payload.email,
        "role": payload.role,
        "created_at": datetime.utcnow().isoformat(),
    }
    users_db[user_id] = user
    return user

@app.put("/users/{user_id}", tags=["Users"])
def update_user(user_id: str, payload: UserUpdate):
    if user_id not in users_db:
        raise HTTPException(status_code=404, detail="User not found")
    user = users_db[user_id]
    if payload.name is not None:
        user["name"] = payload.name
    if payload.email is not None:
        user["email"] = payload.email
    if payload.role is not None:
        user["role"] = payload.role
    users_db[user_id] = user
    return user

@app.delete("/users/{user_id}", tags=["Users"])
def delete_user(user_id: str):
    if user_id not in users_db:
        raise HTTPException(status_code=404, detail="User not found")
    del users_db[user_id]
    return {"message": f"User {user_id} deleted successfully"}


# ─── Products CRUD ────────────────────────────────────────────────────────────
@app.get("/products", tags=["Products"])
def list_products():
    return {"data": list(products_db.values()), "total": len(products_db)}

@app.get("/products/{product_id}", tags=["Products"])
def get_product(product_id: str):
    if product_id not in products_db:
        raise HTTPException(status_code=404, detail="Product not found")
    return products_db[product_id]

@app.post("/products", status_code=201, tags=["Products"])
def create_product(payload: ProductCreate):
    product_id = str(uuid.uuid4())
    product = {
        "id": product_id,
        "name": payload.name,
        "price": payload.price,
        "category": payload.category,
        "stock": payload.stock,
        "created_at": datetime.utcnow().isoformat(),
    }
    products_db[product_id] = product
    return product

@app.put("/products/{product_id}", tags=["Products"])
def update_product(product_id: str, payload: ProductUpdate):
    if product_id not in products_db:
        raise HTTPException(status_code=404, detail="Product not found")
    product = products_db[product_id]
    if payload.name is not None:
        product["name"] = payload.name
    if payload.price is not None:
        product["price"] = payload.price
    if payload.category is not None:
        product["category"] = payload.category
    if payload.stock is not None:
        product["stock"] = payload.stock
    products_db[product_id] = product
    return product

@app.delete("/products/{product_id}", tags=["Products"])
def delete_product(product_id: str):
    if product_id not in products_db:
        raise HTTPException(status_code=404, detail="Product not found")
    del products_db[product_id]
    return {"message": f"Product {product_id} deleted successfully"}
