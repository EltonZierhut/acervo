# Tarefas: Módulo Estudos (fase 1)

**Entrada**: `specs/011-study-module/` (spec, plano, modelo de dados e contrato)

**Testes**: incluídos porque o princípio V da constituição exige testes de models e request tests.

**Formato**: `[P]` pode rodar em paralelo; `[USn]` é a história da spec.

## Fase 1: Preparação

- [X] T001 Criar a branch `011-study-module` a partir da `main` atualizada

## Fase 2: Base (bloqueia todas as histórias)

- [X] T002 Criar api/db/migrate/20261210000001_create_study_module.rb com as quatro tabelas, `CHECK`s, colunas geradas e índices de data-model.md, reversível por `change`
- [X] T003 Atualizar api/db/structure.sql (SQL equivalente aplicado num PostgreSQL 16, conferido com `pg_dump` e recarregado do zero)
- [X] T004 [P] Criar api/app/models/study.rb com `table_name_prefix` e api/app/models/study/study_day.rb
- [X] T005 [P] Registrar o módulo em api/config/modules.yml, o `namespace :study` em api/config/routes.rb e os nomes dos campos em config/locales/pt-BR.yml
- [X] T006 [P] Criar web/src/modules/study/{types.ts,api.ts,labels.ts} conforme contracts/study-api.md
- [X] T007 Criar web/src/modules/study/index.tsx, o ícone em core/icons.tsx e registrar em web/src/modules/index.ts

## Fase 3: História 2 - Trilha e fila (P1)

- [X] T008 [P] [US2] Testes em api/test/models/study/topic_and_item_test.rb: validações, dias, posição, mover, concluir, apagar tema, trilha inicial
- [X] T009 [US2] Criar models topic, item e default_track; controllers de temas e materiais; serialization.rb
- [X] T010 [US2] Criar pages/TrackPage.tsx e components/{ItemForm,WeekdayPicker}.tsx

## Fase 4: História 1 - Sessão do dia (P1)

- [X] T011 [P] [US1] Testes em api/test/models/study/session_test.rb: dia de estudo às 4h, começar, uma por dia, timer, encerrar, busca
- [X] T012 [US1] Criar models session, setting e suggestion; controllers today e sessions
- [X] T013 [US1] Criar pages/TodayPage.tsx e components/{FinishForm,ItemDetails,RatingPicker,StudyNav,useWakeLock}.tsx

## Fase 5: História 3 - Constância (P1)

- [X] T014 [P] [US3] Testes em api/test/models/study/progress_test.rb, regra por regra, e a sugestão do dia
- [X] T015 [US3] Criar api/app/models/study/progress.rb, "pular" e "usar folga" (`POST /today/skip`) e components/ProgressSummary.tsx

## Fase 6: Histórias 4 e 5 - Histórico e ajustes (P2)

- [X] T016 [US4] Criar pages/HistoryPage.tsx (busca, paginação, editar e apagar sessão)
- [X] T017 [US5] Criar controller de configurações e pages/SettingsPage.tsx

## Fase 7: Acabamento

- [X] T018 Request tests em api/test/integration/study_api_test.rb
- [X] T019 Rotas novas em web/e2e/responsive.spec.ts e respostas simuladas em e2e/mock-api.ts
- [X] T020 `npm run build`, `npm run lint` e `npm run test:e2e` nas rotas novas (360 px e tela larga, claro e escuro: 20 de 20)
- [ ] T021 `bin/rails test` (no CI do PR; o ambiente de desenvolvimento desta feature não tinha acesso ao rubygems.org)
- [X] T022 Atualizar a lista de módulos no CLAUDE.md e no README.md
- [ ] T023 Conferir no app instalado e no celular (roteiro de specs/008-pwa-installable/quickstart.md)
