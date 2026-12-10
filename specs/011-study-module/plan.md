# Plano de implementação: Módulo Estudos (fase 1)

**Branch**: `011-study-module` | **Data**: 2026-12-10 | **Spec**: [spec.md](spec.md)

## Resumo

Novo módulo `study`: quatro tabelas (`study_topics`, `study_items`, `study_sessions`, `study_settings`), três POROs
testáveis sem controller (`Study::StudyDay`, `Study::Suggestion`, `Study::Progress`), API em `/api/v1/study/...` e a
área `/estudos` no frontend com quatro telas: Hoje (sugestão, timer, fechamento), Trilha (temas e filas), Histórico
(busca) e Configurações.

## Contexto técnico

**Linguagem/versão**: Ruby 3.3 com Rails 8 (API); TypeScript com React 19 e Vite

**Dependências principais**: as já existentes. Nenhuma dependência nova (Wake Lock é API do navegador).

**Armazenamento**: PostgreSQL 16; quatro tabelas novas com prefixo `study_`

**Testes**: Minitest (models, `Progress` regra por regra, `Suggestion`, request tests); `npm run build`, `npm run lint`
e `npm run test:e2e`

**Metas de desempenho**: `GET /today` faz um punhado de consultas (sessões dos últimos 400 dias para a sequência, uma
consulta agrupada para a última sessão de cada tema). Busca no histórico com índice GIN.

**Restrições**: módulo não importa nada de outro módulo (o `StudyDay` é próprio, embora igual ao dos Flashcards); sem
`user_id`; uma instância, sem jobs.

## Constitution Check

| Princípio | Situação | Observação |
|-----------|----------|------------|
| I. Modularidade | OK | Namespace `Study::`, tabelas `study_*`, controllers em `api/v1/study/`, `web/src/modules/study/`, registro em `modules.yml` e `modules/index.ts`. Integrações com Flashcards e Brag ficam para a fase 2, com contrato no núcleo. |
| II. Simplicidade | OK | Sem dependências, sem jobs; timer guardado como tempo acumulado + início do trecho; sequência calculada na hora, não guardada; reordenar por subir/descer. Lembrete push adiado: exigiria Web Push, chaves VAPID e um agendador. |
| III. Busca central | OK | Sessões (o histórico de aprendizados) usam `Searchable` com lista paginada; materiais também têm `searchable`. Temas são uma lista curta. |
| IV. API estável | OK | Só rotas novas; erros no formato padrão; `types.ts` espelha `contracts/study-api.md`. |
| V. Qualidade | OK | Testes de models e request tests; migration reversível por `change`. |
| VI. Idioma | OK | Interface em português; código e API em inglês; rotas do frontend em português (`/estudos/trilha`). |
| VII. Responsivo e instalável | OK | Botões grandes, subir/descer por toque, dias da semana como botões de 44 px; Wake Lock opcional; nada da API no service worker; rotas novas em `e2e/responsive.spec.ts`. |

## Estrutura

```text
api/
├── db/migrate/20261210000001_create_study_module.rb
├── app/models/study.rb
├── app/models/study/{topic,item,session,setting}.rb
├── app/models/study/{study_day,suggestion,progress,default_track}.rb
├── app/controllers/api/v1/study/{today,sessions,topics,items,settings}_controller.rb
├── app/controllers/api/v1/study/serialization.rb
└── test/{models/study/*,integration/study_api_test.rb}
web/src/modules/study/
├── api.ts, types.ts, labels.ts, index.tsx
├── components/{StudyNav,ProgressBar,Timer,FinishForm,WeekdayPicker,ItemForm}.tsx
└── pages/{TodayPage,TrackPage,HistoryPage,SettingsPage}.tsx
```

Rotas do frontend: `/estudos`, `/estudos/trilha`, `/estudos/historico`, `/estudos/configuracoes`.
