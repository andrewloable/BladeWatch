import { Component } from '@angular/core';

/** Anything that is not a share link or the admin page. */
@Component({
  selector: 'app-not-found',
  template: `<main><h1>Nothing here</h1><p>Open the share link you were sent.</p></main>`,
  styles: `main { display: grid; place-content: center; min-height: 100vh; text-align: center; font-family: system-ui, sans-serif; }`,
})
export class NotFound {}
