import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { TestBed } from '@angular/core/testing';
import { ActivatedRoute, convertToParamMap } from '@angular/router';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { MAP_FACTORY, MapView } from './map-view';
import { routeFits } from './route';
import { POLL_MS, Viewer } from './viewer';
import { ViewResponse } from './viewer-store';

const T0 = 1_796_000_000_000;

function response(seqs: [number, number, number][], over: Partial<ViewResponse> = {}): ViewResponse {
  const points = seqs.map(([seq, lat, lon]) => ({ seq, tMs: T0 + seq * 5000, lat, lon }));
  const lastP = points[points.length - 1];
  return {
    points,
    last: lastP ? { tMs: lastP.tMs, lat: lastP.lat, lon: lastP.lon, speedKmh: 42.4 } : null,
    distanceKm: 12.36,
    tripStartedAt: T0 - 65 * 60_000,
    lastUpdateAt: T0,
    serverTime: T0,
    ...over,
  };
}

describe('Viewer', () => {
  let http: HttpTestingController;
  let map: { [K in keyof MapView]: ReturnType<typeof vi.fn> };

  beforeEach(() => {
    vi.useFakeTimers();
    vi.setSystemTime(T0);
    map = { render: vi.fn(), fit: vi.fn(), center: vi.fn(), destroy: vi.fn() };
    TestBed.configureTestingModule({
      providers: [
        provideHttpClient(),
        provideHttpClientTesting(),
        { provide: MAP_FACTORY, useValue: () => map },
        { provide: ActivatedRoute, useValue: { snapshot: { paramMap: convertToParamMap({ id: 'abc' }) } } },
      ],
    });
    http = TestBed.inject(HttpTestingController);
  });

  afterEach(() => {
    vi.useRealTimers();
  });

  function create() {
    const fixture = TestBed.createComponent(Viewer);
    fixture.detectChanges();
    return fixture;
  }
  const text = (f: any, sel: string) => (f.nativeElement as HTMLElement).querySelector(`[data-test="${sel}"]`)?.textContent?.trim();

  it('loads everything first, then asks only for newer points', () => {
    const f = create();
    http.expectOne('/api/v1/view/abc').flush(response([[1, 6.1, 125.1], [2, 6.2, 125.2]]));
    f.detectChanges();
    expect(map.fit).toHaveBeenCalledOnce();
    expect(text(f, 'speed')).toBe('42 km/h');
    expect(text(f, 'distance')).toBe('12.4 km');
    expect(text(f, 'elapsed')).toBe('1 h 05 min');

    vi.advanceTimersByTime(POLL_MS);
    http.expectOne('/api/v1/view/abc?since=2').flush(response([[3, 6.3, 125.3]], { serverTime: T0 + POLL_MS, lastUpdateAt: T0 + POLL_MS }));
    expect(map.render).toHaveBeenLastCalledWith(
      [{ lat: 6.1, lon: 125.1 }, { lat: 6.2, lon: 125.2 }, { lat: 6.3, lon: 125.3 }],
      expect.objectContaining({ lat: 6.3, lon: 125.3 }),
    );
    expect(map.fit).toHaveBeenCalledOnce(); // the camera is not moved again unless following
    http.verify();
  });

  // BladeWatch-89yr's rule: two samples at one spot cannot be fitted.
  it('centres on the car instead of fitting two identical points', () => {
    create();
    http.expectOne('/api/v1/view/abc').flush(response([[1, 6.1, 125.1], [2, 6.1, 125.1]]));
    expect(map.fit).not.toHaveBeenCalled();
    expect(map.center).toHaveBeenCalledWith(expect.objectContaining({ lat: 6.1, lon: 125.1 }), 15);
  });

  it('shows the ended page on 404 and stops polling', () => {
    const f = create();
    http.expectOne('/api/v1/view/abc').flush({ error: 'not_found' }, { status: 404, statusText: 'Not Found' });
    f.detectChanges();
    expect(text(f, 'ended')).toContain('This share has ended');
    expect(text(f, 'panel')).toBeUndefined();
    vi.advanceTimersByTime(POLL_MS * 3);
    http.expectNone(() => true);
  });

  it('keeps the last state and says it is reconnecting on a network error', () => {
    const f = create();
    http.expectOne('/api/v1/view/abc').flush(response([[1, 6.1, 125.1]]));
    vi.advanceTimersByTime(POLL_MS);
    http.expectOne('/api/v1/view/abc?since=1').error(new ProgressEvent('error'));
    f.detectChanges();
    expect(text(f, 'reconnecting')).toBe('Reconnecting…');
    expect(text(f, 'speed')).toBe('42 km/h');
  });

  it('marks the position stale two minutes after it was taken, even while uploads continue', () => {
    const f = create();
    http.expectOne('/api/v1/view/abc').flush(response([[1, 6.1, 125.1]]));
    f.detectChanges();
    expect(text(f, 'stale')).toBeUndefined();
    vi.advanceTimersByTime(2 * 60_000 + 6000);
    // The car keeps sending heartbeats (fresh lastUpdateAt) but no new position: it is parked.
    for (const req of http.match(() => true)) {
      req.flush(response([], { serverTime: Date.now(), lastUpdateAt: Date.now(), last: { tMs: T0 + 5000, lat: 6.1, lon: 125.1, speedKmh: 0 } }));
    }
    f.detectChanges();
    expect(text(f, 'stale')).toContain('No new position');
    expect(text(f, 'ago')).toBe('2 min ago');
  });

  it('says how old the position is when the car shared while parked', () => {
    const f = create();
    const fiveHoursAgo = T0 - 5 * 3_600_000;
    http.expectOne('/api/v1/view/abc').flush({
      points: [{ seq: 1, tMs: fiveHoursAgo, lat: 6.1, lon: 125.1 }],
      last: { tMs: fiveHoursAgo, lat: 6.1, lon: 125.1, speedKmh: 0 },
      distanceKm: 0, tripStartedAt: T0 - 60_000, lastUpdateAt: T0, serverTime: T0,
    });
    f.detectChanges();
    expect(text(f, 'ago')).toBe('5 h ago');
    expect(text(f, 'stale')).toContain('No new position');
    expect(map.center).toHaveBeenCalledWith(expect.objectContaining({ lat: 6.1 }), 15);
  });

  it('follows the car when asked', () => {
    const f = create();
    http.expectOne('/api/v1/view/abc').flush(response([[1, 6.1, 125.1], [2, 6.2, 125.2]]));
    f.detectChanges();
    (f.nativeElement.querySelector('[data-test="follow"]') as HTMLButtonElement).click();
    vi.advanceTimersByTime(POLL_MS);
    http.expectOne('/api/v1/view/abc?since=2').flush(response([[3, 6.3, 125.3]]));
    expect(map.center).toHaveBeenLastCalledWith(expect.objectContaining({ lat: 6.3 }), 16);
  });
});

describe('routeFits', () => {
  it('needs two distinct positions', () => {
    expect(routeFits([])).toBe(false);
    expect(routeFits([{ lat: 1, lon: 1 }])).toBe(false);
    expect(routeFits([{ lat: 1, lon: 1 }, { lat: 1, lon: 1 }])).toBe(false);
    expect(routeFits([{ lat: 1, lon: 1 }, { lat: 1, lon: 2 }])).toBe(true);
  });
});
