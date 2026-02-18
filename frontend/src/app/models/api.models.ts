export interface User {
    id: string;
    name: string;
    email: string;
    role: string;
    created_at: string;
}

export interface UserCreate {
    name: string;
    email: string;
    role?: string;
}

export interface Product {
    id: string;
    name: string;
    price: number;
    category: string;
    stock: number;
    created_at: string;
}

export interface ProductCreate {
    name: string;
    price: number;
    category: string;
    stock: number;
}

export interface ListResponse<T> {
    data: T[];
    total: number;
}

export interface Stats {
    total_users: number;
    total_products: number;
    total_stock: number;
    average_product_price: number;
    categories: string[];
}

export interface HealthCheck {
    status: string;
    timestamp: string;
    users_count: number;
    products_count: number;
}
