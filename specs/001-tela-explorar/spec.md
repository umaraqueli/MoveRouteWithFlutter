# Feature Specification: Tela Explorar

**Feature Branch**: `001-tela-explorar`

**Created**: 2026-11-28

**Status**: Draft

**Input**: User description: "Tela Explorar: o usuário escolhe caminhada, corrida ou bicicleta, define a distância por slider ou presets, marca preferências de trajeto e vê estimativas de tempo, ritmo, ganho de elevação e calorias que se atualizam na hora. Depois pede uma sugestão de rota."

## Clarifications

### Session 2026-11-28

- Q: A faixa de distância deve ser a mesma para as três modalidades ou diferente para cada uma? → A: Faixa por modalidade: caminhada 1–15 km, corrida 1–42 km, bicicleta 5–120 km, com distâncias prontas próprias.
- Q: Na bicicleta, o ritmo deve aparecer como velocidade (km/h) ou como tempo por quilômetro (min/km)? → A: Bicicleta em km/h; caminhada e corrida em min/km.
- Q: Se a pessoa mudar modalidade, distância ou preferências depois de gerar uma sugestão, o que acontece com a sugestão na tela? → A: A sugestão some automaticamente assim que qualquer escolha muda.
- Q: Se a pessoa mudar uma escolha enquanto a sugestão está sendo gerada, o que acontece? → A: Os controles de modalidade, distância e preferências ficam bloqueados até o pedido terminar.
- Q: Quanto tempo o app deve esperar pela sugestão antes de desistir e mostrar erro? → A: 30 segundos.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Configurar o percurso e ver estimativas na hora (Priority: P1)

A pessoa abre a tela Explorar, escolhe como quer se mover (caminhada, corrida ou bicicleta),
ajusta a distância desejada arrastando um controle deslizante ou tocando em uma distância
pronta, e acompanha imediatamente quanto tempo vai levar, o ritmo esperado, o ganho de
elevação aproximado e as calorias estimadas.

**Why this priority**: É o núcleo da tela. Mesmo sem gerar rota, a pessoa já consegue planejar
o treino e entender o esforço envolvido antes de sair de casa.

**Independent Test**: Abrir a tela, alternar entre as três modalidades e mudar a distância;
verificar que os quatro indicadores mudam a cada interação, sem precisar de localização nem
de conexão.

**Acceptance Scenarios**:

1. **Given** a tela Explorar aberta pela primeira vez, **When** nenhuma escolha foi feita,
   **Then** a modalidade caminhada e a distância de 5 km aparecem selecionadas e os quatro
   indicadores já exibem valores coerentes com essa combinação.
2. **Given** caminhada com 5 km, **When** a pessoa seleciona corrida, **Then** tempo, ritmo,
   elevação e calorias são atualizados no mesmo instante para corrida com 5 km.
3. **Given** qualquer modalidade, **When** a pessoa arrasta o controle de distância,
   **Then** o valor exibido e os indicadores acompanham o movimento continuamente.
4. **Given** qualquer modalidade, **When** a pessoa toca em uma das distâncias prontas
   daquela modalidade, **Then** o controle deslizante passa para esse valor e os indicadores
   são recalculados.
5. **Given** corrida com 30 km, **When** a pessoa troca para caminhada, **Then** a distância
   é ajustada para o máximo da caminhada (15 km) e o controle mostra a faixa de 1 a 15 km.
6. **Given** os indicadores exibidos, **When** a pessoa os observa, **Then** fica claro que
   são estimativas e não medições.

---

### User Story 2 - Marcar preferências de trajeto (Priority: P2)

A pessoa marca uma ou mais preferências para o percurso — passar por parques, pouco
trânsito, vias iluminadas ou fazer um circuito — e pode desmarcá-las a qualquer momento.

**Why this priority**: Personaliza a sugestão e deixa a pessoa no controle, mas a tela já tem
valor sem preferências marcadas.

**Independent Test**: Marcar e desmarcar cada preferência e verificar o estado visual de
seleção; quando uma preferência influencia a estimativa (por exemplo, relevo), o indicador
correspondente é atualizado.

**Acceptance Scenarios**:

1. **Given** nenhuma preferência marcada, **When** a pessoa toca em "Parques", **Then** a
   opção fica visivelmente selecionada.
2. **Given** "Parques" selecionado, **When** a pessoa toca novamente, **Then** a opção é
   desmarcada.
3. **Given** várias preferências marcadas, **When** a pessoa muda modalidade ou distância,
   **Then** as preferências permanecem marcadas.

---

### User Story 3 - Pedir uma sugestão de rota (Priority: P3)

Com modalidade, distância e preferências definidas, a pessoa pede uma sugestão de rota e
recebe uma proposta de percurso de ida e volta próximo ao ponto de partida, com aviso de que
é apenas uma sugestão.

**Why this priority**: Fecha o fluxo da tela, mas depende de ponto de partida definido e do
serviço de sugestão; as histórias anteriores entregam valor sem ela.

**Independent Test**: Com ponto de partida definido (localização real, endereço manual ou
modo demonstração), pedir sugestão e verificar os estados de carregamento, sucesso e erro.

**Acceptance Scenarios**:

1. **Given** ponto de partida definido, **When** a pessoa pede uma sugestão, **Then** a tela
   mostra que a sugestão está sendo preparada, impede pedidos duplicados e bloqueia a troca
   de modalidade, distância e preferências até o pedido terminar.
2. **Given** a sugestão foi gerada, **When** ela é exibida, **Then** aparecem a descrição do
   percurso, o ponto de retorno, a distância aproximada e um aviso de que a rota não foi
   validada e exige avaliação local.
3. **Given** nenhum ponto de partida definido, **When** a pessoa pede uma sugestão,
   **Then** a tela orienta a definir localização, endereço manual ou modo demonstração antes
   de continuar.
4. **Given** a geração falhou, **When** o erro é exibido, **Then** a mensagem é
   compreensível em pt-BR e a pessoa pode tentar novamente sem perder suas escolhas.
5. **Given** uma sugestão exibida, **When** a pessoa altera modalidade, distância ou
   preferências, **Then** a sugestão é removida da tela e a pessoa pode pedir uma nova.

---

### Edge Cases

- Distância nos limites de cada modalidade (caminhada 1/15 km, corrida 1/42 km, bicicleta
  5/120 km): valores fora da faixa não podem ser escolhidos.
- Troca de modalidade com distância fora da nova faixa: a distância é ajustada para o limite
  mais próximo da nova faixa.
- Distâncias longas (corrida 42 km, bicicleta 120 km): estimativas continuam legíveis
  (tempo em horas e minutos, calorias sem estouro de layout).
- Tentativa de mudar uma escolha durante a geração da sugestão: os controles estão
  bloqueados e a escolha não muda.
- Toques rápidos e repetidos em modalidades/distâncias: os indicadores sempre refletem a
  última escolha.
- Pedido de sugestão em modo demonstração: a resposta deixa claro que é simulada e não usa a
  localização real.
- Resposta de sugestão incompleta ou fora do formato: tratada como erro, nunca exibida como
  rota parcial.
- Perda de conexão durante o pedido: erro tratável, escolhas preservadas.
- Sugestão sem resposta por 30 segundos: erro de tempo esgotado, controles liberados e
  escolhas preservadas.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: A tela MUST oferecer exatamente três modalidades — caminhada, corrida e
  bicicleta — com apenas uma selecionada por vez.
- **FR-002**: A tela MUST permitir escolher a distância por controle deslizante, com precisão
  de 0,5 km, dentro da faixa da modalidade selecionada: caminhada 1–15 km, corrida 1–42 km,
  bicicleta 5–120 km. Ao trocar de modalidade, uma distância fora da nova faixa MUST ser
  ajustada para o limite mais próximo.
- **FR-003**: A tela MUST oferecer distâncias prontas próprias de cada modalidade —
  caminhada 1, 3, 5 e 10 km; corrida 5, 10, 21 e 42 km; bicicleta 10, 20, 40 e 80 km — que, ao
  serem tocadas, atualizam o controle deslizante.
- **FR-004**: A tela MUST exibir quatro indicadores — tempo estimado, ritmo, ganho de
  elevação e calorias — recalculados a cada mudança de modalidade, distância ou preferência,
  sem depender de conexão.
- **FR-005**: Os indicadores MUST ser identificados como estimativas.
- **FR-006**: O ritmo MUST ser exibido em minutos por quilômetro para caminhada e corrida e
  em quilômetros por hora para bicicleta.
- **FR-007**: A tela MUST permitir marcar e desmarcar, de forma independente, as
  preferências: parques, pouco trânsito, vias iluminadas e circuito.
- **FR-008**: A tela MUST manter modalidade, distância e preferências enquanto a pessoa
  permanecer no app, inclusive após erro na geração de sugestão.
- **FR-009**: A tela MUST permitir pedir uma sugestão de rota apenas com ponto de partida
  definido; sem ele, MUST orientar a definir localização, endereço manual ou modo demonstração.
- **FR-010**: O pedido de sugestão MUST enviar modalidade, distância, preferências e ponto de
  partida, e MUST exibir estados distintos de carregamento, sucesso e erro.
- **FR-011**: A sugestão exibida MUST conter descrição, ponto de retorno, distância
  aproximada e aviso de que é uma sugestão não validada que exige avaliação local.
- **FR-012**: Respostas de sugestão incompletas ou fora do formato MUST ser tratadas como
  erro.
- **FR-013**: Quando modalidade, distância ou preferências mudarem após uma sugestão, a tela
  MUST remover a sugestão exibida, voltando ao estado anterior ao pedido.
- **FR-014**: Alvos de toque da tela MUST ter pelo menos 48 px e todos os textos MUST estar
  em pt-BR.
- **FR-015**: Enquanto uma sugestão estiver sendo gerada, os controles de modalidade,
  distância e preferências MUST ficar bloqueados, sendo liberados ao fim do pedido (sucesso
  ou erro).
- **FR-016**: Se a sugestão não chegar em até 30 segundos, o pedido MUST ser encerrado como
  erro de tempo esgotado, liberando os controles e permitindo tentar novamente.

### Key Entities

- **Modalidade**: forma de deslocamento (caminhada, corrida, bicicleta); define velocidade
  média de referência e gasto calórico por quilômetro.
- **Preferência de trajeto**: característica desejada do percurso (parques, pouco trânsito,
  iluminado, circuito); várias podem estar ativas.
- **Configuração de exploração**: combinação atual de modalidade, distância e preferências.
- **Estimativas**: tempo, ritmo, ganho de elevação e calorias derivados da configuração.
- **Pedido de sugestão**: configuração + ponto de partida enviados para gerar a rota.
- **Sugestão de rota**: descrição, ponto de retorno, distância aproximada, duração estimada,
  observações e limitações.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Os quatro indicadores são atualizados em menos de 100 ms após qualquer mudança
  de modalidade, distância ou preferência, percebidos como instantâneos.
- **SC-002**: A pessoa consegue configurar modalidade, distância e preferências e pedir uma
  sugestão em no máximo 5 toques a partir da tela aberta com ponto de partida definido.
- **SC-003**: 100% das sugestões exibidas trazem o aviso de que não são rotas validadas.
- **SC-004**: 100% das respostas de sugestão incompletas resultam em mensagem de erro, nunca
  em rota parcial exibida.
- **SC-005**: Em teste com usuários, pelo menos 90% identificam corretamente que tempo,
  ritmo, elevação e calorias são estimativas.

## Assumptions

- As distâncias prontas de corrida (5, 10, 21 e 42 km) seguem as provas de rua mais comuns;
  as de bicicleta (10, 20, 40 e 80 km) cobrem passeio curto a longão.
- Distância padrão de 5 km e modalidade padrão caminhada.
- Estimativas usam valores médios de referência por modalidade (velocidade e calorias por km)
  e não consideram peso, idade ou condicionamento da pessoa nesta fase.
- O ganho de elevação é uma estimativa aproximada; dados reais de relevo ficam para a Fase 8
  do roteiro.
- O ponto de partida (localização, endereço manual ou modo demonstração) vem do onboarding
  da Fase 1, já existente.
- A sugestão de rota pode vir do serviço simulado local enquanto o backend seguro de IA não
  existir (Fase 3 do roteiro).
- Abrir a rota no Google Maps e a tela de detalhes completa pertencem à Fase 4 e estão fora
  do escopo desta feature.
- As escolhas não precisam persistir após fechar o app.
