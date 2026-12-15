Invoice Desk by Chef’s Kiss - Netlify package

1. Log in at https://app.netlify.com/drop
2. Drag this folder (the one containing index.html and the guide folder) onto the page.
3. Netlify gives you a live link in a few seconds.

Keep index.html and the guide folder together. The guide images load from the guide folder.

ONLINE ACCOUNTS (optional): see SETUP-ONLINE.txt. Without it the app works as before, saved on each device only.
Files: index.html, config.js, admin.html, setup.sql, sw.js, manifest.webmanifest, _headers, guide/, icons/, fonts/. Upload all of them.

INSTALL AS AN APP (PWA): once the site is live on https (Netlify gives you that), people can install it.
Android/Chrome: an "Install app" button appears in the app, or use the browser menu > Install app.
iPhone: Safari > Share > Add to Home Screen.
After it has loaded once, it opens offline. When you upload a new version, change VERSION in sw.js (for example invoice-desk-v3 (this build is v2)) so phones pick up the update.
