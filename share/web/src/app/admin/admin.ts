import { HttpClient } from '@angular/common/http';
import { Component, OnDestroy, OnInit, computed, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { firstValueFrom } from 'rxjs';
import { ago } from '../shared/format';

interface Car { id: number; name: string; createdAt: number; revoked: boolean; }
interface Share { id: string; carName: string; createdAt: number; lastUpdateAt: number; points: number; }

/**
 * The owner's admin page, /admin, served only on the LAN-only listener: log in, make a pairing code
 * for the car, revoke cars, end shares.
 */
@Component({
  selector: 'app-admin',
  imports: [FormsModule],
  template: `
    <main>
      <h1>BladeWatch share server</h1>
      @if (loggedIn() === false) {
        <form (ngSubmit)="login()" data-test="login">
          <label>Admin password <input type="password" name="password" [(ngModel)]="password" autocomplete="current-password" required /></label>
          <button type="submit">Log in</button>
          @if (error()) { <p class="error" data-test="error">{{ error() }}</p> }
        </form>
      } @else if (loggedIn()) {
        <section>
          <h2>Pair a car</h2>
          <p>Enter this code with the server address in BladeWatch: Settings &gt; Trip Sharing. It works once.</p>
          <button type="button" data-test="new-code" (click)="newCode()">Generate pairing code</button>
          @if (code(); as c) {
            <p class="code" data-test="code">{{ c.code }}</p>
            <p data-test="countdown">{{ countdown() }}</p>
          }
        </section>
        <section>
          <h2>Cars</h2>
          @if (cars().length === 0) { <p>No paired car yet.</p> }
          <ul>
            @for (c of cars(); track c.id) {
              <li data-test="car">{{ c.name }}
                @if (c.revoked) { <em>(revoked)</em> } @else {
                  <button type="button" data-test="revoke" (click)="revoke(c)">Revoke</button>
                }
              </li>
            }
          </ul>
        </section>
        <section>
          <h2>Active shares</h2>
          @if (shares().length === 0) { <p>Nothing is being shared.</p> }
          <ul>
            @for (s of shares(); track s.id) {
              <li data-test="share">{{ s.carName }}: {{ s.points }} points, updated {{ since(s.lastUpdateAt) }}
                <button type="button" data-test="end" (click)="end(s)">End</button>
              </li>
            }
          </ul>
        </section>
        <button type="button" (click)="logout()">Log out</button>
      }
    </main>
  `,
  styles: `
    main { max-width: 640px; margin: 24px auto; padding: 0 16px; font: 15px/1.5 system-ui, sans-serif; }
    .code { font: 700 32px/1.2 ui-monospace, monospace; letter-spacing: 0.1em; }
    .error { color: #b91c1c; } li { margin: 6px 0; } button { margin-left: 8px; }
  `,
})
export class Admin implements OnInit, OnDestroy {
  private readonly http = inject(HttpClient);
  /** null while checking, then whether a session exists. */
  readonly loggedIn = signal<boolean | null>(null);
  readonly error = signal('');
  readonly code = signal<{ code: string; expiresAt: number } | null>(null);
  readonly cars = signal<Car[]>([]);
  readonly shares = signal<Share[]>([]);
  password = '';
  private readonly nowMs = signal(Date.now());
  private timer?: ReturnType<typeof setInterval>;

  /** The browser's confirm(), replaced in tests. */
  confirm: (message: string) => boolean = (m) => window.confirm(m);

  readonly countdown = computed(() => {
    const c = this.code();
    if (!c) return '';
    const left = Math.max(0, Math.round((c.expiresAt - this.nowMs()) / 1000));
    return left > 0 ? `Valid for ${Math.floor(left / 60)}:${String(left % 60).padStart(2, '0')}` : 'Expired: generate a new one';
  });

  async ngOnInit(): Promise<void> {
    this.timer = setInterval(() => this.nowMs.set(Date.now()), 1000);
    try {
      await firstValueFrom(this.http.get('/admin/api/session'));
      this.loggedIn.set(true);
      await this.refresh();
    } catch {
      this.loggedIn.set(false);
    }
  }

  ngOnDestroy(): void {
    clearInterval(this.timer);
  }

  since(t: number): string {
    return ago(this.nowMs() - t);
  }

  async login(): Promise<void> {
    this.error.set('');
    try {
      await firstValueFrom(this.http.post('/admin/api/login', { password: this.password }));
      this.password = '';
      this.loggedIn.set(true);
      await this.refresh();
    } catch (e: any) {
      this.error.set(e?.status === 429 ? 'Too many attempts: wait a minute.' : 'Wrong password.');
    }
  }

  async logout(): Promise<void> {
    await firstValueFrom(this.http.post('/admin/api/logout', {})).catch(() => undefined);
    this.loggedIn.set(false);
  }

  async newCode(): Promise<void> {
    this.code.set(await firstValueFrom(this.http.post<{ code: string; expiresAt: number }>('/admin/api/pairing-codes', {})));
  }

  async revoke(c: Car): Promise<void> {
    if (!this.confirm(`Revoke "${c.name}"? It will no longer be able to share, and its current share ends.`)) return;
    await firstValueFrom(this.http.post(`/admin/api/cars/${c.id}/revoke`, {}));
    await this.refresh();
  }

  async end(s: Share): Promise<void> {
    if (!this.confirm(`End the share of "${s.carName}"? The link stops working.`)) return;
    await firstValueFrom(this.http.post(`/admin/api/shares/${encodeURIComponent(s.id)}/end`, {}));
    await this.refresh();
  }

  async refresh(): Promise<void> {
    this.cars.set(await firstValueFrom(this.http.get<Car[]>('/admin/api/cars')));
    this.shares.set(await firstValueFrom(this.http.get<Share[]>('/admin/api/shares')));
  }
}
