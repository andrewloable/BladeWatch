/** A position on the map. */
export interface LatLon {
  lat: number;
  lon: number;
}

/**
 * Whether the camera can be fitted to these points: at least two DISTINCT positions. Two samples at
 * one spot are a zero-area box with no zoom, which crashed BladeWatch's own trip detail on a 0 km
 * trip (BladeWatch-89yr); the same rule applies here.
 */
export function routeFits(points: LatLon[]): boolean {
  const first = points[0];
  return !!first && points.some((p) => p.lat !== first.lat || p.lon !== first.lon);
}
