# Contract: ExploreViewModel (UI ↔ estado)

Contrato público que a `ExploreView` consome. A View só lê estes getters e chama estes
comandos; não acessa Services nem Repositories.

## Estado (getters)

| Getter | Tipo | Observação |
|--------|------|------------|
| `activityMode` | ActivityMode | padrão `caminhada` |
| `profile` | ActivityProfile | perfil da modalidade atual (faixa, presets, unidade) |
| `distanceKm` | double | sempre dentro de `profile` e múltiplo de 0,5 |
| `preferences` | Set<RoutePreference> | não modificável |
| `estimates` | ExploreEstimates | recalculado a cada leitura a partir da seleção |
| `generation` | RouteGenerationState | idle / loading / success / error |
| `isGenerating` | bool | `generation.status == loading`; View desabilita controles |
| `location` | LocationState | existente, sem mudança |

## Comandos

| Comando | Efeito | Em `loading` |
|---------|--------|--------------|
| `selectActivity(mode)` | troca modalidade; `distanceKm = profile.clamp(distanceKm)`; `generation → idle` | ignorado |
| `setDistance(km)` | `distanceKm = profile.clamp(km)`; `generation → idle` | ignorado |
| `togglePreference(p)` | marca/desmarca; `generation → idle` | ignorado |
| `generateRoute()` | sem ponto de partida → `error` com orientação; senão `loading` → `success` / `error` | ignorado |
| `openGeneratedRoute()`, `requestLocation()`, `useDemoMode()`, `useManualAddress()` | existentes, sem mudança | — |

Toda mudança efetiva notifica os ouvintes uma única vez.

## Mensagens (pt-BR)

- Sem ponto de partida: "Defina um ponto de partida antes de gerar uma rota." (existente)
- Tempo esgotado: "A sugestão demorou demais. Tente novamente."
- Resposta inválida: mensagens atuais do `RouteRepository`.
- Erro inesperado: "Não foi possível gerar a sugestão. Tente novamente."
