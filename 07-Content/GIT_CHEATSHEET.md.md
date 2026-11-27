
# 🚀 راهنمای کامل راه‌اندازی پروژه پایتون + گیت + گیت‌هاب

## فاز ۱: آماده‌سازی پروژه در VS Code

### ۱. ساختار استاندارد پروژه

text

my-project/
├── .venv/                  ← محیط مجازی (آپلود نمی‌شه)
├── .vscode/
│   └── settings.json       ← تنظیمات VS Code (آپلود می‌شه)
├── package_name/           ← کدهای اصلی (پکیج پایتون)
│   ├── __init__.py
│   ├── config.py
│   ├── models.py
│   └── runner.py
├── bin/                    ← فایل‌های باینری (مثل exe)
├── .env                    ← اطلاعات حساس (آپلود نمی‌شه)
├── .env.example            ← نمونه تنظیمات (آپلود می‌شه)
├── .gitignore              ← لیست فایل‌های نادیده‌گرفته‌شده
├── main.py                 ← نقطه ورود برنامه
├── requirements.txt        ← وابستگی‌ها
└── README.md               ← مستندات پروژه

### ۲. ساخت محیط مجازی و نصب وابستگی‌ها

powershell

python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt

### ۳. ساخت فایل `.gitignore`

> ⚠️ **مهم‌ترین فایل!** همیشه در **ریشه پروژه** باشه، نه داخل پکیج.

gitignore

.venv/
.env
__pycache__/
*.pyc
bin/nuclei.exe
bin/nuclei-templates/

### ۴. ساخت `.env.example` (الگو)

> این فایل آپلود می‌شه تا بقیه بدونن چه متغیرهایی لازمه.

env

# NUCLEI_PATH=C:\Tools\nuclei\nuclei.exe
# NUCLEI_TEMPLATES=C:\Tools\nuclei-templates

---

## فاز ۲: راه‌اندازی گیت و اولین کامیت

### ۵. ساخت ریپازیتوری محلی

powershell

git init

> این دستور پوشه مخفی `.git` رو می‌سازه. **فقط یک بار در ریشه پروژه** اجرا می‌شه.

### ۶. اضافه کردن فایل‌ها به Staging

powershell

git add .

### ۷. چک نهایی قبل از کامیت (مرحله حیاتی!)

powershell

git ls-files

> **قانون طلایی:** توی این لیست نباید `.env`، `.venv/`، `__pycache__/`، یا فایل‌های باینری سنگین باشه. اگه دیده شد، یعنی `.gitignore` کار نمی‌کنه → برگرد به مرحله ۳.

### ۸. کامیت اولیه

powershell

git commit -m "Initial commit: project setup"

### ۹. تغییر نام برنچ به main (استاندارد جدید گیت‌هاب)

powershell

git branch -M main

---

## فاز ۳: اتصال به گیت‌هاب و پوش

### ۱۰. ساخت ریپو در گیت‌هاب

وارد سایت `github.com` شو → **New Repository** → اسم بده 
→ **دیگه تیک** `Add README`، `.gitignore` و `License` رو **نزن** (تا از تداخل جلوگیری بشه) → **Create**.

### ۱۱. اتصال ریموت

powershell

git remote add origin https://github.com/USERNAME/REPO-NAME.git

> اگه قبلاً ست کردی و می‌خوای عوضش کنی:
> 
> powershell
> 
> git remote set-url origin https://github.com/USERNAME/REPO-NAME.git

### ۱۲. پوش به گیت‌هاب

powershell

git push -u origin main

> **اگه خطای `rejected ... fetch first` گرفتی** (چون گیت‌هاب کامیت اولیه مثل README ساخته):
> 
> powershell
> 
> git pull origin main --allow-unrelated-histories
> git push -u origin main
> 
> یا اگه مطمئنی چیزی روی ریموت مهم نیست:
> 
> powershell
> 
> git push -u origin main --force

---

## فاز ۴: دستورات پرکاربرد گیت برای روزهای بعد

### چک وضعیت (همیشه اول این رو بزن)

powershell

git status

### اضافه کردن تغییرات و کامیت

powershell

git add .
git commit -m "توضیح تغییرات"
git push

### شاخه‌بندی برای توسعه (Feature Branch)

powershell

git checkout -b feature/new-feature   # ساخت و رفتن به شاخه جدید
# ... کد زدن ...
git add .
git commit -m "Add new feature"
git push -u origin feature/new-feature
# بعد از Merge در گیت‌هاب:
git checkout main
git pull

### دیدن تاریخچه

powershell

git log --oneline --graph

### پاک کردن فایل حساسی که اشتباهی کامیت شد

powershell

# حذف از کامیت‌های آینده (فایل روی دیسک می‌مونه)
git rm --cached .env
git rm --cached -r bin/nuclei-templates/
# بعد اضافه کردن به .gitignore و کامیت مجدد
git commit -m "Remove sensitive files from tracking"

### برگرداندن یک تغییر کامیت‌نشده

powershell

git restore filename.py         # برگرداندن یک فایل
git restore .                   # برگرداندن همه فایل‌ها

---

## 📌 چک‌لیست طلایی (قبل از هر پوش)

|✅|مورد|
|---|---|
|☐|`.gitignore` در **ریشه** پروژه هست|
|☐|`.env` توی `.gitignore` هست|
|☐|`.venv/` توی `.gitignore` هست|
|☐|`__pycache__/` توی `.gitignore` هست|
|☐|فایل‌های باینری سنگین توی `.gitignore` هستن|
|☐|`git ls-files` هیچ فایل حساسی رو نشون نمی‌ده|
|☐|`git status` فقط فایل‌های مورد انتظار رو نشون می‌ده|
|☐|`README.md` و `.env.example` توی پروژه هستن|

---

## 🔑 قوانین طلایی

1. ه**`git init` فقط یک بار** و فقط در **ریشه پروژه** زده می‌شه.
    
2. **هرگز `git add .` رو کورکورانه نزن** — همیشه اول `git status` یا `git ls-files` رو چک کن.
    
3. ه**`.gitignore` باید همیشه در ریشه باشه**، نه داخل پوشه‌های زیرمجموعه.
    
4. ه**`.env` هرگز نباید پوش بشه.** اگه یه بار پوش شد، حتی با پاک کردنش از کامیت بعدی، توی تاریخچه گیت می‌مونه (باید با `git filter-repo` پاک بشه — پیچیده‌ست، پس از اول درست انجام بده).
    
5. **قبل از هر پوش، `git status` بزن** تا مطمئن شی همه‌چیز درسته.
    
6. **بعد از اضافه کردن `.gitignore` جدید**، از `git rm --cached <file>` برای فایل‌هایی که قبلاً توی tracking بودن استفاده کن.


