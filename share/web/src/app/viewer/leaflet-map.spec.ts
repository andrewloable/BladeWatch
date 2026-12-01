import { describe, expect, it } from 'vitest';
import { TILE_OPTIONS } from './leaflet-map';

describe('leaflet map tiles', () => {
  // OSM blocks tile requests with no Referer; the page itself sends none (index.html).
  it('send only the origin as Referer, never the share path', () => {
    expect(TILE_OPTIONS.referrerPolicy).toBe('strict-origin');
  });
});
