# Modelo de dados: Módulo Estudos

Quatro tabelas com prefixo `study_`. Sem `user_id` (uso pessoal, ver CLAUDE.md). "Hoje" é o dia de estudo, que vira às
4h em America/Sao_Paulo (`Study::StudyDay`).

## study_topics

| Coluna | Tipo | Regras |
| --- | --- | --- |
| `name` | string, NOT NULL | até 100; único sem diferenciar maiúsculas (`lower(name)`) |
| `focus` | text | até 2.000 |
| `weekdays` | integer[], NOT NULL, default `{}` | valores de 0 (domingo) a 6 (sábado), sem repetição; `CHECK (weekdays <@ ARRAY[0,1,2,3,4,5,6])` |
| `position` | integer, NOT NULL | > 0; novo tema vai para o fim |
| timestamps | | |

Apagar um tema apaga os materiais (`ON DELETE CASCADE`) e deixa `topic_id` nulo nas sessões (`ON DELETE SET NULL`).

## study_items

| Coluna | Tipo | Regras |
| --- | --- | --- |
| `topic_id` | bigint, NOT NULL, FK `study_topics` | cascade |
| `kind` | string, NOT NULL, default `article` | `book`, `article`, `video`, `course`, `exercise`, `real_case`, `other` |
| `title` | string, NOT NULL | até 200 |
| `url` | string | http(s), até 2.000 |
| `exercise` | text | até 5.000 |
| `closing_question` | text | até 1.000 |
| `position` | integer, NOT NULL | > 0; ordem da fila dentro do tema |
| `done_at` | datetime | vazio = pendente |
| `searchable` | tsvector gerada | `title` (A), `exercise` e `closing_question` (B) |
| timestamps | | |

Índices: `[topic_id, position]`, GIN em `searchable`.

## study_sessions

| Coluna | Tipo | Regras |
| --- | --- | --- |
| `study_date` | date, NOT NULL | **único**: uma sessão por dia |
| `topic_id` | bigint, FK `study_topics` | set null |
| `item_id` | bigint, FK `study_items` | set null |
| `topic_name` | string | cópia do nome do tema; obrigatório fora de `skipped` |
| `item_title` | string | cópia do título do material |
| `status` | string, NOT NULL, default `in_progress` | `in_progress`, `done`, `skipped` |
| `elapsed_seconds` | integer, NOT NULL, default 0 | ≥ 0; tempo acumulado dos trechos já fechados |
| `running_since` | datetime | início do trecho atual; vazio = pausado |
| `finished_at` | datetime | |
| `learning` | text | até 1.000; obrigatório em `done` |
| `rating` | integer | 1 a 5 ou vazio |
| `free_day` | boolean, NOT NULL, default false | só em `skipped`: o dia é folga e não quebra a sequência |
| `searchable` | tsvector gerada | `learning` (A), `topic_name` e `item_title` (B) |
| timestamps | | |

Índices: único em `study_date`, GIN em `searchable`, `topic_id`, `item_id`.

Tempo estudado agora = `elapsed_seconds + (agora - running_since)` quando `running_since` existe.

Transições: `in_progress` → pausa/retoma (só muda `elapsed_seconds`/`running_since`) → `done` (fecha o trecho atual).
`skipped` é criada direto por "pular" ou "usar folga"; começar a estudar no mesmo dia substitui a sessão pulada.

## study_settings

Registro único (`Study::Setting.current` cria com os padrões).

| Coluna | Tipo | Padrão | Regras |
| --- | --- | --- | --- |
| `daily_minutes` | integer | 30 | 5 a 240 |
| `weekly_goal` | integer | 5 | 1 a 7 |
| `count_weekends` | boolean | false | true: sábado e domingo também são exigidos |
| `free_days_per_month` | integer | 2 | 0 a 10 |

## Regras calculadas (`Study::Progress`)

- **Sessão que conta**: `done` e tempo ≥ `min(20, daily_minutes)` minutos.
- **Sequência**: começa em hoje (conta 1 se já houver sessão que conta, senão 0, sem quebrar) e volta dia a dia: dia
  com sessão que conta soma 1; dia de folga ou fim de semana não exigido sem estudo não soma nem quebra; qualquer outro
  dia quebra. Para no primeiro dia sem nenhum registro anterior à primeira sessão.
- **Semana**: sessões que contam de segunda a hoje.
- **Folgas restantes**: `free_days_per_month` menos as folgas do mês de hoje.
- **Sugestão do dia** (`Study::Suggestion`): temas com o dia da semana de hoje em `weekdays`, ordenados pela data da
  última sessão (nunca estudado primeiro), depois por `position`; material = primeiro pendente por `position`.
