# linkshagouf
1. اعمل مشروع مجاني على supabase.com، وشغّل `setup.sql` في SQL Editor.
2. Authentication > Providers: فعّل Google (بيحتاج Client ID و Secret من Google Cloud Console، والصفحة هناك بتعطيك رابط الـ callback).
3. حط رابط المشروع والمفتاح العام (anon / publishable) في `config.js`. لا تحط المفتاح السري أبداً.
4. ارفع كل الملفات على GitHub، وبعدين Settings > Pages > Deploy from branch.
5. حط رابط الموقع في Supabase: Authentication > URL Configuration (Site URL و Redirect URLs).
6. لتصير سنا أدمن: بعد ما تسجل دخول، انسخ الـ UID تبعها من Authentication > Users وشغّل:
   `insert into admins values('UID');`
7. لتغيير مواعيد التصويت: عدّل جدول `settings`.
