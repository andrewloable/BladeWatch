import { signal } from '@angular/core';
import type { LatLon } from './route';

/** The viewer API's response (share/API.md). */
export interface ViewResponse {
  points: { seq: number; tMs: number; lat: number; lon: number }[];
  last: { tMs: number; lat: number; lon: number; speedKmh: number } | null;
  distanceKm: number;
  tripStartedAt: number;
  lastUpdateAt: number;
  serverTime: number;
}

/** After this long without an update the position is shown as stale. */
export const STALE_MS = 2 * 60 * 1000;

/**
 * The state of one share page: the trace accumulated from incremental responses, the figures, and
 * whether the share has ended or the connection is failing. Pure state, no HTTP or timers.
 */
export class ViewerStore {
  readonly trace = signal<LatLon[]>([]);
  readonly current = signal<ViewResponse['last']>(null);
  readonly distanceKm = signal(0);
  readonly tripStartedAt = signal(0);
  readonly lastUpdateAt = signal(0);
  readonly ended = signal(false);
  readonly reconnecting = signal(false);
  readonly loaded = signal(false);
  /** serverTime - local time at the last response, so "ago" uses the server's clock. */
  private offsetMs = 0;
  lastSeq = 0;

  /** The local clock (tests replace it). */
  now: () => number = () => Date.now();

  readonly serverNow = () => this.now() + this.offsetMs;

  /**
   * Whether the position is stale now. A plain method, not a computed: it depends on the clock,
   * which is not a signal, so a computed would never notice time passing (the page reads it under
   * its one-second tick).
   */
  isStale(): boolean {
    return this.loaded() && this.serverNow() - this.positionAt() > STALE_MS;
  }

  /**
   * When the shown position was taken: the last point's own time. Not the last upload, which the car
   * sends every 30 s even while parked; a parked car's GPS stops updating, and the page must say how
   * old the position is (measured 2026-12-01: a parked car's last fix was 5.6 h old). Before the
   * first point, the last upload.
   */
  positionAt(): number {
    return this.current()?.tMs ?? this.lastUpdateAt();
  }

  /** Fold a response in. Returns true when new points arrived. */
  apply(r: ViewResponse): boolean {
    this.offsetMs = r.serverTime - this.now();
    const fresh = r.points.filter((p) => p.seq > this.lastSeq);
    if (fresh.length) {
      this.trace.update((t) => [...t, ...fresh.map((p) => ({ lat: p.lat, lon: p.lon }))]);
      this.lastSeq = fresh[fresh.length - 1].seq;
    }
    this.current.set(r.last);
    this.distanceKm.set(r.distanceKm);
    this.tripStartedAt.set(r.tripStartedAt);
    this.lastUpdateAt.set(r.lastUpdateAt);
    this.reconnecting.set(false);
    this.loaded.set(true);
    return fresh.length > 0;
  }

  /** The share is gone (404): stop for good. */
  markEnded(): void {
    this.ended.set(true);
  }

  /** A network error: keep what is shown, say so. */
  markFailing(): void {
    this.reconnecting.set(true);
  }
}
