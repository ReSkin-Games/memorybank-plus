## 📚 Дисциплина чтения memory-bank (экономия токенов)

**Component Map (`memory-bank/docs/component-map.md`).**
- Перед любым `Glob`/`Grep`/`Read` по `src/` — СНАЧАЛА прочитай карту. Маршрутизатор «файл → назначение». Часто нужный файл находится сразу.
- НЕ читай карту, если задача не связана с кодом (только правки в `memory-bank/`).

**System Patterns (`memory-bank/system-patterns/`).**
- ВСЕГДА начинай с `_index.md` — таблица «паттерн → файл». Потом точечно нужный файл.
- НЕ читай папку подряд.

**Style Guide (`memory-bank/style-guide/`).**
- Аналогично: `_index.md` сначала, потом точечно.

**Plans / Archive / Reflection / Creative.**
- НЕ читай пачкой. Только конкретный файл по ссылке из активной задачи или по запросу пользователя.
- Исключения: `/van` и `/reflect` читают единый `memory-bank/reflection/lessons-registry.md` (один файл-указатель, не пачка рефлексий); `/van` шаг 1a сканирует последние ARCHIVED-маркеры в `tasks.md` (только маркеры, не сами архивы).

**codegraph (граф кода, если установлен).**
- Структурные вопросы «где определён символ / кто его вызывает / сигнатура» — спрашивай codegraph (MCP-tools `codegraph_*` или снимок `memory-bank/codegraph/graph.json`) ДО `grep` по `src/`. Точно, scope-aware.
- НО это **лид, не пруф полноты**: import-транзитив частичный, локальные функции внутри компонентов не индексируются. Refactor-blast-radius проверяй в коде. Границы: `memory-bank/codegraph/README.md`.
