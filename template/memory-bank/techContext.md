# Технологический контекст

> **Что это.** Технические решения и инфраструктура проекта, организованные **по доменам**. Подробности отдельных компонентов — в `docs/component-map.md`. Паттерны — в `system-patterns/_index.md`. Decision-logs по конкретным задачам — в `archive/archive-NNNN-*.md` и `reflection/reflection-NNNN-*.md`.
>
> **Принципы.**
> - **Доменная структура.** Один раздел на каждую техническую плоскость (Frontend stack, Backend, State management, Realtime, Infrastructure, AI, …). НЕ хронология.
> - **Без декораций.** Никаких `(Апрель 2026)` / `(сессия #NNNN)` в заголовках.
> - **Узкие decision-logs сюда НЕ идут.** Конкретные баги/итерации/одноразовые решения живут в `archive/` + `reflection/`. Сюда — только то, что описывает _текущее устойчивое состояние_ или общий паттерн.
> - **Не дублировать `system-patterns/`.** Когда паттерн извлечён в отдельный файл — он там источник истины; в `techContext.md` достаточно одной строки с указателем «см. `system-patterns/<file>.md`».
> - **Обновляется только при значимых изменениях.** См. `/reflect` шаг 4 (significance gate): новая зависимость / major-bump, новый архитектурный паттерн (state/realtime/RLS/edge/cron), новая инфра-единица (bucket/edge function/cron/env var/таблица-домен), смена deploy.
>
> Заполни вручную или запусти `/mb-bootstrap`. Удали TODO по мере заполнения.

---

## 1. Frontend stack

### Базовый
<!-- TODO: framework и версия, build tool, CSS-подход, router, state-management. -->

### Редакторы и текст
<!-- TODO: если есть rich-text — какой стек, расширения, lazy loading. -->

### Медиа и файлы
<!-- TODO: какие библиотеки для image/video/audio/PDF, WASM-зависимости, lazy. -->

### UI-утилиты
<!-- TODO: иконки, графики, dnd, popover, modal, drag/zoom. -->

### Тесты и dev-инфра
<!-- TODO: testing framework, CI, dev commands. -->

---

## 2. Backend stack

### Проект
<!-- TODO: какой backend, project ref/ID если есть, лимиты, кто хостит. -->

### API / Edge Functions / RPC
<!-- TODO: список функций с одной строкой назначения. Деплой-команды. -->

### Storage
<!-- TODO: какие buckets и для чего. -->

### Миграции
<!-- TODO: где живут, какой формат, как применяются (через CI / вручную через UI / через CLI), есть ли preflight-чеклист. -->

### RLS / authz паттерны
<!-- TODO: общие правила (smoke-INSERT перед UI, SECURITY DEFINER RPC для hot-path с JOIN, etc.). -->

---

## 3. State management

### Контексты
<!-- TODO: что в Context, чем отличается от store. -->

### Stores
<!-- TODO: какие stores, что в них, как обновляются. -->

### React Query / TanStack Query / SWR (если применимо)
<!-- TODO: query-key conventions, optimistic UI правила, invalidation паттерны. -->

---

## 4. Realtime / sync (если есть)

<!-- TODO: какой стек, что подписывается, паттерны переподписки на bfcache/visibility, антипаттерны. -->

---

## 5. Auth / Permissions

<!-- TODO: модель ролей, RPC для проверки прав, frontend hooks, deny-only vs allow-only паттерны. -->

---

## 6. AI infrastructure (если есть)

### Edge Functions / API
<!-- TODO: какие модели, какие операции. -->

### Usage logging и rate limiting
<!-- TODO: где логируется, как лимитируются юзеры. -->

---

## 7. <Доменный стек>

<!-- TODO: если есть конкретный стек под крупный домен (rich-text editor, mudboard canvas, image pipeline, etc.) — отдельный раздел. -->

---

## 8. Mobile-specific patterns (если применимо)

<!-- TODO: breakpoint инвариант, touch-жесты, visual viewport, safe-area. -->

---

## 9. Деплой и хостинг

<!-- TODO: где живёт фронтенд, где бэкенд, домен, env vars, DNS. -->

---

## 10. Performance principles

<!-- TODO: общие правила (measure-first, render-проблемы, bundle splitting). -->

---

## Куда смотреть дальше

| Вопрос | Файл |
|---|---|
| Где живёт компонент X? | `docs/component-map.md` |
| Как устроен крупный компонент Y? | `docs/architecture-{Y}.md` |
| Какой архитектурный паттерн применить? | `system-patterns/_index.md` → нужный файл |
| Уроки из прошлых рефлексий? | `reflection/lessons-registry.md` |
| Продуктовые сценарии? | `productContext.md` |
| Обзор проекта? | `projectbrief.md` |
