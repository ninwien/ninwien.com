# HANDOVER — ninwien.com

Всё, что нужно другому агенту (или человеку), чтобы продолжить работу над сайтом.

_Обновлено: 2026-12-02_

---

## 1. Что это

Личный сайт-визитка **Nadya / ninwien** (Vienna · lifestyle · art · food).
Сейчас это одна страница-коллаж: шапка + сетка из 36 фотографий, каждая ведёт на
оригинальный пост в Instagram.

- **Прод:** https://www.ninwien.com
- **Apex:** https://ninwien.com → 308 redirect на `www`
- **Технический алиас Vercel:** https://ninwiencom.vercel.app
- **Стек:** статический HTML/CSS, без сборки, без JS, без фреймворка.
- **Хостинг:** Vercel (Hobby), проект `ninwien.com` в scope `ninwien`.
- **Домен/DNS:** Cloudflare (zone `ninwien.com`).
- **Git:** https://github.com/ninwien/ninwien.com (public, ветка `main`).

---

## 2. Аккаунты и доступы

| Сервис | Аккаунт / идентификатор | Примечание |
|---|---|---|
| GitHub | **ninwien** | репозиторий публичный, push по HTTPS |
| Vercel | **ninwien** (Hobby), scope-id `support-18572535` | вход только через GitHub |
| Cloudflare | zone `ninwien.com`, zone-id `2e4498a2b591dff64ee8127f1f928597` | DNS + почтовые записи Purelymail |
| Instagram | **@ninwien** | источник фото и ссылок |

Пароли/токены в репозиторий не кладём. Доступ — через живые сессии в Chrome.
`gh` CLI на машине залогинен под `ninwien` (scopes: `gist`, `read:org`, `repo`, `workflow`).
Vercel CLI не установлен; при необходимости `npx vercel login` → GitHub.

---

## 3. Локальная копия

```text
/Volumes/T7 Shield/Projects/ninwien.com
├── index.html      # вся страница (разметка + CSS внутри)
├── photos/         # 36 jpg, 900×1200, всего ~9.3 MB
├── posts.json      # соответствие фото → ссылка на пост + alt-текст
├── vercel.json     # { "cleanUrls": true }
└── HANDOVER.md
```

Открыть локально: `open index.html` (или `python3 -m http.server`).

---

## 4. Деплой

Vercel подключён к GitHub-репозиторию: **любой push в `main` = production-деплой.**

```bash
cd "/Volumes/T7 Shield/Projects/ninwien.com"
git add -A
git commit -m "Update collage"
git push origin main
```

Проверка:

```bash
curl -s -o /dev/null -w "%{http_code}\n" https://www.ninwien.com/
curl -s https://www.ninwien.com/ | grep -c 'class="tile"'   # должно быть 36
```

Vercel dashboard: https://vercel.com/ninwien/ninwien.com
(Deployments, Domains, Settings → Git).

---

## 5. Домен и DNS (важно)

В Vercel добавлены оба имени, оба в статусе **Valid Configuration / Production**:

- `ninwien.com`
- `www.ninwien.com`

В Cloudflare (DNS → Records) стоят две записи, **обязательно Proxy = DNS only**
(оранжевая тучка выключена, иначе Vercel не выпустит сертификат):

| Type | Name | Target | Proxy |
|---|---|---|---|
| CNAME | `@` (ninwien.com) | `fe90d24622517552.vercel-dns-017.com` | DNS only |
| CNAME | `www` | `fe90d24622517552.vercel-dns-017.com` | DNS only |

Apex настроен в Vercel как redirect → `www` (308).

**Не трогать** почтовые записи Purelymail: MX `mailserver.purelymail.com`,
SPF/DKIM/DMARC (CNAME `autoconfig`, `_dmarc`, `purelymail1..3._domainkey`),
SRV `_autodiscover._tcp`, две TXT (SPF + ownership proof).

Если target в Vercel изменится — обновить оба CNAME в Cloudflare и нажать
«Refresh» у доменов в Vercel.

---

## 6. Контент и фото

- Профиль: https://www.instagram.com/ninwien/ — **36 постов** на момент сборки.
- Фото лежат **локально** в `photos/01.jpg … 36.jpg`, не горячие ссылки на CDN
  Instagram (их подписанные URL истекают).
- `posts.json` хранит для каждого файла: `file`, `post` (ссылка на пост), `alt`.
- Порядок файлов = порядок постов в профиле на момент сбора.

### Как обновить коллаж

1. Открыть `https://www.instagram.com/ninwien/` в Chrome (залогиненным).
2. Прокрутить профиль до конца и собрать ссылки `a[href*="/p/"] img` / `/reel/`.
   (Так делалось в первый раз; можно повторить любым браузерным агентом.)
3. Скачать изображения с `User-Agent: Mozilla/5.0` и `Referer: https://www.instagram.com/`.
4. Ужать: `sips -Z 1200 -s formatOptions 78 photos/*.jpg` (скрипт: `scripts/optimize_photos.sh`).
5. Обновить `posts.json` и блок `<main>` в `index.html` (плитки `<a class="tile">`).
6. Push в `main`.

> Автосинка из Instagram нет. Новые посты сами не появятся — нужен ручной прогон.

---

## 7. Устройство страницы

Один файл `index.html`:

- Шрифты: Google Fonts — `Cormorant Garamond` (заголовки) + `Inter` (текст).
- Палитра: фон `#f6f4ee`, текст `#2c3531`, вторичный `#7a746b`, акцент `#b86a4b`.
- Шапка: `h1 ninwien`, подзаголовок «cookies, matcha & art», мета «Nadya · lifestyle · Vienna»,
  кнопка «Follow on Instagram».
- Коллаж: CSS multi-column `columns: 4 260px` + `break-inside: avoid` (masonry без JS).
- Плитка: `<a class="tile" href="<post>" target="_blank">` с `<img loading="lazy">`,
  hover — лёгкий zoom + saturate.
- Адаптив: колонки схлопываются сами (260px min), отдельных media-query нет.

Типовые правки:

- **Текст шапки** — блок `<header>`.
- **Добавить фото** — положить файл в `photos/`, добавить плитку в `<main>`.
- **Поменять акцентный цвет** — CSS-переменная `--accent` в `:root`.
- **Убрать ссылку на пост** — заменить `<a class="tile" href=...>` на `<div class="tile">`.

---

## 8. Известные особенности / ограничения

- Apex `ninwien.com` на некоторых резолверах может отвечать не сразу после смены DNS;
  это кэш, проходит само. Серверная логика редиректа уже верная (308 → www).
- SSL для `www` выпускается Vercel автоматически; если «Invalid Configuration» —
  проверить, что CNAME в Cloudflare в режиме **DNS only**, затем Refresh в Vercel.
- Сайт статический: формы, аналитики, CMS нет.
- Vercel просит включить 2FA на аккаунте — стоит включить.
- Фото — личный контент @ninwien; права на изображения у автора.

---

## 9. Быстрые ссылки

- Прод: https://www.ninwien.com
- Репозиторий: https://github.com/ninwien/ninwien.com
- Vercel project: https://vercel.com/ninwien/ninwien.com
- Vercel domains: https://vercel.com/ninwien/ninwien.com/settings/domains
- Cloudflare DNS: https://dash.cloudflare.com/2e4498a2b591dff64ee8127f1f928597/ninwien.com/dns/records
- Instagram: https://www.instagram.com/ninwien/

---

## 10. Соседний проект (не путать)

iOS-приложение **Rituals** живёт отдельно:
`/Volumes/T7 Shield/Projects/Rituals` → https://github.com/ninwien/Rituals
(SwiftUI + Supabase). К этому сайту отношения не имеет.
