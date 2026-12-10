# Contrato da API: Módulo Estudos

Tudo sob `/api/v1/study`, com login (cookie de sessão). Escritas em JSON. Erros de validação: `422` com
`{ errors: [...], fields: {...} }`; registro inexistente: `404` com `{ error }`.

## Objetos

```jsonc
// Topic
{ "id": 1, "name": "Escrita técnica", "focus": "Design docs, RFCs e ADRs", "weekdays": [2], "position": 2,
  "pending_items": 3, "last_studied_on": "2026-12-08", "created_at": "…", "updated_at": "…" }

// Item
{ "id": 1, "topic_id": 1, "kind": "book", "title": "The Staff Engineer's Path, cap. 1", "url": "https://…",
  "exercise": "…", "closing_question": "…", "position": 1, "done_at": null, "created_at": "…", "updated_at": "…" }

// Session
{ "id": 1, "study_date": "2026-12-10", "status": "in_progress", "topic_id": 1, "topic_name": "Escrita técnica",
  "item_id": 1, "item_title": "…", "item": Item | null, "elapsed_seconds": 600, "running_since": "…" | null,
  "finished_at": null, "learning": null, "rating": null, "free_day": false, "counts": false,
  "created_at": "…", "updated_at": "…" }

// Progress
{ "streak": 4, "week_done": 3, "week_goal": 5, "free_days_left": 1, "min_minutes": 20 }

// Settings
{ "daily_minutes": 30, "weekly_goal": 5, "count_weekends": false, "free_days_per_month": 2 }
```

`item` na sessão traz o material completo (exercício, pergunta, link) quando ele ainda existe. `counts` diz se a
sessão conta para a sequência.

## Hoje

| Método e rota | Corpo | Resposta |
| --- | --- | --- |
| `GET /today` | | `{ study_date, session: Session \| null, suggestion: { topic: Topic, item: Item \| null } \| null, upcoming: Item[], topics_count, progress: Progress, settings: Settings }`. `upcoming`: até 3 próximos materiais pendentes do tema do dia (o da sessão em andamento ou o da sugestão), sem o material atual |
| `POST /today/skip` | `{ free_day: true \| false }` | `201` Today (mesmo formato do `GET`); `422` se já houver sessão em andamento ou concluída hoje, ou sem folgas no mês |

## Sessões

| Método e rota | Corpo | Resposta |
| --- | --- | --- |
| `GET /sessions` | `?q=&page=&per_page=` | `{ data: Session[], meta }`, mais recente primeiro |
| `POST /sessions` | `{ session: { topic_id, item_id? } }` | `201` Session; cria a sessão de hoje em andamento. Sem `item_id`, usa o primeiro pendente do tema. `422` se hoje já tiver sessão em andamento ou concluída (pulada é substituída) ou se o material não for pendente do tema |
| `GET /sessions/:id` | | Session |
| `POST /sessions/:id/pause` | | Session (só `in_progress`; pausar de novo não muda nada) |
| `POST /sessions/:id/resume` | | Session |
| `POST /sessions/:id/change_item` | `{ item_id }` | Session; troca o material da sessão em andamento por outro pendente do mesmo tema (também quando o material dela foi apagado). `422` se não estiver em andamento ou se o material não for pendente do tema |
| `POST /sessions/:id/finish` | `{ session: { learning, rating?, item_done? } }` | `{ session: Session, progress: Progress }`; `422` sem aprendizado ou se não estiver em andamento |
| `PATCH /sessions/:id` | `{ session: { learning?, rating? } }` | Session; só sessões concluídas |
| `DELETE /sessions/:id` | | `204` |

## Trilha

| Método e rota | Corpo | Resposta |
| --- | --- | --- |
| `GET /topics` | | `{ data: Topic[] }` por `position` |
| `POST /topics` | `{ topic: { name, focus?, weekdays? } }` | `201` Topic |
| `PATCH /topics/:id` | `{ topic: { name?, focus?, weekdays? } }` | Topic |
| `DELETE /topics/:id` | | `204` |
| `POST /topics/:id/move` | `{ direction: "up" \| "down" }` | `{ data: Topic[] }` |
| `POST /topics/defaults` | | `201` `{ data: Topic[] }`; `422` se já houver temas |
| `GET /topics/:topic_id/items` | | `{ data: Item[] }`: pendentes por `position`, depois concluídos (mais recente primeiro) |
| `POST /topics/:topic_id/items` | `{ item: { kind, title, url?, exercise?, closing_question? } }` | `201` Item |
| `PATCH /items/:id` | `{ item: { …, done?: boolean } }` | Item |
| `DELETE /items/:id` | | `204` |
| `POST /items/:id/move` | `{ direction }` | `{ data: Item[] }` do tema |

## Configurações

| Método e rota | Corpo | Resposta |
| --- | --- | --- |
| `GET /settings` | | Settings |
| `PATCH /settings` | `{ settings: { … } }` | Settings |
