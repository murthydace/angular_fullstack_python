import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../services/api.service';
import { Product, ProductCreate } from '../../models/api.models';

@Component({
  selector: 'app-products',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './products.component.html',
  styleUrl: './products.component.scss'
})
export class ProductsComponent implements OnInit {
  products: Product[] = [];
  loading = true;
  error = '';
  successMsg = '';

  showModal = false;
  editMode = false;
  editId = '';

  form: ProductCreate = { name: '', price: 0, category: '', stock: 0 };
  categories = ['Electronics', 'Furniture', 'Clothing', 'Books', 'Sports', 'Other'];

  constructor(private api: ApiService) { }

  ngOnInit() { this.loadProducts(); }

  loadProducts() {
    this.loading = true;
    this.api.getProducts().subscribe({
      next: (res) => { this.products = res.data; this.loading = false; },
      error: () => { this.error = 'Failed to load products.'; this.loading = false; }
    });
  }

  openCreate() {
    this.editMode = false;
    this.editId = '';
    this.form = { name: '', price: 0, category: 'Electronics', stock: 0 };
    this.showModal = true;
  }

  openEdit(p: Product) {
    this.editMode = true;
    this.editId = p.id;
    this.form = { name: p.name, price: p.price, category: p.category, stock: p.stock };
    this.showModal = true;
  }

  closeModal() { this.showModal = false; }

  submit() {
    if (!this.form.name || !this.form.category) return;

    if (this.editMode) {
      this.api.updateProduct(this.editId, this.form).subscribe({
        next: () => { this.showSuccess('Product updated!'); this.closeModal(); this.loadProducts(); },
        error: () => { this.error = 'Failed to update product.'; }
      });
    } else {
      this.api.createProduct(this.form).subscribe({
        next: () => { this.showSuccess('Product created!'); this.closeModal(); this.loadProducts(); },
        error: () => { this.error = 'Failed to create product.'; }
      });
    }
  }

  deleteProduct(id: string) {
    if (!confirm('Delete this product?')) return;
    this.api.deleteProduct(id).subscribe({
      next: () => { this.showSuccess('Product deleted!'); this.loadProducts(); },
      error: () => { this.error = 'Failed to delete product.'; }
    });
  }

  showSuccess(msg: string) {
    this.successMsg = msg;
    setTimeout(() => this.successMsg = '', 3000);
  }

  getStockClass(stock: number): string {
    if (stock === 0) return 'out';
    if (stock < 30) return 'low';
    return 'ok';
  }
}
