# لابراتوار محلی

## پیش‌نیاز
Docker Engine و Docker Compose v2 (دستور `docker compose`) نصب و اجرا باشد. این محیط آموزشی است و فقط برای دسترسی از همین دستگاه با `localhost` در نظر گرفته شده؛ پورت‌ها را روی اینترنت/شبکهٔ عمومی منتشر نکن.

## اجرا
از ریشهٔ Vault: `cd LAB` سپس:

```sh
docker compose up -d
docker compose ps
```

نشانی‌ها: DVWA: http://localhost:8081 ، Juice Shop: http://localhost:3000 ، WebGoat: http://localhost:8082

## لاگ‌ها و خاموش‌کردن

```sh
docker compose logs -f
docker compose logs -f dvwa
docker compose down
```

محتوای آزمایشگاهی را از دادهٔ واقعی جدا نگه دار. در صورت انتشار ناخواستهٔ پورت، سرویس را متوقف و دسترسی شبکه را محدود کن.
