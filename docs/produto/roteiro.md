# Constituição do MoveRoute — Roteiro

As fases são pequenas, sequenciais e verificáveis. Uma fase só deve avançar quando a anterior estiver executável ou tiver uma pendência explicitamente registrada.

## Fase 0 — Preparação

- [ ] Confirmar o projeto Flutter e o README.
- [ ] Confirmar a skill local de desenvolvimento.
- [ ] Adicionar dependências somente quando cada fase precisar delas.
- [ ] Criar o tema base e tokens de cor do Stitch.
- [ ] Substituir a tela de contador pelo shell inicial do MoveRoute.

**Verificação:** app abre sem a tela de exemplo e `flutter analyze` passa.

## Fase 1 — Shell e onboarding

- [ ] Criar navegação inferior: Explorar, Minhas Rotas, Atividades e Perfil.
- [ ] Implementar a tela de onboarding da localização.
- [ ] Criar Service de localização com estados de permissão, sucesso e erro.
- [ ] Permitir endereço manual ou modo demo sem fingir que é GPS real.

**Verificação:** testar permissão concedida, negada e indisponível.

## Fase 2 — Explorar

- [ ] Implementar seleção de caminhada, corrida e bicicleta.
- [ ] Implementar distância por slider e presets.
- [ ] Implementar preferências de trajeto.
- [ ] Calcular estimativas locais de tempo, ritmo, ganho e calorias.
- [ ] Criar ViewModel testável para o estado da tela.

**Verificação:** alterar modalidade e distância atualiza todos os indicadores sem lógica na View.

## Fase 3 — Contrato e integração de IA

- [ ] Definir modelos de domínio para solicitação e resposta de rota.
- [ ] Definir contrato estruturado do Service de IA.
- [ ] Criar Repository de geração de rota.
- [ ] Manter um Service simulado local enquanto a integração de produção não for necessária.
- [ ] Planejar backend Firebase (Cloud Functions ou Cloud Run) para intermediar a OpenAI Responses API sem expor chave no aplicativo.
- [ ] Validar coordenadas, distância, descrição e limitações da resposta.
- [ ] Implementar estados de carregamento, sucesso e falha.

**Verificação:** testes cobrem resposta válida, resposta incompleta, timeout e erro de autenticação.

## Fase 4 — Detalhes da rota

- [ ] Criar tela de detalhes conforme o Stitch.
- [ ] Exibir métricas, ponto de retorno, perfil altimétrico e aviso de segurança.
- [ ] Criar Service para montar e abrir a URL do Google Maps.
- [ ] Implementar favoritar e regenerar rota.

**Verificação:** nenhuma ação de mapa fica diretamente na View e a URL é testada com dados codificados.

## Fase 5 — Minhas rotas

- [ ] Definir armazenamento local.
- [ ] Criar Repository de rotas salvas.
- [ ] Implementar lista, busca e filtros por modalidade.
- [ ] Permitir abrir detalhes e remover favoritos.
- [ ] Avaliar compartilhamento de uma rota por link, imagem ou texto resumido, sempre como sugestão e sem expor localização precisa por padrão.

**Verificação:** rotas persistem após reiniciar o app e estados vazio/erro são tratados.

## Fase 6 — Live Workout

- [ ] Criar sessão de atividade e seus estados.
- [ ] Exibir tempo, distância, ritmo e localização durante a sessão.
- [ ] Implementar iniciar, pausar, continuar e finalizar.
- [ ] Persistir resumo da atividade.

**Verificação:** transições de estado e interrupção do app têm testes unitários.

## Fase 7 — Refinamento e lançamento

- [ ] Incorporar fontes, ícones e assets licenciados.
- [ ] Revisar acessibilidade, tamanhos de toque e contraste.
- [ ] Testar Android, iOS e Web nos fluxos principais.
- [ ] Revisar privacidade, permissões, logs e configuração de produção.
- [ ] Gerar build de homologação.

**Verificação:** `dart format .`, `flutter analyze`, `flutter test` e smoke test manual documentado.

## Fase 8 — Contexto geográfico avançado

- [ ] Pesquisar fontes de heat map, incluindo Strava e alternativas abertas ou licenciadas.
- [ ] Registrar cobertura, licença, custos, limites e requisitos de autenticação de cada fonte.
- [ ] Criar abstração de `ActivityHeatmapService` sem acoplar o domínio a um provedor.
- [ ] Definir modelo de elevação por pontos e métricas de ganho acumulado.
- [ ] Integrar uma fonte de relevo e tratar ausência, baixa precisão e falhas parciais.

**Verificação:** uma rota pode ser analisada mesmo quando heat map ou relevo não estiver disponível.

## Fase 9 — Preferências de terreno

- [ ] Adicionar preferência de terreno: indiferente, plano, ondulado ou elevado.
- [ ] Permitir combinar terreno com modalidade, distância e preferências de trajeto.
- [ ] Calcular e exibir inclinação máxima, ganho acumulado e classificação do percurso.
- [ ] Validar se a rota retornada atende à preferência antes de apresentá-la como sugestão.
- [ ] Explicar ao usuário quando o terreno foi estimado ou quando os dados são insuficientes.

**Verificação:** testes cobrem rotas planas, onduladas, elevadas e respostas sem dados topográficos.

## Fase 10 — Mapa completo

- [ ] Escolher e documentar o provedor de mapas, tiles, geocodificação e limites de uso.
- [ ] Criar `MapService` e modelos de câmera, marcadores, polilinhas e waypoints.
- [ ] Exibir origem, ponto de retorno, rota sugerida e posição atual.
- [ ] Adicionar zoom, centralização e revisão do percurso antes de iniciar.
- [ ] Preparar fallback para indisponibilidade de mapa e, se viável, cache offline.

**Verificação:** o mapa não contém lógica de negócio e a rota pode ser revisada sem iniciar uma atividade.

## Fase 11 — Gravação de atividades

- [ ] Definir modelo de atividade, pontos GPS e estados da sessão.
- [ ] Criar `ActivityTrackingService` com permissões e atualizações por plataforma.
- [ ] Implementar iniciar, pausar, retomar, finalizar e descartar.
- [ ] Calcular distância, duração em movimento, ritmo/velocidade e elevação.
- [ ] Persistir o percurso e o resumo localmente.
- [ ] Exibir a atividade no mapa durante a gravação e no histórico depois de finalizada.
- [ ] Implementar exclusão dos dados e explicar o uso da localização.
- [ ] Avaliar compartilhamento opcional após finalizar uma atividade, gerando um card/imagem com resumo (modalidade, distância, duração e ritmo) para Instagram Stories e outros apps, com controle explícito dos dados incluídos e sem compartilhamento automático do percurso completo.

**Verificação:** testes cobrem perda de sinal, pontos imprecisos, pausa, retomada e encerramento inesperado.

## Fase 12 — Avaliação e aprendizagem de rotas

- [ ] Definir o modelo de avaliação vinculado a uma rota e, quando existir, a uma atividade.
- [ ] Criar formulário curto com nota e critérios de terreno, iluminação, conforto e aderência ao planejado.
- [ ] Permitir observação livre sem exigir dados sensíveis ou localização exata.
- [ ] Exibir avaliações no histórico e permitir editar ou excluir.
- [ ] Definir critérios mínimos antes de usar avaliações agregadas em novas sugestões.
- [ ] Informar quando uma recomendação usa experiência de usuários, dados medidos ou inferência da IA.
- [ ] Avaliar compartilhamento de avaliações ou relatos de experiência, sem publicar dados pessoais ou coordenadas precisas.

**Verificação:** avaliação não é tratada como garantia de segurança e a exclusão remove os dados associados.

## TODO próximo — Integração com Strava e evolução de desempenho

Objetivo: permitir que a pessoa conecte voluntariamente sua conta Strava, importe atividades
autorizadas e acompanhe a evolução de tempo e ritmo. A assinatura Premium pode melhorar a
experiência da pessoa no Strava, mas não substitui a validação de acesso à API, OAuth, escopos,
limites, termos e aprovação do aplicativo.

- [ ] Confirmar no Strava Developer Portal a disponibilidade da API para o aplicativo, requisitos de OAuth, escopos, limites de requisição, termos e necessidade de aprovação/revisão.
- [ ] Definir `StravaService` e `StravaRepository` sem acoplar o domínio aos modelos externos do Strava.
- [ ] Implementar conexão OAuth com consentimento explícito, escopo mínimo de leitura e armazenamento seguro de tokens fora do Flutter Web.
- [ ] Definir modelo de atividade importada com modalidade, data, distância, duração em movimento, ritmo/velocidade, elevação e identificador externo.
- [ ] Implementar sincronização incremental, paginação, deduplicação, estados de carregamento/erro e tratamento de rate limit.
- [ ] Permitir atualizar, desconectar a conta e excluir os dados importados do Strava no MoveRoute.
- [ ] Criar tela de Atividades com lista, filtros por modalidade/período e estados vazio, carregando, erro e sucesso.
- [ ] Criar gráficos de evolução de tempo e pace/velocidade por período, distinguindo dados importados do Strava de estimativas e inferências da IA.
- [ ] Definir agregações para semana, mês e período personalizado, tratando ausência de atividades e modalidades incompatíveis.
- [ ] Adicionar testes de contrato do Service, Repository, sincronização, deduplicação, conversão de métricas e ViewModel dos gráficos.
- [ ] Documentar privacidade, retenção, revogação de acesso e ausência de compartilhamento automático das atividades.

**Verificação:** uma conta conectada importa atividades sem duplicação, a pessoa consegue revogar e excluir os dados, e os gráficos mostram evolução de tempo e ritmo com origem e unidade claramente identificadas.

## TODO futuro — Rotas pré-construídas com dados abertos (registrado em 2026-11-28)

Ideia: a IA deixa de inventar o percurso e passa a escolher e descrever opções já calculadas
com dados medidos. Relaciona-se às Fases 3, 8, 9 e 10.

- [ ] Avaliar o OpenRouteService (modo ida e volta, chave gratuita) e o GraphHopper como
  geradores de circuitos com distância real, subida/descida, inclinação, piso e tipo de via.
- [ ] Gerar 3–5 candidatos por pedido (variando o `seed`) no backend seguro da Fase 3.
- [ ] Usar a Overpass API (OpenStreetMap) para medir a proporção de parques (`leisure=park`),
  iluminação (`lit=yes`) e vias principais em cada candidato.
- [ ] Pontuar e filtrar os candidatos em código conforme modalidade, distância, preferências e
  terreno; enviar à IA só um resumo dos 2–3 melhores, sem coordenadas precisas.
- [ ] A IA escolhe e redige descrição, observações e limitações; métricas exibidas como
  "medido" e texto como "gerado por IA".
- [ ] Abrir no Google Maps por link (gratuito) com origem e até ~9 pontos amostrados do traçado.
- [ ] Ampliar `RouteSuggestion` com traçado (coordenadas) e métricas medidas.
- [ ] Exibir a atribuição "© OpenStreetMap contributors" (licença ODbL).
- [ ] Tratar ausência de dado do OSM (ex.: `lit` incompleto) como "sem informação".
- [ ] Conferir cotas e termos atuais do OpenRouteService e das APIs do Google antes de adotar.

**Verificação:** distância e relevo exibidos vêm de cálculo medido, não da IA; o fluxo funciona
com dados parciais do OSM.
