# Data Model: Tela Explorar

Todos os modelos são imutáveis e vivem em `lib/domain/models/`, exceto onde indicado.

## ActivityMode *(existente — `explore_preferences.dart`)*

`caminhada | corrida | bicicleta`. Sem mudanças.

## RoutePreference *(existente — `explore_preferences.dart`)*

`parques | poucoTransito | iluminado | circuito`. Sem mudanças.

## PaceUnit *(novo)*

`minPerKm | kmPerHour`.

## ActivityProfile *(novo — `activity_profile.dart`)*

Regras de referência por modalidade, obtidas por `ActivityProfile.of(ActivityMode)`.

| Campo | Tipo | caminhada | corrida | bicicleta |
|-------|------|-----------|---------|-----------|
| `minKm` | double | 1 | 1 | 5 |
| `maxKm` | double | 15 | 42 | 120 |
| `presetsKm` | List<double> | 1, 3, 5, 10 | 5, 10, 21, 42 | 10, 20, 40, 80 |
| `referenceSpeedKmh` | double | 5 | 9 | 18 |
| `caloriesPerKm` | int | 55 | 75 | 35 |
| `paceUnit` | PaceUnit | minPerKm | minPerKm | kmPerHour |

Operações:
- `clamp(double km) → double`: arredonda para múltiplo de 0,5 e limita a `[minKm, maxKm]`.
- `contains(double km) → bool`.

Validação: todo preset ∈ `[minKm, maxKm]`; `minKm < maxKm`.

## ExploreEstimates *(alterado — `explore_preferences.dart`)*

| Campo | Tipo | Regra |
|-------|------|-------|
| `durationMinutes` | int | `round(distanceKm / referenceSpeedKmh * 60)`, mínimo 1 |
| `paceUnit` | PaceUnit | da modalidade |
| `paceMinPerKm` | double | `60 / referenceSpeedKmh` |
| `speedKmh` | double | `referenceSpeedKmh` |
| `elevationGainM` | int | `round(distanceKm * fator)`; fator 7 com `poucoTransito`, senão 10 (estimativa grosseira, mantida do código atual) |
| `calories` | int | `round(distanceKm * caloriesPerKm)` |

Mudança: o campo `String pace` sai; formatação passa para `lib/ui/core/formatters.dart`.
`elevationGain` é renomeado para `elevationGainM` para explicitar a unidade.

## ExploreSelection *(conceitual — estado do ViewModel)*

`activityMode` (padrão caminhada), `distanceKm` (padrão 5, sempre `profile.clamp`),
`preferences` (Set, padrão vazio). Não persiste ao fechar o app.

## RouteRequest *(existente)*

Sem mudanças: modalidade, distância, preferências, latitude/longitude ou endereço manual.

## RouteSuggestion *(existente)*

Sem mudanças. Validada pelo `RouteRepository` (descrição, ponto intermediário, métricas > 0,
limitações não vazias).

## RouteGenerationState *(existente)*

Transições:

```text
idle ──generateRoute()──▶ loading ──ok──▶ success
  ▲                          │
  │                          └─erro/timeout 30 s──▶ error
  │
  └── qualquer mudança de modalidade/distância/preferência a partir de success ou error
```

- Em `loading`, mudanças de modalidade, distância e preferências são ignoradas (FR-015) e
  `generateRoute()` não inicia novo pedido.
- Sem ponto de partida, `generateRoute()` vai direto para `error` com orientação (FR-009).
