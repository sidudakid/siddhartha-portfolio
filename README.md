# Siddhartha Hadkhale — portfolio

Responsive custom portfolio, original CSS/SVG illustrations, structured content and a Node.js admin API (no npm dependencies). Résumé-based copy; the résumé phone number is not published.

## Deploy to the existing VPS

Nginx and Certbot/HTTPS are already active. Preserve the current Certbot-managed Nginx file; do not replace it with a standalone site config. The portfolio files are ready at /home/admin/siddhartha-portfolio. From SSH, run:

    cd /home/admin/siddhartha-portfolio
    sudo install -m 644 index.html styles.css app.js content.json /var/www/html/
    sudo install -m 644 nginx-locations.conf /etc/nginx/snippets/siddhartha-portfolio-locations.conf
    sudo cp /etc/nginx/sites-available/default /etc/nginx/sites-available/default.before-portfolio
    sudo nano /etc/nginx/sites-available/default

In the domain's existing HTTPS (listen 443 ssl) server block, add this one line inside the braces:

    include /etc/nginx/snippets/siddhartha-portfolio-locations.conf;

Save, then test/reload and enable the admin API:

    sudo nginx -t && sudo systemctl reload nginx
    sudo install -m 644 siddhartha-portfolio.service /etc/systemd/system/siddhartha-portfolio.service
    sudo systemctl daemon-reload && sudo systemctl enable --now siddhartha-portfolio

Do not put the include in the HTTP redirect block. This preserves the current TLS certificate and redirects. If Certbot's server blocks differ, inspect them before editing; the include belongs only in the HTTPS server for this domain.

## Admin

After the service starts, read the initial random password privately over SSH: cat /home/admin/siddhartha-portfolio/.first-login-password. Then visit https://siddharthahadkhale.com.np/admin and change the password immediately. Never publish or paste that password into chat. It is generated once and stored in a mode-0600 file; the app stores a scrypt hash, uses HttpOnly/Secure/SameSite sessions, CSRF checks and login throttling, and makes a private backup before each content save. The editor uses JSON so you can change the profile, projects, skills, awards and education. Download a JSON backup before major edits.

Check status with: sudo systemctl status siddhartha-portfolio; logs with: sudo journalctl -u siddhartha-portfolio -n 50.

The admin requires HTTPS; don't submit its password over HTTP.
