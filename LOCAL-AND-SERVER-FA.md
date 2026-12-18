# اجرای OMID-3xUI روی کامپیوتر شخصی یا سرور شخصی

این نسخه از 3X-UI (شاخه OMID) طوری تنظیم شده که بدون Railway هم اجرا شود: روی ویندوز به‌صورت محلی،
یا روی سرور شخصی با Docker. لایه اختصاصی OMID همان چیزی است که پنل، سرور سابسکریپشن و تا ۱۰ اینباند
(پورت‌های داخلی 8081 تا 8090) را پشت یک پورت عمومی (`2053`) با Nginx ارائه می‌دهد.

> این پنل برای استفاده شخصی است. سرویس‌های پراکسی/VPN را روی پلتفرم‌هایی که اجازه نمی‌دهند یا قوانینشان
> را دور نمی‌زنید؛ روی سرور شخصی یا شبکه محلی خودتان اجرا کنید.

## ۱) ویندوز (اجرای محلی)

### دریافت یا ساخت بسته

- **بسته آماده:** از بخش Releases همین مخزن، فایل `OMID-3x-ui-windows-amd64.zip` را دانلود کنید
  (ریلیز `v2.0.0` قدیمی‌تر از آخرین سینک است).
- **ساخت از همین سورس:**
  - از GitHub Actions: ورک‌فلو `Build OMID-3x-ui Windows release ZIP` را اجرا کنید (یا تگ `v*` بزنید)
    و artifact با نام `OMID-3x-ui-windows-amd64` را بردارید.
  - یا روی سیستم خودتان با Go، MinGW (برای SQLite) و Node 26: مراحل داخل
    `.github/workflows/build-windows-release.yml` را دنبال کنید.

### اجرا

۱. ZIP را کامل استخراج کنید (پوشه `x-ui`).
۲. `START-OMID.bat` را اجرا کنید. پنجره مشکی را باز نگه دارید.
۳. نشانی پنل: `http://127.0.0.1:2053/`
۴. در اولین اجرا، نام کاربری و رمز عبور تصادفی در همان پنجره چاپ می‌شود
   (بخشی از خط `Username: ... Password: ...`). کپی کنید و بعد از ورود تغییرشان دهید.
۵. پایگاه‌داده `3x-ui.db` کنار `3x-ui.exe` ساخته می‌شود؛ برای پشتیبان‌گیری کل پوشه را کپی کنید.

نکته‌ها:
- در ویندوز Nginx و Supervisor اجرا نمی‌شوند؛ پنل روی `2053`، سرور ساب روی `2096` و هر اینباند روی
  پورت خودش گوش می‌دهد. مسیر ساب (و JSON و Clash) در تنظیمات پنل، بخش Subscription، دیده و تغییر داده می‌شود.
- Fail2ban روی ویندوز نیست.
- اگر فایروال ویندوز اجازه خواست، فقط برای شبکه‌ای که به آن اعتماد دارید اجازه بدهید.

## ۲) سرور شخصی با Docker (لینوکس، یا Docker Desktop روی ویندوز)

پیش‌نیاز: Docker Engine و افزونه Compose. پورت `2053` (و هر پورت دیگری که لازم دارید) در فایروال سرور باز باشد.

```bash
docker compose -f docker-compose.personal.yml up -d --build
```

برای دیدن نام کاربری/رمز ساخته‌شده در اجرای اول (فقط یک بار چاپ می‌شود):

```bash
docker compose -f docker-compose.personal.yml logs omid-3xui | grep -i "Username:"
```

سپس پنل: `http://SERVER-IP:2053/`

- داده‌ها در پوشه‌های کنار compose ذخیره می‌شوند: `./db/` (پایگاه‌داده)، `./cert/`، `./acme/`.
  برای پشتیبان‌گیری از `./db/` کپی بگیرید.
- به‌روزرسانی: فایل‌های سورس جدید را جایگزین کنید و دوباره `up -d --build` بزنید (پوشه‌های `db/` و `cert/` دست‌نخورده می‌مانند).
- اگر سرور `NET_ADMIN` ندارد، `XUI_ENABLE_FAIL2BAN: "false"` بگذارید.

### دامنه و HTTPS (پیشنهادی برای اینترنت)

Nginx داخل کانتینر فقط HTTP است. برای دامنه و گواهی، یک reverse proxy با TLS جلوی پورت `2053` بگذارید
(Caddy، Nginx با Let's Encrypt، یا Cloudflare Tunnel). نمونه Caddyfile:

```
panel.example.com {
    reverse_proxy 127.0.0.1:2053
}
```

Caddy خودش `X-Forwarded-Proto: https` و `Host` را می‌فرستد؛ Nginx داخلی آن را به پنل می‌رساند.
در این حالت `XUI_PUBLIC_URL` را در compose خالی بگذارید تا لینک‌های ساب `https://<subDomain یا دامنه>` ساخته شوند.
در تنظیمات پنل، `webDomain`/`subDomain` را دامنه خودتان بگذارید و در هر اینباند از **External Proxy**
با دامنه، پورت `443`، TLS روشن و مسیر `/wsN`/`/huN`/`/xhN` (یا مسیر دلخواه) استفاده کنید.

### اجرای مستقیم HTTP بدون دامنه (شبکه محلی یا تست)

اگر TLS ندارید و مستقیم با `http://SERVER-IP:2053` وصل می‌شوید، در `docker-compose.personal.yml` مقدار
`XUI_PUBLIC_URL` را به همان نشانی عمومی تنظیم کنید:

```yaml
      XUI_PUBLIC_URL: "http://203.0.113.5:2053"
```

تا لینک‌های سابسکریپشن هم `http://203.0.113.5:2053/sub/...` ساخته شوند. بدون TLS، رمز ورود و ترافیک
روی شبکه رمزنگاری نمی‌شود؛ برای اینترنت عمومی توصیه نمی‌شود.

### اینباندها روی یک پورت

اینباندی که داخل کانتینر روی پورت `N` (بین `8081` تا `8090`) و `Listen IP = 127.0.0.1` ساخته‌اید، از این مسیرها در دسترس است:

| Transport | مسیر پیش‌فرض | هدف داخلی |
| --- | --- | --- |
| WebSocket | `/wsN` | `127.0.0.1:N` |
| HTTPUpgrade | `/huN` | `127.0.0.1:N` |
| XHTTP | `/xhN` | `127.0.0.1:N` |

مثال: VLESS + WS روی پورت `8083` ← مسیر اینباند را `/ws8083` بگذارید. (مسیر قدیمی `/ws` به `8081` می‌رود.)
برای مسیر دلخواه، در compose متغیر `OMID_ROUTES` را مثل `/my-secret=8081,/video=8082` تنظیم کنید.
مسیرهای `/sub`، `/json`، `/clash`، `/mihomo`، `/clash-legacy` و `/healthz` رزرو هستند.

پورت‌های عمومی بیشتر: هر پورت را هم در `ports:` کامپوز و هم در `OMID_PUBLIC_PORTS` (با کاما) بیاورید؛
`PORT` همیشه اضافه می‌شود. برای اینباند مستقیم (بدون Nginx) پورت آن را در `ports:` منتشر کنید.

## متغیرهای محیطی مهم

| متغیر | کاربرد | پیش‌فرض |
| --- | --- | --- |
| `PORT` | پورت اصلی عمومی که Nginx روی آن گوش می‌دهد | `2053` |
| `OMID_PUBLIC_PORTS` | پورت‌های HTTP اضافی Nginx (با کاما؛ نام قدیمی: `OMID_RAILWAY_PORTS`) | همان `PORT` |
| `OMID_ROUTES` | مسیرهای دلخواه اینباندها: `مسیر=پورت` با کاما | — |
| `XUI_PUBLIC_URL` | نشانی پایه صریح برای لینک‌های ساب، مثل `http://1.2.3.4:2053` یا `https://panel.example.com` | — |
| `XUI_SUB_PUBLIC_HTTPS` | `true` یعنی TLS بیرونی است و لینک‌ها `https://<subDomain>` (بدون پورت) ساخته شوند | در Docker `true` |
| `XUI_ENABLE_FAIL2BAN` | اعمال محدودیت IP با Fail2ban (نیاز به `NET_ADMIN`) | `true` |
| `XUI_DB_TYPE` / `XUI_DB_DSN` | انتخاب PostgreSQL به‌جای SQLite | `sqlite` |

## ۳) به‌روزرسانی از upstream سنایی

- اگر مخزن را روی GitHub نگه دارید، ورک‌فلوی `Sync Sanaei upstream and redeploy` هر ۶ ساعت
  `MHSanaei/3x-ui` را می‌گیرد، overlay را اعمال و کامپایل را بررسی می‌کند.
- محلی: یک clone تازه از upstream بگیرید و سپس:

```bash
python3 .omid/scripts/sync_upstream.py --upstream /path/to/3x-ui --repo /path/to/this-repo
```

  (نیاز به `git`؛ اسکریپت overlay را روی upstream اعمال و درخت را همگام می‌کند.)
  یا فقط اعمال overlay روی یک clone تازه:

```bash
python3 .omid/scripts/apply_omid_overlay.py .omid /path/to/3x-ui
```

- تغییرات اختصاصی را فقط داخل `.omid/` بنویسید: پچ‌های Go در `.omid/scripts/apply_omid_overlay.py`،
  کانفیگ‌های Nginx/Supervisor در `.omid/runtime/`، فایل‌های اجرای ویندوز در `.omid/windows/`،
  تست‌ها در `.omid/overlays/tests/` و مستندات در `.omid/docs/`. هر فایل دیگری با سینک بعدی بازنویسی می‌شود.
