#!/usr/bin/env bash
set -euo pipefail
APP_DIR=/home/admin/siddhartha-portfolio
SITE=/etc/nginx/sites-available/default
SNIPPET=/etc/nginx/snippets/siddhartha-portfolio-locations.conf
UNIT=/etc/systemd/system/siddhartha-portfolio.service
MODE=install
if [[ "${1:-}" == "--check" ]]; then MODE=check; fi
if [[ $MODE == install && $EUID -ne 0 ]]; then echo 'Run with: sudo bash /home/admin/siddhartha-portfolio/deploy.sh' >&2; exit 1; fi
for f in index.html styles.css app.js content.json nginx-locations.conf siddhartha-portfolio.service server.js admin.html markdown.js writing-template.html posts.seed.json favicon.svg site.webmanifest robots.txt sitemap.xml og-cover.png 404.html; do [[ -r "$APP_DIR/$f" ]] || { echo "Missing $APP_DIR/$f" >&2; exit 1; }; done
[[ -r $SITE ]] || { echo "Nginx site config not found: $SITE" >&2; exit 1; }
if [[ $MODE == install ]]; then
  BACKUP="$SITE.before-portfolio.$(date -u +%Y%m%dT%H%M%SZ)"
  cp -a "$SITE" "$BACKUP"
  install -m 644 "$APP_DIR/index.html" "$APP_DIR/styles.css" "$APP_DIR/app.js" "$APP_DIR/content.json" "$APP_DIR/favicon.svg" "$APP_DIR/site.webmanifest" "$APP_DIR/robots.txt" "$APP_DIR/sitemap.xml" "$APP_DIR/og-cover.png" "$APP_DIR/markdown.js" "$APP_DIR/404.html" /var/www/html/
  install -m 644 "$APP_DIR/nginx-locations.conf" "$SNIPPET"
fi
python3 - "$SITE" "$MODE" <<'PY'
import pathlib,re,sys
p=pathlib.Path(sys.argv[1]); mode=sys.argv[2]; text=p.read_text()
inc='include /etc/nginx/snippets/siddhartha-portfolio-locations.conf;'
if inc in text:
    print('Portfolio proxy include already present.')
else:
    candidates=[]
    for m in re.finditer(r'(?m)^\s*server\s*\{', text):
        start=m.start(); brace=text.find('{',m.start()); depth=0; quote=None; comment=False; end=None
        for i in range(brace,len(text)): 
            ch=text[i]
            if comment:
                if ch=='\n': comment=False
                continue
            if quote:
                if ch=='\\': continue
                if ch==quote: quote=None
                continue
            if ch=='#': comment=True; continue
            if ch=='{': depth+=1
            # Nginx config braces are structural here
            elif ch=='}':
                depth-=1
                if depth==0: end=i+1; break
        if end:
            block=text[start:end]
            is_domain=re.search(r'(?m)^\s*server_name\b[^;]*\bsiddharthahadkhale\.com\.np\b',block)
            is_tls=re.search(r'(?m)^\s*listen\s+(?:\[[^\]]+\]:)?443\s+ssl\b',block)
            if is_domain and is_tls: candidates.append((start,end,block))
    if len(candidates)!=1:
        sys.exit('Expected exactly one existing HTTPS server block for the domain; found '+str(len(candidates))+'. No Nginx config was changed.')
    start,end,block=candidates[0]
    loc=re.search(r'(?m)^\s*location\s+',block)
    if not loc: sys.exit('No location block found in the HTTPS server; config left unchanged.')
    at=start+loc.start()
    text=text[:at]+'    '+inc+'\n\n'+text[at:]
    print('Added proxy include inside the existing domain HTTPS server block.')
if mode=='install': p.write_text(text)
PY
if [[ $MODE == check ]]; then echo 'Config target verified. To install, run: sudo bash /home/admin/siddhartha-portfolio/deploy.sh'; exit 0; fi
if ! nginx -t; then cp -a "$BACKUP" "$SITE"; echo 'Nginx test failed; original config restored from backup.' >&2; exit 1; fi
install -m 644 "$APP_DIR/siddhartha-portfolio.service" "$UNIT"
systemctl daemon-reload
systemctl enable siddhartha-portfolio
if systemctl is-active --quiet siddhartha-portfolio; then systemctl restart siddhartha-portfolio; else systemctl start siddhartha-portfolio; fi
systemctl reload nginx
echo 'Portfolio and admin API installed. Visit https://siddharthahadkhale.com.np/.'
echo 'Initial private admin password file: /home/admin/siddhartha-portfolio/.first-login-password'
