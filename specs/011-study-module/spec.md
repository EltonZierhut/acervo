# Especificação da feature: Módulo Estudos (fase 1)

**Branch da feature**: `011-study-module`

**Criada em**: 2026-12-10

**Status**: Rascunho

**Entrada**: Descrição do usuário: "Trabalho como tech lead e quero focar em seguir para staff. Preciso criar uma cultura
de estudos diária, de 30 minutos por dia." O desenho do módulo foi combinado antes num documento ("Acervo — Módulo de
Estudos"); esta spec é a fase 1 dele, ajustada às regras do repositório (sem `user_id`, módulos independentes).

## Visão geral e fases

O módulo **Estudos** sustenta uma rotina diária curta de estudo. O que mata esse hábito é perder parte da sessão
decidindo o que estudar, então o Acervo abre cada dia com a sessão pronta: o tema do dia (pela trilha), o próximo
material da fila daquele tema, um exercício e uma pergunta de fechamento. A pessoa toca em "Começar", estuda com um
timer de 30 minutos e fecha registrando o que aprendeu em uma linha. A sequência de dias estudados e a meta semanal
mantêm a constância.

Fases, cada uma com spec própria:

1. **Esta feature**: trilha (temas por dia da semana), fila de materiais por tema, sessão do dia com timer, fechamento
   com aprendizado e nota, sequência, meta semanal, dias de folga, histórico pesquisável e configurações. Trilha
   inicial "rumo a staff" criada com um toque.
2. Integrações com Flashcards (aprendizado vira cartão) e Brag document (aprendizado vira conquista), que exigem um
   contrato no núcleo (princípio I); lembrete diário, se o Acervo ganhar notificações push; calendário de histórico e
   estatísticas por tema.
3. Sessão sugerida por IA a partir do tema e do histórico; importação de lista de leitura.

Fora de todas as fases por ora: multiusuário, trilhas compartilhadas, uso sem internet (princípio VII: os dados
exigem conexão).

## Cenários de uso e testes *(obrigatório)*

### História 1 - Estudar a sessão do dia (Prioridade: P1)

Ao abrir o módulo, a pessoa vê a sessão do dia já montada e começa a estudar com um toque. O timer conta os 30
minutos, pode ser pausado e, ao encerrar, ela registra o aprendizado.

**Por que esta prioridade**: é o hábito em si; sem isso o módulo não tem valor.

**Teste independente**: com um tema agendado para hoje e um material na fila, abrir `/estudos`, tocar em "Começar",
pausar, retomar, encerrar com um aprendizado e ver a sessão como concluída.

**Cenários de aceitação**:

1. **Dado** um tema agendado para o dia da semana de hoje com materiais pendentes, **quando** abro o módulo, **então**
   vejo o tema, o primeiro material pendente da fila (com link, exercício e pergunta de fechamento) e o botão
   "Começar 30 min".
2. **Dado** a sessão sugerida, **quando** toco em "Começar", **então** a sessão do dia é criada em andamento e o timer
   mostra o tempo restante; ao recarregar a página, o timer continua de onde estava.
3. **Dado** uma sessão em andamento, **quando** pauso e retomo, **então** o tempo pausado não conta.
4. **Dado** uma sessão em andamento, **quando** encerro informando o aprendizado, uma nota de 1 a 5 e "terminei este
   material", **então** a sessão fica concluída com a duração estudada e o material sai da fila.
5. **Dado** que encerro sem escrever o aprendizado, **então** o sistema recusa e pede o aprendizado.
6. **Dado** que vários temas estão agendados para hoje, **então** a sugestão é o tema estudado há mais tempo (nunca
   estudado vem primeiro).
7. **Dado** que nenhum tema está agendado para hoje, **então** o módulo diz que não há tema para hoje e deixa escolher
   qualquer tema para estudar mesmo assim.
8. **Dado** a sessão sugerida, **quando** escolho outro tema, **então** a sessão começa com esse tema e o primeiro
   material pendente dele.
9. **Dado** que a sessão de hoje já foi concluída, **quando** abro o módulo, **então** vejo o resumo dela e não é
   possível criar uma segunda sessão no mesmo dia.

### História 2 - Montar a trilha e a fila de materiais (Prioridade: P1)

A pessoa organiza os temas que quer estudar, define em que dias da semana cada um aparece e mantém uma fila de
materiais por tema.

**Por que esta prioridade**: a sessão do dia depende da trilha.

**Teste independente**: sem nenhum tema, tocar em "Usar trilha rumo a staff", ver os cinco temas criados, adicionar um
material a um deles, mudá-lo de posição e marcá-lo como concluído.

**Cenários de aceitação**:

1. **Dado** que não há temas, **quando** toco em "Usar trilha rumo a staff", **então** são criados os temas
   Arquitetura e system design (segunda), Escrita técnica (terça), Profundidade técnica (quarta), Liderança sem
   autoridade (quinta) e Aplicação no trabalho (sexta), cada um com um foco e um material inicial de exemplo.
2. **Dado** que já existem temas, **então** a trilha inicial não é oferecida nem criada de novo.
3. **Dado** um tema, **quando** altero nome, foco ou dias da semana, **então** a sugestão do dia passa a seguir os
   novos dias.
4. **Dado** um tema, **quando** adiciono um material com tipo, título, link opcional, exercício e pergunta de
   fechamento, **então** ele entra no fim da fila do tema.
5. **Dado** materiais na fila, **quando** subo ou desço um deles, **então** a ordem muda e a próxima sessão usa o
   primeiro pendente.
6. **Dado** um material concluído, **quando** o marco como pendente de novo, **então** ele volta à fila.
7. **Dado** um tema com sessões no histórico, **quando** o apago, **então** os materiais dele são apagados e as sessões
   continuam no histórico com o nome do tema.
8. Temas também sobem e descem de posição; nomes de tema são únicos (sem diferenciar maiúsculas).

### História 3 - Manter a constância (Prioridade: P1)

A pessoa vê quantos dias seguidos estudou e quanto falta para a meta da semana, e pode usar dias de folga sem perder
a sequência.

**Por que esta prioridade**: a constância é o objetivo declarado ("cultura de estudos diária").

**Teste independente**: com sessões concluídas nos últimos dias úteis, ver a sequência e a meta semanal; usar um dia
de folga e ver que a sequência não quebra.

**Cenários de aceitação**:

1. Um dia conta para a sequência quando tem sessão concluída com pelo menos 20 minutos estudados (ou a duração
   diária configurada, se for menor que 20).
2. Por padrão só os dias úteis são exigidos: sábado e domingo sem estudo não quebram a sequência; com estudo, contam
   como dia a mais.
3. Hoje ainda sem estudo não quebra a sequência; ela só quebra num dia anterior exigido sem estudo nem folga.
4. **Dado** que hoje não vou estudar, **quando** uso um dia de folga, **então** o dia fica registrado como folga e
   não quebra a sequência. O limite padrão é de 2 folgas por mês; acima dele, o sistema recusa.
5. **Dado** que hoje não vou estudar, **quando** só pulo o dia (sem folga), **então** o dia fica registrado como pulado
   e a sequência quebra amanhã. Ainda é possível estudar hoje mesmo depois de pular.
6. A meta semanal (padrão 5 sessões, de segunda a domingo) mostra quantas sessões que contam foram feitas na semana.
7. O dia de estudo vira às 4h, no fuso America/Sao_Paulo: estudar à 1h da madrugada conta para o dia anterior.

### História 4 - Consultar o histórico (Prioridade: P2)

A pessoa encontra o que aprendeu antes, buscando nos aprendizados.

**Teste independente**: com três sessões concluídas, buscar uma palavra do aprendizado de uma delas e ver só ela.

**Cenários de aceitação**:

1. O histórico lista as sessões, da mais recente para a mais antiga, com data, tema, material, duração, nota,
   aprendizado e situação (concluída, em andamento, pulada, folga), paginado.
2. A busca encontra palavras inteiras e pedaços de texto no aprendizado, no tema e no título do material.
3. É possível corrigir o aprendizado e a nota de uma sessão concluída e apagar uma sessão.

### História 5 - Ajustar a rotina (Prioridade: P2)

**Cenários de aceitação**:

1. A pessoa configura a duração diária (5 a 240 minutos, padrão 30), a meta semanal (1 a 7, padrão 5), se fins de
   semana são exigidos (padrão não) e as folgas por mês (0 a 10, padrão 2).
2. A duração configurada muda o timer e o botão "Começar N min".

### Casos de borda

- Sessão de um dia anterior esquecida em andamento: aparece no histórico como "em andamento" e pode ser encerrada ou
  apagada; não impede a sessão de hoje.
- Material apagado depois de usado: a sessão guarda o título dele. Se a sessão ainda estiver em andamento, a tela Hoje
  avisa e oferece os próximos materiais pendentes do tema para continuar.
- Tema sem materiais pendentes: a sessão é sugerida só com o tema e o foco ("estudo livre").
- Encerrar com o timer passando dos 30 minutos: a duração real é registrada (o timer mostra o tempo extra).
- Toques repetidos em "Começar": uma sessão por dia, garantida também no banco.

## Requisitos *(obrigatório)*

### Requisitos funcionais

- **FR-001**: O sistema DEVE guardar temas com nome (único, até 100 caracteres), foco (texto opcional), dias da semana
  (0 a 6, domingo a sábado) e posição.
- **FR-002**: O sistema DEVE guardar materiais por tema com tipo (livro, artigo, vídeo, curso, exercício, caso real,
  outro), título (obrigatório, até 200), link http(s) opcional, exercício, pergunta de fechamento, posição e data de
  conclusão (vazia = pendente).
- **FR-003**: O sistema DEVE criar a trilha inicial "rumo a staff" (cinco temas com foco, dias e um material cada) a
  pedido, só quando não existir nenhum tema.
- **FR-004**: O sistema DEVE sugerir a sessão do dia sem gravar nada: entre os temas agendados para o dia da semana de
  hoje, o estudado há mais tempo, e o primeiro material pendente dele.
- **FR-005**: O sistema DEVE permitir no máximo uma sessão por dia de estudo e permitir começar com qualquer tema e
  material pendente dele.
- **FR-006**: O timer DEVE ser guardado no servidor (tempo acumulado + início do trecho atual), para continuar depois
  de recarregar ou trocar de aparelho.
- **FR-007**: Encerrar DEVE exigir o aprendizado (até 1.000 caracteres), aceitar nota de 1 a 5 e, se pedido, concluir o
  material.
- **FR-008**: O sistema DEVE calcular a sequência, as sessões da semana e as folgas restantes no mês conforme a
  História 3.
- **FR-009**: Sessões DEVEM ser pesquisáveis (`Searchable`) e listadas com paginação.
- **FR-010**: A sessão DEVE guardar o nome do tema e o título do material, para o histórico sobreviver a exclusões.
- **FR-011**: Configurações em registro único, criado com os padrões no primeiro acesso.
- **FR-013**: A tela Hoje DEVE mostrar até 3 próximos materiais pendentes do tema do dia e permitir trocar o material
  da sessão em andamento por outro pendente do mesmo tema.
- **FR-012**: Telas a partir de 360 px, tudo por toque (subir/descer em vez de arrastar), no app instalado; a tela fica
  acesa durante o timer quando o navegador permitir (Wake Lock).

### Entidades principais

- **Tema** (`Study::Topic`): parte da trilha, com dias da semana.
- **Material** (`Study::Item`): item da fila de um tema.
- **Sessão** (`Study::Session`): o estudo de um dia (ou o registro de pulo/folga).
- **Configuração** (`Study::Setting`): duração, meta, fins de semana, folgas.

## Critérios de sucesso *(obrigatório)*

- **SC-001**: Da abertura do módulo ao timer rodando: 1 toque, com a trilha montada.
- **SC-002**: Fechar a sessão leva menos de 30 segundos (uma linha + nota).
- **SC-003**: A sequência e a meta semanal batem com as regras da História 3 nos testes de model.
- **SC-004**: Busca no histórico responde em menos de 1 s com 1.000 sessões (índice GIN).
