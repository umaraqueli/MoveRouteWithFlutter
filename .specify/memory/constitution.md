<!--
Sync Impact Report
- Versão: template (sem versão) → 1.0.0 (adoção inicial)
- Princípios definidos:
  I. A pessoa permanece no controle
  II. Segurança antes da conveniência
  III. Clareza em movimento
  IV. Privacidade por padrão
  V. Transparência da IA
  VI. Arquitetura sustentável
  VII. Evolução incremental
- Seções adicionadas: Missão e Escopo; Restrições Técnicas e de Segurança;
  Fluxo de Desenvolvimento e Qualidade; Governança
- Seções removidas: nenhuma
- Fontes: docs/produto/missao.md, docs/produto/tecnologia.md,
  .codex/skills/move-route-flutter/SKILL.md
- Templates: nenhum alterado (lidos em tempo de execução)
- TODOs: nenhum
-->

# Constituição do MoveRoute

## Core Principles

### I. A pessoa permanece no controle

A IA sugere; o usuário escolhe, revisa e inicia o percurso. Nenhuma ação (abrir mapa, iniciar
atividade, salvar ou compartilhar rota) DEVE acontecer sem um comando explícito do usuário.

### II. Segurança antes da conveniência

Nenhuma rota DEVE ser apresentada como validada, segura ou adequada às condições reais das vias.
Toda rota gerada DEVE exibir aviso de que é uma sugestão que exige avaliação local. Avaliações de
usuários NÃO DEVEM ser tratadas como garantia de segurança.

### III. Clareza em movimento

Informações importantes DEVEM ser legíveis rapidamente, com poucos toques e alto contraste.
Alvos de toque DEVEM ter no mínimo 48 px. Textos visíveis ao usuário DEVEM estar em pt-BR.

### IV. Privacidade por padrão

Localização e preferências DEVEM ser usadas apenas para a finalidade informada. Coordenadas
precisas, tokens, chaves e dados pessoais NÃO DEVEM aparecer em logs, commits ou prompts de IA
sem necessidade. Envio de localização a terceiros exige finalidade, consentimento e
configuração documentados. O usuário DEVE poder excluir seus dados de atividades e avaliações.
Compartilhamentos NÃO DEVEM expor o percurso completo ou a localização precisa por padrão.

### V. Transparência da IA

O app DEVE indicar quando uma informação é medida, estimada ou inferida pela IA. Respostas de
IA DEVEM ser estruturadas (descrição, ponto intermediário, distância estimada, duração estimada,
observações e limitações) e validadas antes de virar modelo de domínio. Respostas incompletas
ou fora do formato DEVEM gerar erro tratável, nunca uma rota parcialmente interpretada.

### VI. Arquitetura sustentável

UI, estado, regras de negócio e integrações externas permanecem separados, na estrutura
`lib/data` (models, repositories, services), `lib/domain` (models, use_cases) e
`lib/ui` (core, features/[feature]/view_models e views):

- Views: só layout e interação visual; NÃO DEVEM buscar dados nem chamar Services.
- ViewModels: `ChangeNotifier`, dependências injetadas pelo construtor, comandos explícitos.
- Services: stateless; encapsulam APIs, plugins, localização, mapas e armazenamento.
- Repositories: fonte única de dados para os ViewModels; convertem para modelos de domínio.
- Use Cases: apenas para regras complexas ou reutilizadas.

Provedores externos (IA, mapas, heat map, relevo) DEVEM ficar atrás de abstrações próprias,
sem acoplar o domínio a um fornecedor.

### VII. Evolução incremental

Cada fase DEVE produzir uma parte executável e verificável do produto. Dependências entram no
`pubspec.yaml` apenas na fase que precisa delas. Uma fase só avança quando a anterior está
executável ou tem pendência explicitamente registrada.

## Missão, Escopo e Restrições Técnicas

**Missão:** ajudar pessoas a descobrirem percursos recreativos próximos para caminhada, corrida
e bicicleta, usando localização, preferências pessoais e IA como apoio à decisão.

**Escopo inicial:** onboarding e permissão de localização; tela Explorar (modalidade, distância,
preferências); geração de sugestão de rota por IA; detalhes da rota com métricas e perfil
altimétrico; abertura no Google Maps; rotas salvas; execução inicial de treino ao vivo.

**Fora do escopo inicial:** garantir segurança ou acessibilidade de vias; navegação
turn-by-turn própria; rede social completa; sincronização com Strava ou wearables;
armazenamento de chaves de provedores de IA no aplicativo.

**Restrições técnicas:**

- Flutter/Dart conforme `pubspec.yaml`; alvos Android, iOS e Web; Material 3 customizado.
- Dependências preferenciais: `provider`, `dio` (cliente central), `geolocator`,
  `url_launcher`.
- IA real somente via backend seguro (Firebase Cloud Functions ou Cloud Run) com a chave em
  Secret Manager. O app NÃO DEVE conter chaves privadas; até lá, usar Service simulado local.
- Nenhuma fonte geográfica (heat map, relevo, tiles) é assumida como disponível antes de validar
  API, licença, cobertura, limites, custo e privacidade. O domínio DEVE funcionar com ausência
  ou baixa qualidade desses dados.
- Arquivos gerados NÃO DEVEM ser editados manualmente.

## Fluxo de Desenvolvimento e Qualidade

- Cada fase de `docs/produto/roteiro.md` vira uma feature do Spec Kit, começando por
  `/speckit-specify`, seguida de `clarify`, `plan`, `tasks`, `analyze` e `implement`.
- O guia de implementação é `.codex/skills/move-route-flutter/SKILL.md`; em caso de conflito,
  esta constituição prevalece.
- Repositories, Use Cases e ViewModels DEVEM ter testes unitários; integrações externas DEVEM
  ser testáveis por substituição do Service.
- Todo incremento relevante DEVE passar por `dart format .`, `flutter analyze` e `flutter test`.
  Se alguma verificação não puder ser executada, registrar o comando e o motivo.
- Critério de decisão em conflitos: segurança e privacidade > clareza da experiência >
  testabilidade > manutenção > refinamento visual.

## Governance

Esta constituição prevalece sobre outras práticas do projeto. Todo `plan.md` DEVE passar pelo
Constitution Check e justificar explicitamente qualquer exceção.

Emendas são feitas via `/speckit-constitution`, com Sync Impact Report e versionamento semântico:
MAJOR para remoção ou redefinição incompatível de princípios; MINOR para princípio ou seção
nova ou orientação materialmente ampliada; PATCH para esclarecimentos e redação.

Referências: missão e tecnologia detalhadas em `docs/produto/`, backlog de fases em
`docs/produto/roteiro.md`.

**Version**: 1.0.0 | **Ratified**: 2026-11-28 | **Last Amended**: 2026-11-28
