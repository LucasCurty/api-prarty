import { Component, computed } from '@angular/core';
import { DatePipe } from '@angular/common';
import { httpResource } from '@angular/common/http';

interface Health {
  status: string;
  version: string;
  environment: string;
  timestamp: string;
}

@Component({
  selector: 'app-root',
  imports: [DatePipe],
  templateUrl: './app.html',
  styleUrl: './app.css'
})
export class App {
  // URL relativa: mesma origem em produção e proxy em desenvolvimento.
  protected readonly health = httpResource<Health>(() => '/helth');

  protected readonly hasError = computed(() => this.health.error() !== undefined);
  protected readonly errorMessage = computed(() => this.health.error()?.message ?? '');
}
