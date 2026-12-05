---
description: "Task list for Tela Explorar"
---

# Tasks: Tela Explorar

**Input**: Design documents from `specs/001-tela-explorar/`

**Prerequisites**: `plan.md`, `spec.md`, `data-model.md`, `research.md`, `contracts/`, `quickstart.md`

**Organization**: Tasks are grouped by user story and ordered by dependency.

## Phase 1: Setup

**Purpose**: Confirm the existing Flutter structure and prepare the feature for implementation.

- [ ] T001 Review `specs/001-tela-explorar/plan.md`, `specs/001-tela-explorar/spec.md`, `specs/001-tela-explorar/data-model.md`, and `specs/001-tela-explorar/contracts/` against the current `lib/` tree
- [ ] T002 [P] Confirm `provider`, `dio`, `geolocator`, and `url_launcher` remain the only dependencies required by `pubspec.yaml`
- [ ] T003 [P] Add or update feature test directories under `test/domain/models`, `test/domain/use_cases`, `test/ui/core`, `test/data/repositories`, and `test/ui/features/explore/view_models`

## Phase 2: Foundational

**Purpose**: Add shared domain and formatting primitives before changing the stories.

- [ ] T004 [P] Create `ActivityProfile` and `PaceUnit` in `lib/domain/models/activity_profile.dart`, implementing the `ActivityProfile` rules and constrained fields from `data-model.md` (`ActivityProfile.minKm`, `ActivityProfile.maxKm`, `ActivityProfile.presetsKm`, `ActivityProfile.referenceSpeedKmh`, `ActivityProfile.caloriesPerKm`, `ActivityProfile.paceUnit`)
- [ ] T005 [P] Refactor `ExploreEstimates` in `lib/domain/models/explore_preferences.dart` to expose the structured numeric fields from `data-model.md` (`ExploreEstimates.durationMinutes`, `ExploreEstimates.paceUnit`, `ExploreEstimates.paceMinPerKm`, `ExploreEstimates.speedKmh`, `ExploreEstimates.elevationGainM`, `ExploreEstimates.calories`)
- [ ] T006 Implement pure `CalculateExploreEstimates` in `lib/domain/use_cases/calculate_explore_estimates.dart`, using the `ExploreEstimates` rules for `ExploreEstimates.durationMinutes`, `ExploreEstimates.paceMinPerKm`, `ExploreEstimates.speedKmh`, `ExploreEstimates.elevationGainM`, and `ExploreEstimates.calories` from `data-model.md`
- [ ] T007 [P] Add Portuguese formatting helpers for duration, pace, speed, distance, and elevation in `lib/ui/core/formatters.dart`
- [ ] T008 [P] Add unit tests for `ActivityProfile` constraints (`ActivityProfile.minKm`, `ActivityProfile.maxKm`, `ActivityProfile.presetsKm`) and 0.5 km clamping in `test/domain/models/activity_profile_test.dart`
- [ ] T009 [P] Add unit tests for `CalculateExploreEstimates` and all constrained `ExploreEstimates` fields in `test/domain/use_cases/calculate_explore_estimates_test.dart`
- [ ] T010 [P] Add formatter tests for `6:40 /km`, `18 km/h`, `45 min`, `1 h 05 min`, and metric labels in `test/ui/core/formatters_test.dart`

**Checkpoint**: Domain calculations and formatting are independently testable without Flutter widgets, network, location, or IA.

## Phase 3: User Story 1 - Configurar o percurso e ver estimativas na hora (P1) 🎯 MVP

**Goal**: Configure the three activities and distance ranges while four offline estimates update immediately.

**Independent test**: Open the Explore screen, switch between activities, move the slider, select presets, and verify the four labeled estimates update without location or network.

### Implementation

- [ ] T011 [US1] Inject `ActivityProfile` selection and `CalculateExploreEstimates` into `lib/ui/features/explore/view_models/explore_view_model.dart`, keeping the default caminhada and 5 km selection from `spec.md`
- [ ] T012 [US1] Implement profile-aware distance clamping and 0.5 km steps in `lib/ui/features/explore/view_models/explore_view_model.dart`, citing `ActivityProfile.minKm`, `ActivityProfile.maxKm`, and `ActivityProfile.clamp` in `data-model.md`
- [ ] T013 [US1] Update `selectActivity` in `lib/ui/features/explore/view_models/explore_view_model.dart` to clamp the current distance to the new profile and preserve valid preferences, covering the corrida 30 km to caminhada 15 km scenario
- [ ] T014 [US1] Update `lib/ui/features/explore/views/explore_view.dart` to read slider min/max/divisions and presets from `viewModel.profile`, with touch targets of at least 48 px
- [ ] T015 [US1] Replace the current three-metric block in `lib/ui/features/explore/views/explore_view.dart` with four clearly labeled estimated indicators: tempo, ritmo/velocidade, elevação, and calorias
- [ ] T016 [US1] Update `lib/ui/features/explore/views/explore_view.dart` to use `lib/ui/core/formatters.dart`, displaying walking/running pace as min/km and bicycle pace as km/h
- [ ] T017 [P] [US1] Add ViewModel tests for default selection, activity switching, profile clamping, presets, and immediate estimate updates in `test/ui/features/explore/view_models/explore_view_model_test.dart`

**Checkpoint**: User Story 1 works offline and independently; the four estimates update in under 100 ms for local state changes.

## Phase 4: User Story 2 - Marcar preferências de trajeto (P2)

**Goal**: Independently select and deselect parks, low traffic, illuminated roads, and circuit preferences while preserving the current configuration.

**Independent test**: Toggle each preference on and off, verify visual selection, and verify the selection remains after activity and distance changes.

- [ ] T018 [US2] Update `togglePreference` in `lib/ui/features/explore/view_models/explore_view_model.dart` to recalculate estimates through `CalculateExploreEstimates` and preserve preferences across activity and distance changes
- [ ] T019 [US2] Update preference chips in `lib/ui/features/explore/views/explore_view.dart` to disable interaction only while generation is loading and retain accessible labels and 48 px touch targets
- [ ] T020 [P] [US2] Add ViewModel tests for independent preference toggling, persistence across selection changes, and preference-driven elevation recalculation in `test/ui/features/explore/view_models/explore_view_model_test.dart`

**Checkpoint**: User Story 2 is independently usable without location, network, or route generation.

## Phase 5: User Story 3 - Pedir uma sugestão de rota (P3)

**Goal**: Generate, validate, display, and retry a route suggestion with explicit loading, success, error, and timeout behavior.

**Independent test**: With demo, manual, or real location selected, request a suggestion and verify loading, success/error, validation, timeout, and retry behavior.

- [ ] T021 [P] [US3] Add repository tests for valid responses, incomplete responses, invalid metrics, empty limitations, service errors, and the 30-second timeout contract in `test/data/repositories/route_repository_test.dart`
- [ ] T022 [US3] Add an injectable `Duration timeout` to `RouteRepository` in `lib/data/repositories/route_repository.dart` and convert `TimeoutException` to the Portuguese message required by `contracts/route-repository.md`
- [ ] T023 [US3] Update `generate` in `lib/data/repositories/route_repository.dart` to preserve the existing validation of `RouteSuggestion.description`, `RouteSuggestion.waypoint`, `RouteSuggestion.distanceKm`, `RouteSuggestion.durationMinutes`, and `RouteSuggestion.limitations`
- [ ] T024 [US3] Update `generateRoute` in `lib/ui/features/explore/view_models/explore_view_model.dart` to expose loading/success/error states, block duplicate requests, and map unexpected exceptions to a user-safe Portuguese message
- [ ] T025 [US3] Make `selectActivity`, `setDistance`, and `togglePreference` in `lib/ui/features/explore/view_models/explore_view_model.dart` no-op during loading and reset a displayed suggestion to idle after any effective selection change
- [ ] T026 [US3] Update `lib/ui/features/explore/views/explore_view.dart` to disable modality, slider, presets, and preference controls while loading and to display the validated suggestion with description, waypoint, metrics, IA label, and non-validation warning
- [ ] T027 [US3] Keep the missing-location guidance in `lib/ui/features/explore/views/explore_view.dart` for real location, manual address, and demo mode before generation
- [ ] T028 [P] [US3] Add ViewModel tests for loading locks, missing location, successful suggestion, generic error, timeout error, retry, and suggestion removal in `test/ui/features/explore/view_models/explore_view_model_test.dart`
- [ ] T029 [P] [US3] Update the widget test in `test/widget_test.dart` to cover the new four-estimate Explore layout and the generation control without requiring network access

**Checkpoint**: All three user stories are independently testable; route responses are never shown partially or without limitations.

## Phase 6: Polish and Cross-Cutting Concerns

- [ ] T030 [P] Update `specs/001-tela-explorar/quickstart.md` if implementation details or test commands change
- [ ] T031 [P] Review `lib/ui/features/explore/views/explore_view.dart` for pt-BR copy, contrast, semantic labels, and minimum touch targets
- [ ] T032 Run `dart format .`, `flutter analyze`, and `flutter test` and record any environment limitation in `specs/001-tela-explorar/quickstart.md`
- [ ] T033 Review `lib/main.dart` and `lib/data/services/gemini_route_ai_service.dart` to ensure no real Gemini key is committed and document the direct-client prototype limitation before any distributed build

## Dependencies and Execution Order

### Phase Dependencies

- Phase 1 has no dependencies.
- Phase 2 depends on Phase 1 and blocks all stories.
- User Story 1 depends on Phase 2.
- User Story 2 depends on Phase 2 and can proceed after the shared ViewModel changes from US1 are available.
- User Story 3 depends on Phase 2 and the selection state from US1/US2.
- Phase 6 depends on the desired stories being complete.

### User Story Order

```text
Phase 1 → Phase 2 → US1 (P1) → US2 (P2) → US3 (P3) → Polish
```

US2 and US3 share the ExploreViewModel and are therefore best implemented sequentially, although their test preparation can be parallelized after the relevant contracts are stable.

## Parallel Execution Examples

### Phase 2

```text
T004 ActivityProfile model
T005 ExploreEstimates model refactor
T007 formatter helpers
T008 ActivityProfile tests
T009 estimate use-case tests
T010 formatter tests
```

### User Story 1

```text
T011 ViewModel/use-case wiring
T014 Explore controls and profile-driven slider
T015 Four estimate indicators
T017 ViewModel tests
```

### User Story 3

```text
T021 RouteRepository tests
T028 ViewModel generation tests
T029 Widget test updates
```

## Implementation Strategy

### MVP First

1. Complete Phase 1 and Phase 2.
2. Complete User Story 1.
3. Run the independent offline tests and validate the Explore screen manually.
4. Demo the configurable planning screen before adding preferences and generation.

### Incremental Delivery

1. Add User Story 2 without changing the route service.
2. Add User Story 3 with the demo service and repository timeout/validation.
3. Keep the Gemini call disabled unless explicitly supplied for local testing.
4. Finish with accessibility, security, formatting, analysis, and test validation.

## Notes

- Every task uses the required checklist format with a sequential ID and an exact file path.
- `[P]` marks tasks that can be performed in parallel without conflicting file dependencies.
- Tests are included because the feature plan and quickstart explicitly require domain, repository, ViewModel, formatter, and widget coverage.
