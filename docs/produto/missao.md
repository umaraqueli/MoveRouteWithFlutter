# Constituição do MoveRoute

## Missão

O MoveRoute ajuda pessoas a descobrirem percursos recreativos próximos para caminhada, corrida e bicicleta, usando localização, preferências pessoais e inteligência artificial como apoio à decisão.

## Princípios

1. **A pessoa permanece no controle.** A IA sugere; o usuário escolhe, revisa e inicia o percurso.
2. **Segurança antes da conveniência.** Nenhuma rota é apresentada como validada, segura ou adequada às condições reais das vias.
3. **Clareza em movimento.** Informações importantes devem ser legíveis rapidamente, com poucos toques e alto contraste.
4. **Privacidade por padrão.** Localização e preferências devem ser usadas apenas para a finalidade informada e nunca expostas em logs, commits ou respostas de IA sem necessidade.
5. **Transparência da IA.** O aplicativo deve indicar quando uma informação é estimada ou gerada por IA.
6. **Arquitetura sustentável.** UI, estado, regras de negócio e integrações externas permanecem separados.
7. **Evolução incremental.** Cada fase deve produzir uma parte executável e verificável do produto.

## Escopo inicial

- onboarding e permissão de localização;
- tela Explorar para escolher modalidade, distância e preferências;
- geração de sugestão de rota por IA;
- detalhes da rota com métricas e perfil altimétrico;
- abertura no Google Maps;
- lista de rotas salvas;
- execução inicial de um treino ao vivo.

## Fora do escopo inicial

- garantir segurança ou acessibilidade de qualquer via;
- navegação turn-by-turn própria;
- rede social completa;
- sincronização com Strava ou wearables;
- armazenamento de chaves de provedores de IA no aplicativo.

## Direção futura

O MoveRoute deverá evoluir de uma sugestão textual para um planejador de
percursos com contexto geográfico. Entre as capacidades futuras estão:

- usar heat maps de atividade para priorizar vias e trajetos mais utilizados;
- avaliar a disponibilidade de dados do Strava via API e de alternativas
  abertas ou licenciadas, sem depender de uma única fonte;
- ler relevo, inclinação e ganho de elevação das rotas;
- permitir que o usuário prefira terreno plano, ondulado ou elevado;
- mostrar claramente quando uma característica foi medida, estimada ou apenas
  inferida pela IA.
- oferecer um mapa completo para explorar, revisar e acompanhar os percursos;
- gravar atividades reais do usuário, com consentimento, para consulta posterior.
- permitir avaliar uma rota após o uso e transformar essa experiência em contexto para sugestões futuras.

## Critério de decisão

Quando houver conflito entre velocidade de implementação, aparência e segurança, priorizar nesta ordem: segurança e privacidade, clareza da experiência, testabilidade, manutenção e refinamento visual.
