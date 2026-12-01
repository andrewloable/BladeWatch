import * as L from 'leaflet';
import type { MapView } from './map-view';
import type { LatLon } from './route';

/**
 * OpenStreetMap refuses tile requests with no Referer (403 "Access blocked", BladeWatch-1ux8.14), and
 * the page sends none so the share link never leaks. The tiles alone send the ORIGIN: the share id is
 * in the path, which strict-origin never sends.
 */
export const TILE_OPTIONS: L.TileLayerOptions = {
  maxZoom: 19,
  attribution: '&copy; OpenStreetMap contributors',
  referrerPolicy: 'strict-origin',
};

/** The Leaflet map: OpenStreetMap tiles, a polyline for the trace, a dot for the car. */
export function leafletMap(el: HTMLElement): MapView {
  const map = L.map(el, { zoomControl: true, attributionControl: true }).setView([0, 0], 2);
  L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', TILE_OPTIONS).addTo(map);
  const line = L.polyline([], { color: '#00b4d8', weight: 5, opacity: 0.9 }).addTo(map);
  // A circle marker needs no image files (Leaflet's default marker icons would).
  const car = L.circleMarker([0, 0], { radius: 9, color: '#ffffff', weight: 3, fillColor: '#e63946', fillOpacity: 1 });
  const ll = (p: LatLon) => L.latLng(p.lat, p.lon);
  return {
    render(trace, current) {
      line.setLatLngs(trace.map(ll));
      if (current) {
        car.setLatLng(ll(current));
        if (!map.hasLayer(car)) car.addTo(map);
      }
    },
    fit(trace) {
      map.fitBounds(L.latLngBounds(trace.map(ll)), { padding: [32, 32] });
    },
    center(p, zoom) {
      map.setView(ll(p), zoom);
    },
    destroy() {
      map.remove();
    },
  };
}
