# Deploying the Missfitness admin panel

The compose project `missfitness-admin` runs one container, `web`: nginx serving the built Vue app on
`127.0.0.1:8100`. The host nginx terminates HTTPS for `missfitness.tajsoft.tj` and proxies to it. The API is a separate
project (`abdurazzoq9050/fitness`, its own `deploy/README.md`).

Only `missfitness` (this client's branch) is deployed, by hand: an operator pushes `missfitness` and runs `deploy/deploy.sh`
on the server. `main` and `master` (mubingym) are never deployed here.

## Deploy

```bash
cd /var/www/missfitness/frontend && deploy/deploy.sh
```

The API address `https://missfitnessbackend.tajsoft.tj` is written in the source (`src/`) and in the page's
Content-Security-Policy (`docker/nginx.conf`): change both.

## Rollback

- **Normal:** `git revert <bad commit>` on `missfitness`, push, run `deploy/deploy.sh`.
- **Urgent:** on the server `git reset --hard <good commit>`, then
  `docker compose build --pull && docker compose up -d --wait`. The next `deploy/deploy.sh` returns to `missfitness`.

## First launch

1. Checkout and `.env` (as the operator user, in the docker group):
   ```bash
   git clone -b missfitness https://github.com/TajSoft-Group/Fitness_Front.git /var/www/missfitness/frontend
   cd /var/www/missfitness/frontend
   cp .env.example .env      # PORT=8100
   deploy/deploy.sh
   curl -sI http://127.0.0.1:8100/
   ```
2. Host nginx and HTTPS, after `missfitness.tajsoft.tj` points to this server:
   ```bash
   sudo cp deploy/missfitness-admin.conf /etc/nginx/sites-available/missfitness-admin.conf
   sudo ln -s /etc/nginx/sites-available/missfitness-admin.conf /etc/nginx/sites-enabled/
   sudo nginx -t && sudo systemctl reload nginx
   sudo certbot --nginx --cert-name missfitness.tajsoft.tj -d missfitness.tajsoft.tj --redirect --hsts
   ```
   The server keeps a **copy** of `deploy/missfitness-admin.conf`, never a link into this checkout: certbot writes HTTPS
   into it, and a deploy would wipe that. When the repo file changes, copy it again and run
   `sudo certbot --nginx --cert-name missfitness.tajsoft.tj -d missfitness.tajsoft.tj --reinstall --redirect --hsts`.
3. The API must allow the new origin: its CORS config currently allows every origin (`nelmio_cors.yaml`).

## Notes

- The page may load only from itself, the API, Google Fonts and jsDelivr (Chart.js in `index.html`).
  A new external script, font or image host must be added to the CSP in `docker/nginx.conf`, or the browser blocks it.
- Logs: `docker compose logs -f web`.
