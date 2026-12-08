# Startup Café Egypt

منصة ويب بروح الكافيه تربط الستارت أبس والمواهب والمستثمرين في مصر، مدعومة بنموذج Neural Network للتوافق الذكي وتحليل الصور، ومتوافقة مع رؤية مصر 2030.

## تقسيمة الفولدرات (Repository Structure)

تم تقسيم المشروع إلى 5 مجلدات رئيسية حسب تراكات الفريق لتجنب تعارض الملفات (Merge Conflicts) أثناء العمل المتوازي:

| المجلد | المسؤول | المحتوى |
| :--- | :--- | :--- |
| `01-design-uiux/` | تراك 1 (UI/UX & Branding) | أكواد الألوان والخطوط، الكروكي (Wireframes)، وملفات اللوجو والباريستا SVG |
| `02-frontend-web/` | تراك 2 (Frontend JS / React) | تطبيق Next.js التفاعلي، الصفحات، المكونات، وإدارة حالة المستخدم |
| `03-backend-database/` | تراك 3 (Backend & Database) | جداول PostgreSQL / Supabase، مسارات الـ APIs، وملف خطة الـ Security |
| `04-ai-neural-network/` | تراك 4 (AI & Neural Network) | نموذج الـ Neural Network (مشروع المادة)، معالجة الصور والتاجات، ومساعد الباريستا |
| `05-product-business-data/` | تراك 5 (Product & Business) | القوائم الثابتة (`constants.json`)، بيانات المستثمرين، المحتوى التجريبي، وملفات البيزنس |
| `docs/` | الفريق بالكامل | خطة التنفيذ التفاعلية (5 أسابيع) والوثائق المعمارية |

---

## طريقة رفع المشروع على GitHub في 4 خطوات

1. افتح [github.com/new](https://github.com/new) وأنشئ مستودعاً جديداً باسم `startup-cafe-egypt` (اتركه فارغاً بدون إضافة README).
2. انسخ رابط المستودع (مثلاً `https://github.com/USERNAME/startup-cafe-egypt.git`).
3. افتح الـ Terminal داخل هذا المجلد ونفذ الأوامر التالية:

```bash
git init
git add .
git commit -m "chore: initial modular project structure for all 5 tracks"
git branch -M main
git remote add origin https://github.com/USERNAME/startup-cafe-egypt.git
git push -u origin main
```

4. شارك رابط المستودع مع باقي أعضاء التيم ليعمل كل تراك داخل الفولدر المخصص له.
