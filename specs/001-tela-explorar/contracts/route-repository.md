# Contract: RouteRepository.generate

```text
Future<RouteSuggestion> generate(RouteRequest request)
```

Construtor: `RouteRepository({required RouteAiService service, Duration timeout = const Duration(seconds: 30)})`.

## Entrada

`RouteRequest` com modalidade, distância dentro da faixa da modalidade, preferências e ponto
de partida (coordenadas ou endereço manual / modo demonstração).

## Saída

`RouteSuggestion` válido, ou lança `RouteRepositoryException` com mensagem pt-BR.

| Situação | Resultado |
|----------|-----------|
| Service responde em ≤ timeout com dados válidos | retorna a sugestão |
| Service não responde em ≤ timeout | `RouteRepositoryException('A sugestão demorou demais. Tente novamente.')` |
| Descrição ou ponto intermediário vazios | `RouteRepositoryException` (existente) |
| Distância ou duração ≤ 0 | `RouteRepositoryException` (existente) |
| Limitações vazias | `RouteRepositoryException` (existente) |
| Service lança outra exceção | propaga; o ViewModel converte em mensagem genérica |

`RouteAiService` (interface existente em `lib/data/services/route_ai_service.dart`) não muda.
