import { HttpClient, HttpErrorResponse, HttpParams } from '@angular/common/http';
import { AfterViewInit, Component, ElementRef, OnDestroy, computed, inject, signal, viewChild } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { ago, duration, km, kmh } from '../shared/format';
import { MAP_FACTORY, MapView } from './map-view';
import { routeFits } from './route';
import { ViewResponse, ViewerStore } from './viewer-store';

/** How often the page asks the server for new positions. */
export const POLL_MS = 10000;

/**
 * The public share page, /s/:id. Shows the car's route since the trip started and where it is now,
 * refreshed every 10 s (the car sends at most that often), and a full-page "ended" state once the share is gone.
 */
@Component({
  selector: 'app-viewer',
  template: `
    @if (store.ended()) {
      <main class="ended" data-test="ended">
        <h1>This share has ended</h1>
        <p>The trip is over, or the owner stopped sharing.</p>
      </main>
    }
    <div class="map" #map [hidden]="store.ended()"></div>
    @if (!store.ended()) {
      <section class="panel" data-test="panel">
        @if (!store.loaded()) {
          <p>Loading…</p>
        } @else {
          <dl>
            <div><dt>Updated</dt><dd data-test="ago" [class.stale]="stale()">{{ agoText() }}</dd></div>
            <div><dt>Speed</dt><dd data-test="speed">{{ speedText() }}</dd></div>
            <div><dt>Distance</dt><dd data-test="distance">{{ distanceText() }}</dd></div>
            <div><dt>Time</dt><dd data-test="elapsed">{{ elapsedText() }}</dd></div>
          </dl>
          @if (stale()) {
            <p class="hint" data-test="stale">No new position for a while: the car may be parked or out of coverage.</p>
          }
          @if (store.reconnecting()) {
            <p class="hint" data-test="reconnecting">Reconnecting…</p>
          }
          <button type="button" data-test="follow" (click)="toggleFollow()">{{ follow() ? 'Following the car' : 'Follow the car' }}</button>
        }
      </section>
    }
  `,
  styles: `
    :host { display: block; position: fixed; inset: 0; }
    .map { position: absolute; inset: 0; }
    .panel { box-sizing: border-box; position: absolute; left: 50%; transform: translateX(-50%); bottom: 16px; z-index: 1000; width: min(420px, calc(100% - 24px));
      background: rgba(18, 24, 33, 0.92); color: #f1f5f9; border-radius: 12px; padding: 12px 16px; font: 15px/1.4 system-ui, sans-serif; }
    dl { display: grid; grid-template-columns: 1fr 1fr; gap: 6px 16px; margin: 0 0 8px; }
    dt { font-size: 12px; opacity: 0.7; } dd { margin: 0; font-size: 18px; font-weight: 600; }
    .stale { color: #fbbf24; } .hint { margin: 4px 0; font-size: 13px; color: #fbbf24; }
    button { width: 100%; margin-top: 6px; padding: 10px; border: 0; border-radius: 8px; background: #00b4d8; color: #04131a; font-weight: 600; font-size: 15px; }
    .ended { position: absolute; inset: 0; display: grid; place-content: center; text-align: center; padding: 24px;
      background: #0f172a; color: #f1f5f9; font-family: system-ui, sans-serif; }
  `,
})
export class Viewer implements AfterViewInit, OnDestroy {
  private readonly http = inject(HttpClient);
  private readonly id = inject(ActivatedRoute).snapshot.paramMap.get('id') ?? '';
  private readonly makeMap = inject(MAP_FACTORY);
  private readonly mapEl = viewChild.required<ElementRef<HTMLElement>>('map');

  readonly store = new ViewerStore();
  readonly follow = signal(false);
  /** Bumped every second so the "ago" and elapsed texts move between polls. */
  private readonly tick = signal(0);

  private map?: MapView;
  private pollTimer?: ReturnType<typeof setInterval>;
  private clockTimer?: ReturnType<typeof setInterval>;

  readonly stale = computed(() => (this.tick(), this.store.isStale()));
  readonly agoText = computed(() => (this.tick(), ago(this.store.serverNow() - this.store.positionAt())));
  readonly speedText = computed(() => {
    const c = this.store.current();
    return c ? kmh(c.speedKmh) : '—';
  });
  readonly distanceText = computed(() => km(this.store.distanceKm()));
  readonly elapsedText = computed(() => (this.tick(), duration(this.store.serverNow() - this.store.tripStartedAt())));

  ngAfterViewInit(): void {
    this.map = this.makeMap(this.mapEl().nativeElement);
    this.poll();
    this.pollTimer = setInterval(() => this.poll(), POLL_MS);
    this.clockTimer = setInterval(() => this.tick.update((t) => t + 1), 1000);
  }

  ngOnDestroy(): void {
    this.stop();
    this.map?.destroy();
  }

  toggleFollow(): void {
    this.follow.update((f) => !f);
    const c = this.store.current();
    if (this.follow() && c) this.map?.center(c, 16);
  }

  poll(): void {
    if (this.store.ended()) return;
    let params = new HttpParams();
    if (this.store.lastSeq > 0) params = params.set('since', this.store.lastSeq);
    this.http.get<ViewResponse>(`/api/v1/view/${encodeURIComponent(this.id)}`, { params }).subscribe({
      next: (r) => this.onData(r),
      error: (e: HttpErrorResponse) => {
        if (e.status === 404) {
          this.store.markEnded();
          this.stop();
        } else {
          this.store.markFailing();
        }
      },
    });
  }

  private onData(r: ViewResponse): void {
    const first = !this.store.loaded();
    this.store.apply(r);
    const trace = this.store.trace();
    const current = this.store.current();
    this.map?.render(trace, current);
    if (first) {
      if (routeFits(trace)) this.map?.fit(trace);
      else if (current) this.map?.center(current, 15);
    } else if (this.follow() && current) {
      this.map?.center(current, 16);
    }
  }

  private stop(): void {
    clearInterval(this.pollTimer);
    clearInterval(this.clockTimer);
  }
}
