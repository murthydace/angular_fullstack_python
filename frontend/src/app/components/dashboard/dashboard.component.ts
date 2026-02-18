import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ApiService } from '../../services/api.service';
import { Stats, HealthCheck } from '../../models/api.models';

@Component({
  selector: 'app-dashboard',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './dashboard.component.html',
  styleUrl: './dashboard.component.scss'
})
export class DashboardComponent implements OnInit {
  stats: Stats | null = null;
  health: HealthCheck | null = null;
  loading = true;
  error = '';

  constructor(private api: ApiService) { }

  ngOnInit() {
    this.loadData();
  }

  loadData() {
    this.loading = true;
    this.error = '';

    this.api.getHealth().subscribe({
      next: (h) => { this.health = h; },
      error: () => { this.error = 'Cannot connect to FastAPI backend. Make sure it is running on http://localhost:8000'; this.loading = false; }
    });

    this.api.getStats().subscribe({
      next: (s) => { this.stats = s; this.loading = false; },
      error: () => { this.loading = false; }
    });
  }
}
