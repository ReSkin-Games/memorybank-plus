# CLAUDE.md — Memory Bank workflow

Этот файл читается автоматически каждой сессией. В нём — базовые правила работы с Memory Bank.

## Memory Bank — твой источник долговременной памяти

В корне проекта есть папка `memory-bank/`. **Перед началом любой задачи** прочитай:

1. `memory-bank/README.md` — устройство системы (один раз за сессию достаточно)
2. `memory-bank/tasks.md` — активные задачи
3. `memory-bank/activeContext.md` — текущий фокус

## Workflow задачи (6 фаз)

```
/van → /plan → /creative → /build → /reflect → /archive
```

- **L1** (быстрый фикс): `/van → /build → /archive`
- **L2** (улучшение): `/van → /plan → /build → /reflect → /archive`
- **L3** (фича): `/van → /plan → /creative → /build → /reflect → /archive`
- **L4** (система): полный цикл + фазная реализация

Уроки извлекаются инкрементально в `/reflect` (шаг 3a) → `reflection/lessons-registry.md`.

## Главные правила

### 1. Дисциплина чтения memory-bank

- **Перед `Glob`/`Grep`/`Read` по `src/`** — сначала `memory-bank/docs/component-map.md`. Часто файл находится сразу.
- **Для `system-patterns/` и `style-guide/`** — ВСЕГДА сначала `_index.md`, потом точечно.
- **Для `plans/`, `archive/`, `reflection/`, `creative/`** — не читай пачкой. Только конкретный файл по ссылке.
- **codegraph (если установлен)** — структурные вопросы «где символ / кто вызывает» спрашивай у графа (`codegraph_*` или `memory-bank/codegraph/graph.json`) до `grep`. Это **лид, не пруф полноты** — blast-radius проверяй в коде. См. `memory-bank/codegraph/README.md`.

### 2. Не перезаписывай shared-файлы целиком

В `tasks.md`, `activeContext.md`, `progress.md` могут быть блоки других задач/агентов. Они защищены HTML-маркерами `<!-- TASK #NNNN BEGIN ... END -->`. **Никогда не трогай чужие блоки.** Пиши только в свой. Если сомневаешься — спроси пользователя.

### 3. Edit, не Write для shared-файлов

В `memory-bank/` shared-файлах (`tasks.md`, `activeContext.md`, `progress.md`, `projectbrief.md`, `productContext.md`, `techContext.md`) — только `Edit`. Не перезаписывай `Write`'ом.

### 4. Дополняй карту компонентов в `/reflect`

Если в задаче появились новые ключевые файлы — точечно дополни `memory-bank/docs/component-map.md`. Не переписывай карту целиком.

### 5. Round/Iteration для повторяющихся багов

Если пользователь репортит **повторение уже фиксенного бага** — это **round N+1 той же задачи**, не новая задача. В BEGIN-блоке инкрементируй `Iteration:` и добавь строку в `Round-history:`.
