# CLAUDE.md — MoveRoute (Flutter)

App Flutter que sugere percursos próximos para caminhada, corrida e bicicleta. Visão geral em `README.md`.

## Fontes de verdade
- **Constituição:** `.specify/memory/constitution.md` — princípios inegociáveis (segurança, privacidade, IA transparente, arquitetura em camadas).
- **Guia de implementação:** `.codex/skills/move-route-flutter/SKILL.md` (MVVM + Repository + Services stateless).
- **Produto:** `docs/produto/missao.md`, `docs/produto/tecnologia.md` e `docs/produto/roteiro.md` (backlog em fases).

## Fluxo Spec Kit
Toda fase/feature nova começa por especificação, nunca direto no código:

1. `/speckit-specify <descrição da fase>` → cria `specs/NNN-nome/spec.md`
2. `/speckit-clarify` → resolve ambiguidades
3. `/speckit-plan <stack/decisões técnicas>` → `plan.md`, `data-model.md`, `contracts/`
4. `/speckit-tasks` → `tasks.md`
5. `/speckit-analyze` → consistência spec × plan × tasks × constituição
6. `/speckit-implement`

Alterações na constituição só via `/speckit-constitution`.

## Verificação
```bash
dart format .
flutter analyze
flutter test
```

## Regras
- Commits são feitos pela usuária; não commitar nem dar push.
- Nenhuma chave de IA/token no app ou em arquivos versionados.
- Textos de UI em pt-BR; código em inglês.
