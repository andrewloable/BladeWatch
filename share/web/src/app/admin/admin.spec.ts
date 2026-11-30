import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { TestBed } from '@angular/core/testing';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { Admin } from './admin';

describe('Admin', () => {
  let http: HttpTestingController;

  beforeEach(() => {
    TestBed.configureTestingModule({ providers: [provideHttpClient(), provideHttpClientTesting()] });
    http = TestBed.inject(HttpTestingController);
  });

  const flushAll = () => new Promise((r) => setTimeout(r, 0));
  const q = (f: any, sel: string) => (f.nativeElement as HTMLElement).querySelector(`[data-test="${sel}"]`) as HTMLElement | null;

  async function loggedIn(cars: any[] = [], shares: any[] = []) {
    const f = TestBed.createComponent(Admin);
    f.detectChanges();
    http.expectOne('/admin/api/session').flush(null, { status: 204, statusText: 'No Content' });
    await flushAll();
    http.expectOne('/admin/api/cars').flush(cars);
    await flushAll();
    http.expectOne('/admin/api/shares').flush(shares);
    await flushAll();
    f.detectChanges();
    return f;
  }

  it('shows the login form without a session, and the error for a wrong password', async () => {
    const f = TestBed.createComponent(Admin);
    f.detectChanges();
    http.expectOne('/admin/api/session').flush({ error: 'unauthorized' }, { status: 401, statusText: 'Unauthorized' });
    await flushAll();
    f.detectChanges();
    expect(q(f, 'login')).not.toBeNull();
    f.componentInstance.password = 'nope';
    const done = f.componentInstance.login();
    http.expectOne('/admin/api/login').flush({ error: 'bad_password' }, { status: 401, statusText: 'Unauthorized' });
    await done;
    f.detectChanges();
    expect(q(f, 'error')?.textContent).toContain('Wrong password');
  });

  it('generates a pairing code and shows it', async () => {
    const f = await loggedIn();
    const done = f.componentInstance.newCode();
    http.expectOne({ method: 'POST', url: '/admin/api/pairing-codes' }).flush({ code: 'ABCD-2345', expiresAt: Date.now() + 600_000 });
    await done;
    f.detectChanges();
    expect(q(f, 'code')?.textContent).toBe('ABCD-2345');
    expect(q(f, 'countdown')?.textContent).toContain('Valid for');
  });

  it('asks before revoking a car, and does nothing when the owner says no', async () => {
    const f = await loggedIn([{ id: 7, name: 'Seal', createdAt: 0, revoked: false }]);
    const ask = vi.fn().mockReturnValueOnce(false).mockReturnValueOnce(true);
    f.componentInstance.confirm = ask;
    await f.componentInstance.revoke(f.componentInstance.cars()[0]);
    http.expectNone('/admin/api/cars/7/revoke');
    const done = f.componentInstance.revoke(f.componentInstance.cars()[0]);
    http.expectOne({ method: 'POST', url: '/admin/api/cars/7/revoke' }).flush(null, { status: 204, statusText: 'No Content' });
    await flushAll();
    http.expectOne('/admin/api/cars').flush([{ id: 7, name: 'Seal', createdAt: 0, revoked: true }]);
    await flushAll();
    http.expectOne('/admin/api/shares').flush([]);
    await done;
    expect(ask).toHaveBeenCalledTimes(2);
    expect(f.componentInstance.cars()[0].revoked).toBe(true);
  });

  it('lists active shares and ends one after confirming', async () => {
    const f = await loggedIn([], [{ id: 'xyz', carName: 'Seal', createdAt: 0, lastUpdateAt: Date.now(), points: 12 }]);
    expect(q(f, 'share')?.textContent).toContain('Seal: 12 points');
    f.componentInstance.confirm = () => true;
    const done = f.componentInstance.end(f.componentInstance.shares()[0]);
    http.expectOne({ method: 'POST', url: '/admin/api/shares/xyz/end' }).flush(null, { status: 204, statusText: 'No Content' });
    await flushAll();
    http.expectOne('/admin/api/cars').flush([]);
    await flushAll();
    http.expectOne('/admin/api/shares').flush([]);
    await done;
    expect(f.componentInstance.shares()).toEqual([]);
  });
});
