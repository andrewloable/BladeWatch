import { Routes } from '@angular/router';

export const routes: Routes = [
  { path: 's/:id', loadComponent: () => import('./viewer/viewer').then((m) => m.Viewer) },
  { path: 'admin', loadComponent: () => import('./admin/admin').then((m) => m.Admin) },
  { path: '**', loadComponent: () => import('./not-found').then((m) => m.NotFound) },
];
