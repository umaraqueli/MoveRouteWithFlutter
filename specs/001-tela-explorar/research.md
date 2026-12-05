# Research: Tela Explorar

Pesquisa da Fase 0. Não há `NEEDS CLARIFICATION` no Technical Context; as decisões abaixo
resolvem escolhas de projeto a partir do código existente em `lib/` e da constituição.

## R1. Onde ficam as regras por modalidade (faixa, presets, velocidade, calorias)

- **Decision**: Criar `ActivityProfile` (domínio, imutável) com `minKm`, `maxKm`, `presetsKm`,
  `referenceSpeedKmh`, `caloriesPerKm` e `paceUnit`, obtido por
  `ActivityProfile.of(ActivityMode)`.
- **Rationale**: Hoje os valores estão espalhados em `switch` dentro do `ExploreViewModel` e
  hardcoded na View (`min: 1, max: 20`, `[1, 3, 5, 10]`). Concentrar no domínio deixa a View
  sem regra (princípio VI) e torna as faixas testáveis.
- **Alternatives considered**: manter `switch` no ViewModel (rejeitado: View continuaria com
  limites próprios); arquivo de configuração JSON (rejeitado: complexidade sem ganho nesta fase).

## R2. Cálculo das estimativas

- **Decision**: Use case puro `CalculateExploreEstimates` em `lib/domain/use_cases/`, recebendo
  modalidade, distância e preferências e devolvendo `ExploreEstimates` estruturado (sem
  strings formatadas).
- **Rationale**: A regra é reutilizada (Explorar agora; detalhes da rota na Fase 4) e é o
  ponto mais testável da feature. Função pura atende SC-001 (<100 ms) com folga.
- **Alternatives considered**: getter no ViewModel (situação atual; rejeitado por misturar
  regra com estado de tela e devolver `pace` como `String`).

## R3. Unidade de ritmo e formatação

- **Decision**: `ExploreEstimates` guarda `paceMinPerKm` e `speedKmh` como números e
  `paceUnit` (`minPerKm` | `kmPerHour`). A formatação pt-BR (ex.: `6:40 /km`, `18 km/h`,
  `1 h 05 min`) fica em `lib/ui/core/formatters.dart`.
- **Rationale**: Clarificação Q2 (bicicleta em km/h). Separar valor de apresentação permite
  testar cálculo e formato isoladamente e suporta durações longas (42 km / 120 km).
- **Alternatives considered**: manter `String pace` no domínio (rejeitado: mistura UI e regra).

## R4. Ajuste da distância ao trocar modalidade e passo de 0,5 km

- **Decision**: `ActivityProfile.clamp(double km)` arredonda para múltiplo de 0,5 e limita à
  faixa. O ViewModel chama `clamp` em `setDistance` e em `selectActivity`. O `Slider` usa
  `divisions = (maxKm - minKm) / 0.5`.
- **Rationale**: FR-002 e cenário de aceite 1.5 (corrida 30 km → caminhada 15 km).
- **Alternatives considered**: resetar para a distância padrão ao trocar (rejeitado pela
  clarificação Q1: ajustar ao limite mais próximo).

## R5. Sugestão some ao mudar escolhas e controles bloqueados durante a geração

- **Decision**: No ViewModel, `selectActivity`, `setDistance` e `togglePreference` retornam sem
  efeito se `generation.status == loading` (FR-015) e, caso contrário, voltam `generation` para
  `idle` (FR-013). A View desabilita os controles com base em `isGenerating`.
- **Rationale**: Clarificações Q3 e Q4. Bloquear no ViewModel (e não só na View) garante a regra
  mesmo com chamadas programáticas e é testável sem widget.

## R6. Tempo limite de 30 s

- **Decision**: `RouteRepository` aplica `Future.timeout` com duração injetável
  (padrão 30 s) e converte `TimeoutException` em
  `RouteRepositoryException('A sugestão demorou demais. Tente novamente.')`.
- **Rationale**: Clarificação Q5. O Repository já concentra validação da resposta; a duração
  injetável permite testar com milissegundos sem pacote extra.
- **Alternatives considered**: timeout no Dio (rejeitado: só cobre o Gemini, não o serviço demo
  nem o futuro backend); `fake_async` (rejeitado: dependência nova desnecessária).

## R7. Mensagens de erro

- **Decision**: O ViewModel exibe a mensagem de `RouteRepositoryException` e, para qualquer
  outra exceção, uma mensagem genérica pt-BR ("Não foi possível gerar a sugestão. Tente
  novamente.").
- **Rationale**: Hoje `error.toString()` pode expor texto técnico em inglês (Dio) ao usuário,
  ferindo FR-014 e o princípio III.

## R8. Integração Gemini direta no app (achado fora do escopo)

- **Finding**: `lib/main.dart` lê `GEMINI_API_KEY` via `--dart-define` e
  `GeminiRouteAiService` chama a API do Gemini direto do app. Uma chave passada por
  `--dart-define` fica embutida no binário — conflita com a constituição (IA só via backend
  seguro, sem chaves no app).
- **Decision**: Esta feature não altera nem amplia essa integração; o padrão continua sendo o
  `DemoRouteAiService` quando a chave não é passada. A correção (backend Firebase) pertence à
  Fase 3 do roteiro e está registrada em Complexity Tracking do `plan.md`.
