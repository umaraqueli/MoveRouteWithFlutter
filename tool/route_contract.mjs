// Contrato das rotas do MoveRoute: o que o app envia (entrada), o formato que a IA
// devolve (saída) e a validação local da resposta. Usado pelo gateway
// (dev_gateway.mjs) e pelo PromptBuilder (route_prompt_builder.mjs).

export const ACTIVITIES = ['caminhada', 'corrida', 'bicicleta'];
export const PREFERENCES = ['parques', 'poucoTransito', 'iluminado', 'circuito'];

/** Velocidades médias usadas no app (ExploreViewModel.estimates), em km/h. */
export const SPEED_KMH = { caminhada: 5, corrida: 9, bicicleta: 18 };

/** Único tipo de rota por enquanto: sai do ponto de partida, vai ao retorno e volta. */
export const ROUTE_TYPE = 'ida_e_volta';

/** Tolerâncias da validação local (fração do valor esperado). */
export const TOLERANCE = { distance: 0.2, waypoint: 0.25, duration: 0.3 };

/** Saída: formato obrigatório da resposta da IA (--output-schema). */
export const ROUTE_SCHEMA = {
  type: 'object',
  additionalProperties: false,
  required: [
    'routeType',
    'description',
    'waypoint',
    'waypointDistanceKm',
    'distanceKm',
    'durationMinutes',
    'notes',
    'limitations',
  ],
  properties: {
    routeType: { type: 'string', enum: [ROUTE_TYPE] },
    description: { type: 'string' },
    waypoint: { type: 'string' },
    waypointDistanceKm: { type: 'number' },
    distanceKm: { type: 'number' },
    durationMinutes: { type: 'integer' },
    notes: { type: 'array', items: { type: 'string' } },
    limitations: { type: 'array', items: { type: 'string' } },
  },
};

export class RouteRequestError extends Error {}

/** Entrada: valida e normaliza o que o app envia (GatewayRouteAiService). */
export function parseRouteRequest(payload) {
  const distanceKm = Number(payload?.distanceKm);
  if (!Number.isFinite(distanceKm) || distanceKm <= 0 || distanceKm > 300) {
    throw new RouteRequestError('distanceKm deve ser maior que zero e no máximo 300.');
  }
  const activity = ACTIVITIES.includes(payload.activity) ? payload.activity : 'corrida';
  const preferences = Array.isArray(payload.preferences)
    ? payload.preferences.filter((item) => PREFERENCES.includes(item))
    : [];
  const latitude = Number(payload.latitude);
  const longitude = Number(payload.longitude);
  const hasCoordinates =
    payload.latitude != null && payload.longitude != null &&
    Number.isFinite(latitude) && Math.abs(latitude) <= 90 &&
    Number.isFinite(longitude) && Math.abs(longitude) <= 180;
  const manualAddress =
    typeof payload.manualAddress === 'string' ? payload.manualAddress.trim().slice(0, 200) : '';
  if (!hasCoordinates && !manualAddress) {
    throw new RouteRequestError('Informe latitude/longitude ou manualAddress.');
  }
  return {
    activity,
    distanceKm,
    preferences,
    latitude: hasCoordinates ? latitude : null,
    longitude: hasCoordinates ? longitude : null,
    manualAddress: manualAddress || null,
  };
}

/**
 * Frases que apresentam a rota como segura ou validada (constituição II).
 * Ignoradas quando negadas logo antes ("não é uma rota segura", "não foi validado").
 */
const FORBIDDEN_PHRASES = [
  /\b(rota|percurso|trajeto|caminho|trecho)s? (é |são |bem |muito )?(segur[oa]s?|validad[oa]s?|garantid[oa]s?)\b/gi,
  /\b(100%|totalmente|completamente|perfeitamente) segur[oa]\b/gi,
  /\bsem (nenhum )?riscos?\b/gi,
  /\bvalidad[oa] (para|quanto à) segurança\b/gi,
];
const NEGATION = /\b(não|nao|nem|sem)\b[^.;!?]{0,25}$/i;
const URL_OR_MARKDOWN = /https?:\/\/|www\.|\]\(|\*\*|^#+ /im;

function forbiddenPhrase(text) {
  for (const pattern of FORBIDDEN_PHRASES) {
    for (const match of text.matchAll(pattern)) {
      const before = text.slice(Math.max(0, match.index - 30), match.index);
      if (!NEGATION.test(before)) return match[0];
    }
  }
  return null;
}

const withinTolerance = (value, expected, tolerance) =>
  Math.abs(value - expected) <= expected * tolerance;

const km = (value) => `${Math.round(value * 10) / 10} km`;

/**
 * Validação local da resposta, sem chamar a IA de novo.
 * Devolve { route, errors }: route normalizada e a lista de problemas (vazia = aprovada).
 */
export function validateRoute(data, request) {
  const errors = [];
  const text = (value) => (typeof value === 'string' ? value.trim() : '');
  const texts = (value) =>
    Array.isArray(value) ? value.filter((item) => typeof item === 'string' && item.trim()).map((item) => item.trim()) : [];

  const route = {
    routeType: text(data?.routeType),
    description: text(data?.description),
    waypoint: text(data?.waypoint),
    waypointDistanceKm: Number(data?.waypointDistanceKm),
    distanceKm: Number(data?.distanceKm),
    durationMinutes: Number(data?.durationMinutes),
    notes: texts(data?.notes),
    limitations: texts(data?.limitations),
  };

  // Campos obrigatórios e valores válidos
  if (route.routeType !== ROUTE_TYPE) errors.push(`routeType deve ser "${ROUTE_TYPE}".`);
  if (!route.description) errors.push('description está vazia.');
  if (!route.waypoint) errors.push('waypoint (ponto de retorno) está vazio.');
  if (!(route.distanceKm > 0)) errors.push('distanceKm deve ser maior que zero.');
  if (!(route.waypointDistanceKm > 0)) errors.push('waypointDistanceKm deve ser maior que zero.');
  if (!Number.isInteger(route.durationMinutes) || route.durationMinutes <= 0) {
    errors.push('durationMinutes deve ser um inteiro maior que zero.');
  }
  if (route.limitations.length === 0) errors.push('limitations não pode ficar vazia (constituição II).');

  // Coerência das distâncias com o pedido
  const requested = request.distanceKm;
  if (route.distanceKm > 0 && !withinTolerance(route.distanceKm, requested, TOLERANCE.distance)) {
    errors.push(`distanceKm (${km(route.distanceKm)}) está longe do total pedido (${km(requested)}).`);
  }
  if (route.waypointDistanceKm > 0 && !withinTolerance(route.waypointDistanceKm, requested / 2, TOLERANCE.waypoint)) {
    errors.push(
      `O retorno está a ${km(route.waypointDistanceKm)} do início; numa rota de ida e volta de ${km(requested)} ele deve ficar a cerca de ${km(requested / 2)}.`,
    );
  }

  // Duração coerente com a velocidade da atividade
  const speed = SPEED_KMH[request.activity] ?? SPEED_KMH.corrida;
  if (route.distanceKm > 0 && route.durationMinutes > 0) {
    const expected = (route.distanceKm / speed) * 60;
    if (!withinTolerance(route.durationMinutes, expected, TOLERANCE.duration)) {
      errors.push(`durationMinutes (${route.durationMinutes}) não bate com ${km(route.distanceKm)} a ${speed} km/h (~${Math.round(expected)} min).`);
    }
  }

  // Segurança e formato do texto (limitations pode falar em segurança, desde que negando)
  for (const [field, value] of [['description', route.description], ['waypoint', route.waypoint], ['notes', route.notes.join(' ')]]) {
    const phrase = forbiddenPhrase(value);
    if (phrase) errors.push(`${field} apresenta a rota como segura ou validada ("${phrase}").`);
  }
  const allText = [route.description, route.waypoint, ...route.notes, ...route.limitations].join('\n');
  if (URL_OR_MARKDOWN.test(allText)) errors.push('O texto tem link ou markdown; use texto simples.');

  return { route, errors };
}
