import { InjectionToken } from '@angular/core';
import type { LatLon } from './route';

/** What the viewer needs from a map; Leaflet in the app, a fake in tests. */
export interface MapView {
  /** Draw the whole trace and the current position. */
  render(trace: LatLon[], current: LatLon | null): void;
  /** Fit the camera to the trace (only called when routeFits). */
  fit(trace: LatLon[]): void;
  /** Centre on one position. */
  center(p: LatLon, zoom: number): void;
  destroy(): void;
}

/** Creates the map inside an element. */
export type MapFactory = (el: HTMLElement) => MapView;

export const MAP_FACTORY = new InjectionToken<MapFactory>('MAP_FACTORY');
