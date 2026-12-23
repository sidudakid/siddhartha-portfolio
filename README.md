# Siddhartha Hadkhale — portfolio

Responsive portfolio with an authenticated admin, editable projects/profile/SEO, a publishable technical-writing section, server-rendered article pages, dynamic sitemap/RSS, social previews and a private-by-default résumé upload flow. No npm dependencies are required.

## Deploy on the VPS

Nginx and Certbot/HTTPS are already active. The deployment script preserves the existing Certbot-managed site configuration and inserts the portfolio snippet into the domain’s HTTPS server block. Preview its checks with:

    bash /home/admin/siddhartha-portfolio/deploy.sh --check

Install/update with:

    sudo bash /home/admin/siddhartha-portfolio/deploy.sh

The script installs the frontend/SEO files, tests Nginx, restarts the backend to load API changes, and reloads Nginx. It does not publish a résumé unless one is uploaded from the admin panel.

## Admin editor

Open <https://siddharthahadkhale.com.np/admin>. Sign in with the private server password, then change it under Account security. The responsive editor has section navigation, save status, pre-publish checks, SEO title/description preview and character counts, structured editors for profile, education, projects, skills, stats, awards and interests, and résumé management. Download a JSON backup anytime; Restore backup loads it as a draft for review before you save. Unsaved drafts trigger a leave-page warning.

In **Blogs & technical write-ups**, create or edit Markdown posts, preview the sanitized rendering, and save as a private draft or publish. Public articles have stable `/writing/<slug>/` URLs, canonical/OG metadata, `BlogPosting` structured data, and appear in the generated sitemap and RSS feed. Drafts are kept in the private `.posts.json` store, excluded from public APIs, and backed up before each save. Published slugs cannot be changed; change a post to Draft to unpublish it. Three initial write-ups are seeded on the first server start.

In the Résumé section, choose a PDF up to 5 MB and confirm the public disclosure. Once uploaded, a Résumé link appears on the homepage and the PDF is available at /resume.pdf. Replacing/removing it keeps a private copy under backups/; removal unpublishes it. The PDF attached in chat is not published automatically.

Content is validated and backed up before each save. Admin sessions use HttpOnly/Secure/SameSite cookies, CSRF checks, scrypt password hashes and login throttling. Keep .first-login-password private; delete it after setting a new password.

## Checks

    node --check app.js
    node --check server.js
    bash -n deploy.sh
    bash deploy.sh --check

## Google indexing

After deployment, add the domain as a Domain property in Google Search Console and complete its DNS ownership verification in Cloudflare. Then submit `https://siddharthahadkhale.com.np/sitemap.xml` under Sitemaps, and use URL inspection for the homepage to request indexing. Keep the site publicly reachable over HTTPS and add real project detail as it grows. Search ranking position is decided by Google and cannot be guaranteed; indexing and authority build over time.
