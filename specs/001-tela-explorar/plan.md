# Implementation Plan: Tela Explorar

**Branch**: `001-tela-explorar` | **Date**: 2026-11-28 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/001-tela-explorar/spec.md`

## Summary

Evoluir a tela Explorar já existente para atender a spec esclarecida: faixa de distância e
presets por modalidade, passo de 0,5 km, quatro estimativas (incluindo elevação) calculadas em
um use case puro, ritmo em km/h para bicicleta, sugestão que some ao mudar escolhas, controles
bloqueados durante a geração e tempo limite de 30 s. A abordagem move as regras hoje espalhadas
no `ExploreViewModel` e na `ExploreView` para o domínio (`ActivityProfile` +
`CalculateExploreEstimates`), mantendo a View apenas com layout.

## Technical Context

**Language/Version**: Dart SDK ^3.4.0 / Flutter estável (conforme `pubspec.yaml`)

**Primary Dependencies**: `provider` (ChangeNotifier), `dio`, `geolocator`, `url_launcher` — já
presentes; nenhuma dependência nova

**Storage**: N/A (seleção não persiste ao fechar o app)

**Testing**: `flutter_test` (unitários de domínio, repository e ViewModel; widget test existente)

**Target Platform**: Android, iOS e Web

**Project Type**: mobile-app (Flutter)

**Performance Goals**: estimativas recalculadas em < 100 ms por interação (SC-001); slider a 60 fps

**Constraints**: cálculo offline; tempo limite de 30 s na sugestão; textos pt-BR; alvos ≥ 48 px

**Scale/Scope**: 1 tela, 3 modalidades, 4 preferências, ~6 arquivos de produção alterados/criados

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Princípio | Verificação | Status |
|-----------|-------------|--------|
| I. Pessoa no controle | Sugestão só por comando explícito; nada é gerado automaticamente ao mudar escolhas | ✅ |
| II. Segurança | Cartão de sugestão mantém aviso de rota não validada; Repository rejeita resposta sem limitações | ✅ |
| III. Clareza em movimento | Indicadores rotulados como estimativa; unidades familiares por modalidade; pt-BR; ≥ 48 px | ✅ |
| IV. Privacidade | Nenhum log novo de coordenadas; mensagens de erro não expõem detalhes técnicos | ✅ |
| V. Transparência da IA | Resposta validada no Repository; incompleta → erro; estimativas identificadas | ✅ |
| VI. Arquitetura | Regras saem da View/ViewModel para `ActivityProfile` e use case; View sem regra | ✅ |
| VII. Evolução incremental | Sem dependências novas; escopo limitado à Fase 2 | ✅ |
| Restrição: sem chaves no app | **Pré-existente**: `GEMINI_API_KEY` via `--dart-define` em `lib/main.dart`. Esta feature não amplia o uso | ⚠️ registrado |

**Pós-design (Fase 1)**: reavaliado após `data-model.md` e `contracts/` — sem novas violações.

## Project Structure

### Documentation (this feature)

```text
specs/001-tela-explorar/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── explore-view-model.md
│   └── route-repository.md
├── checklists/requirements.md
└── tasks.md             # /speckit-tasks
```

### Source Code (repository root)

```text
lib/
├── domain/
│   ├── models/
│   │   ├── activity_profile.dart          # NOVO: faixa, presets, velocidade, calorias, unidade
│   │   └── explore_preferences.dart       # ALTERA: ExploreEstimates estruturado
│   └── use_cases/
│       └── calculate_explore_estimates.dart  # NOVO: cálculo puro
├── data/
│   └── repositories/route_repository.dart # ALTERA: timeout 30 s injetável
└── ui/
    ├── core/formatters.dart               # NOVO: ritmo, velocidade, duração pt-BR
    └── features/explore/
        ├── view_models/explore_view_model.dart  # ALTERA: clamp, bloqueio, limpar sugestão
        └── views/explore_view.dart              # ALTERA: slider/presets do perfil, 4º indicador, desabilitar em loading

test/
├── domain/models/activity_profile_test.dart
├── domain/use_cases/calculate_explore_estimates_test.dart
├── ui/core/formatters_test.dart
├── data/repositories/route_repository_test.dart
└── ui/features/explore/view_models/explore_view_model_test.dart
```

**Structure Decision**: estrutura `data/domain/ui` já existente e prescrita pela constituição;
testes espelham `lib/`.

## Notas de implementação

- `ExploreView` hoje exibe só 3 indicadores (tempo, ritmo, calorias): acrescentar elevação (FR-004)
  e rótulo de estimativa (FR-005).
- `ExploreView` usa `min: 1, max: 20, divisions: 38` e presets `[1, 3, 5, 10]` fixos: passar a ler
  de `viewModel.profile`.
- `ExploreViewModel.generateRoute` usa `error.toString()`: trocar pela regra de mensagens do
  contrato (R7).
- O botão de gerar já fica desabilitado em loading; estender aos controles (FR-015).

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| `GeminiRouteAiService` com chave no app (pré-existente) | Protótipo de IA real antes do backend | Fora do escopo desta feature; correção (backend Firebase/Cloud Run) é da Fase 3. Não usar `GEMINI_API_KEY` em builds distribuídos até lá |
| Use case `CalculateExploreEstimates` | Regra reutilizada na Fase 4 (detalhes) e principal alvo de teste | Getter no ViewModel mistura regra e estado de tela |
