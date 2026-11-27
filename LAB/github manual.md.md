.
### مرحله ۲: ارسال به گیت‌هاب (با Git)

برای اینکه فایل‌هایت رو روی گیت‌هاب داشته باشی، دو تا کار باید بکنی:  
۱. **در گیت‌هاب:** یه ریپازیتوری جدید (New Repository) بساز. اسمش رو بذار `offensive-vault`. **مهم:** تیک `Add a README file` رو نزن (چون فایل‌ها رو از لوکال می‌فرستیم). بعد از ساختن، آدرسی که بهت میده (شبیه `https://github.com/username/offensive-vault.git`) رو کپی کن.

۲. **در VS Code:** توی ترمینال PowerShell (همون‌جایی که هستی) این دستورات رو بزن:

**۱. برگرد به پوشه اصلی (نه پوشه Vault):**

powershell

cd D:\02_Library\My_lectures\offensive-vault

_(دقت کن که توی این مسیر باشی، نه توی `Deepseek_Vault`)_

**۲. تبدیل این پوشه به یک مخزن گیت (فقط بار اول):**

powershell

git init

**۳. اضافه کردن همه فایل‌ها به گیت:**

powershell

git add .

**۴. ثبت تغییرات (کامیت اول):**

powershell

git commit -m "Initial commit: Offensive Vault created"

**۵. تعیین نام و ایمیل (اگر اولین باره):**

powershell

git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"

_(جای Your Name و ایمیل رو با اطلاعات خودت عوض کن)_

**۶. وصل کردن به گیت‌هاب (به جای آدرس زیر، آدرس ریپازیتوری خودت رو بذار):**

powershell

git remote add origin https://github.com/username/offensive-vault.git

_(دقت کن که این همون آدرسی باشه که توی گیت‌هاب ساختی، نه که دقیقاً همون `username` رو بزنی!)_

**۷. آپلود به گیت‌هاب:**

powershell

git branch -M main
git push -u origin main

_(اگه ازت پسورد یا توکن خواست، باید توکن گیت‌هابت رو وارد کنی. اگه با پسورد معمولی ارور داد، باید از Personal Access Token استفاده کنی که توی تنظیمات گیت‌هاب میشه ساخت)._

---

### مرحله ۳: چک نهایی

حالا برو توی سایت گیت‌هاب، صفحه ریپازیتوری `offensive-vault` رو رفرش کن. باید پوشه `Deepseek_Vault` رو با تمام فایل‌های Obsidian توش ببینی!

اینطوری از هر دستگاهی می‌تونی `git clone` بزنی و Vaultت رو داشته باشی.

اگه توی هر کدوم از این مراحل، ارور خاصی گرفتی، ارور رو برام بفرست تا با هم حلش کنیم! 🚀




### مرحله به مرحله: آپلود به گیت‌هاب با VS Code

من فرض می‌کنم شما توی VS Code مسیر `D:\02_Library\My_lectures\offensive-vault` رو باز کردی.

**۱. باز کردن پنل سورس کنترل:**  
توی VS Code، از نوار سمت چپ، روی آیکون **Source Control** (شبیه سه دایره که به هم وصل شدن) کلیک کن. (یا کلید `Ctrl+Shift+G`).

**۲. مقداردهی اولیه (Initialize Repository):**  
اگر تازه کاره، یه دکمه آبی می‌بینی به اسم **Initialize Repository**. روش کلیک کن.  
_نکته:_ این کار یه پوشه مخفی `.git` می‌سازه. از این به بعد VS Code همه تغییرات رو ردیابی می‌کنه.

**۳. ساخت فایل `.gitignore` (خیلی مهم!):**  
قبل از آپلود، باید به گیت بگی چه چیزهایی رو نادیده بگیره (مثل فایل‌های موقت Obsidian). توی روت پوشه `offensive-vault` (همون‌جایی که `Deepseek_Vault` توشه) یه فایل به اسم `.gitignore` بساز و اینا رو توش بنویس:

text

# Obsidian
.obsidian/workspace.json
.obsidian/workspace-mobile.json
.obsidian/cache
.trash/
# System
.DS_Store
Thumbs.db

**۴. استیج کردن (Stage) و کامیت:**  
توی پنل Source Control، یه لیست از فایل‌ها می‌بینی. روی علامت `+` (Stage All Changes) کنار کلمه Changes کلیک کن.  
بالای پنل یه کادر متن هست، توش بنویس: `Initial commit` و بعد دکمه **Commit** (یا تیک) رو بزن.

**۵. وصل کردن به گیت‌هاب:**  
حالا از منوی بالا **Terminal > New Terminal** رو باز کن و اینا رو بزن:

powershell

git branch -M main
git remote add origin https://github.com/USERNAME/REPO_NAME.git
git push -u origin main

_(آدرس `https://github.com/USERNAME/REPO_NAME.git` رو از صفحه ریپازیتوری گیت‌هابت که ساختی کپی کن)_

**۶. ورود به گیت‌هاب:**  
موقع `push`، ازت یوزرنیم و پسورد می‌خواد. **مهم:** گیت‌هاب پسورد معمولی رو قبول نمی‌کنه. باید از **Personal Access Token (PAT)** استفاده کنی.

- برو به گیت‌هاب > Settings > Developer settings > Personal access tokens > Tokens (classic) > Generate new token.
    
- بهش دسترسی `repo` بده. توکن رو کپی کن و به جای پسورد بزن.
    

---

### مزیت این روش چیه؟

بعد از این، هر وقت توی VS Code یه فایل رو تغییر بدی، توی پنل Source Control یه علامت `M` (Modified) کنارش ظاهر میشه. کافیه `Commit` بزنی و بعد از بالای پنل (سه نقطه) گزینه **Push** رو بزنی تا همه چیز بره روی گیت‌هاب. اینطوری برای آپدیت‌های روزانه فقط ۲ کلیک لازمه.

اگر توی هر کدوم از این مراحل ارور گرفتی بفرست تا حل کنیم. 🚀




### **Quick setup** — if you’ve done this kind of thing before

**or**

- HTTPS
    
- SSH
    

Get started by [creating a new file](https://github.com/artechnism/offensive-vault/new/main) or [uploading an existing file](https://github.com/artechnism/offensive-vault/upload). We recommend every repository include a [README](https://github.com/artechnism/offensive-vault/new/main?readme=1), [LICENSE](https://github.com/artechnism/offensive-vault/new/main?filename=LICENSE.md), and [.gitignore](https://github.com/artechnism/offensive-vault/new/main?filename=.gitignore).

### …or create a new repository on the command line

```
echo "# offensive-vault" >> README.md
git init
git add README.md
git commit -m "first commit"
git branch -M main
git remote add origin https://github.com/artechnism/offensive-vault.git
git push -u origin main
```

### …or push an existing repository from the command line

```
git remote add origin https://github.com/artechnism/offensive-vault.git
git branch -M main
git push -u origin main
```