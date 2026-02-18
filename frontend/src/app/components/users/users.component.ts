import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../services/api.service';
import { User, UserCreate } from '../../models/api.models';

@Component({
  selector: 'app-users',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './users.component.html',
  styleUrl: './users.component.scss'
})
export class UsersComponent implements OnInit {
  users: User[] = [];
  loading = true;
  error = '';
  successMsg = '';

  showModal = false;
  editMode = false;
  editId = '';

  form: UserCreate = { name: '', email: '', role: 'User' };
  roles = ['Admin', 'User', 'Manager', 'Viewer'];

  constructor(private api: ApiService) { }

  ngOnInit() { this.loadUsers(); }

  loadUsers() {
    this.loading = true;
    this.api.getUsers().subscribe({
      next: (res) => { this.users = res.data; this.loading = false; },
      error: () => { this.error = 'Failed to load users.'; this.loading = false; }
    });
  }

  openCreate() {
    this.editMode = false;
    this.editId = '';
    this.form = { name: '', email: '', role: 'User' };
    this.showModal = true;
  }

  openEdit(user: User) {
    this.editMode = true;
    this.editId = user.id;
    this.form = { name: user.name, email: user.email, role: user.role };
    this.showModal = true;
  }

  closeModal() { this.showModal = false; }

  submit() {
    if (!this.form.name || !this.form.email) return;

    if (this.editMode) {
      this.api.updateUser(this.editId, this.form).subscribe({
        next: () => { this.showSuccess('User updated!'); this.closeModal(); this.loadUsers(); },
        error: () => { this.error = 'Failed to update user.'; }
      });
    } else {
      this.api.createUser(this.form).subscribe({
        next: () => { this.showSuccess('User created!'); this.closeModal(); this.loadUsers(); },
        error: () => { this.error = 'Failed to create user.'; }
      });
    }
  }

  deleteUser(id: string) {
    if (!confirm('Delete this user?')) return;
    this.api.deleteUser(id).subscribe({
      next: () => { this.showSuccess('User deleted!'); this.loadUsers(); },
      error: () => { this.error = 'Failed to delete user.'; }
    });
  }

  showSuccess(msg: string) {
    this.successMsg = msg;
    setTimeout(() => this.successMsg = '', 3000);
  }

  getRoleBadgeClass(role: string): string {
    const map: Record<string, string> = { Admin: 'red', Manager: 'orange', User: 'blue', Viewer: 'gray' };
    return map[role] || 'blue';
  }
}
