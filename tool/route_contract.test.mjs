// node --test tool/*.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';

import { RouteRequestError, parseRouteRequest, validateRoute } from './route_contract.mjs';

const request = { activity: 'corrida', distanceKm: 5, preferences: [], latitude: null, longitude: null, manualAddress: 'X' };

const goodRoute = (overrides = {}) => ({
  routeType: 'ida_e_volta',
  description: 'Saia da praça, siga até o mirante do parque e volte pelo mesmo caminho.',
  waypoint: 'Mirante do Parque, Cidade',
  waypointDistanceKm: 2.5,
  distanceKm: 5,
  durationMinutes: 33,
  notes: ['Ritmo considerado: 9 km/h.'],
  limitations: ['O percurso é uma sugestão e não foi validado quanto à segurança.'],
  ...overrides,
});

const errorsOf = (overrides) => validateRoute(goodRoute(overrides), request).errors;

test('entrada: valida distância e localização', () => {
  assert.throws(() => parseRouteRequest({ distanceKm: 0, manualAddress: 'X' }), RouteRequestError);
  assert.throws(() => parseRouteRequest({ distanceKm: 5 }), /latitude\/longitude ou manualAddress/);
  const parsed = parseRouteRequest({ distanceKm: '5', activity: 'voo', preferences: ['parques', 'xyz'], manualAddress: ' X ' });
  assert.deepEqual(parsed, { ...request, preferences: ['parques'] });
});

test('rota correta passa', () => {
  assert.deepEqual(errorsOf({}), []);
});

test('o erro dos 5 km: retorno a 5 km e total de 10 km', () => {
  const errors = errorsOf({ waypointDistanceKm: 5, distanceKm: 10, durationMinutes: 67 });
  assert.ok(errors.some((error) => error.includes('longe do total pedido')));
  assert.ok(errors.some((error) => error.includes('deve ficar a cerca de 2.5 km')));
});

test('campos obrigatórios e valores inválidos', () => {
  assert.ok(errorsOf({ description: '' }).some((error) => error.includes('description')));
  assert.ok(errorsOf({ waypoint: ' ' }).some((error) => error.includes('waypoint')));
  assert.ok(errorsOf({ routeType: 'circuito' }).some((error) => error.includes('routeType')));
  assert.ok(errorsOf({ durationMinutes: 0 }).some((error) => error.includes('durationMinutes')));
  assert.ok(errorsOf({ distanceKm: -1 }).some((error) => error.includes('maior que zero')));
});

test('limitações vazias são recusadas (não preenche aviso padrão)', () => {
  assert.ok(errorsOf({ limitations: [] }).some((error) => error.includes('limitations')));
});

test('duração incoerente com a velocidade', () => {
  assert.ok(errorsOf({ durationMinutes: 90 }).some((error) => error.includes('não bate')));
});

test('frases proibidas, exceto quando negadas', () => {
  assert.ok(errorsOf({ description: 'Uma rota segura pela orla.' }).some((error) => error.includes('segura ou validada')));
  assert.ok(errorsOf({ notes: ['Trajeto 100% seguro.'] }).length > 0);
  assert.ok(errorsOf({ notes: ['Percurso sem riscos.'] }).length > 0);
  assert.deepEqual(errorsOf({ notes: ['Esta não é uma rota segura garantida; avalie no local.'] }), []);
});

test('sem links ou markdown', () => {
  assert.ok(errorsOf({ description: 'Veja https://exemplo.com' }).some((error) => error.includes('link')));
  assert.ok(errorsOf({ notes: ['**Atenção** ao trânsito'] }).some((error) => error.includes('markdown')));
});
