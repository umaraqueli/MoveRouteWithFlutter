// node --test tool/*.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';

import { ROUTE_SCHEMA } from './route_contract.mjs';
import { buildRoutePrompt, promptData } from './route_prompt_builder.mjs';

const request = (overrides = {}) => ({
  activity: 'corrida',
  distanceKm: 5,
  preferences: ['parques'],
  latitude: null,
  longitude: null,
  manualAddress: 'Parque Barigui, Curitiba',
  ...overrides,
});

test('retorno na metade da distância total', () => {
  assert.equal(promptData(request()).retornoKm, 2.5);
  assert.equal(promptData(request({ distanceKm: 7 })).retornoKm, 3.5);
  const prompt = buildRoutePrompt(request());
  assert.match(prompt, /distância TOTAL/);
  assert.match(prompt, /cerca de 2\.5 km do início/);
});

test('coordenadas arredondadas para ~100 m (constituição IV)', () => {
  const data = promptData(request({ latitude: -25.428412, longitude: -49.273356, manualAddress: null }));
  assert.equal(data.origem, 'coordenadas aproximadas -25.428, -49.273');
  assert.doesNotMatch(buildRoutePrompt(request({ latitude: -25.428412, longitude: -49.273356 })), /25\.428412/);
});

test('seções das técnicas de prompt', () => {
  const prompt = buildRoutePrompt(request());
  for (const section of ['## PAPEL', '## REGRAS', '## VALIDAÇÕES INTERNAS', '## EXEMPLOS', '## DADOS']) {
    assert.ok(prompt.includes(section), `falta ${section}`);
  }
});

test('exemplos few-shot seguem o schema e a conta de ida e volta', () => {
  const prompt = buildRoutePrompt(request());
  const outputs = [...prompt.matchAll(/^Saída: (.+)$/gm)].map((match) => JSON.parse(match[1]));
  const inputs = [...prompt.matchAll(/^Entrada: (.+)$/gm)].map((match) => JSON.parse(match[1]));
  assert.equal(outputs.length, 2);
  outputs.forEach((output, index) => {
    assert.deepEqual(Object.keys(output).sort(), [...ROUTE_SCHEMA.required].sort());
    assert.equal(output.routeType, 'ida_e_volta');
    assert.equal(output.distanceKm, inputs[index].distanceKm);
    assert.equal(output.waypointDistanceKm, inputs[index].retornoKm);
    assert.equal(output.waypointDistanceKm * 2, output.distanceKm);
  });
});

test('velocidade da atividade igual à do app', () => {
  assert.match(buildRoutePrompt(request({ activity: 'bicicleta' })), /÷ 18 km\/h/);
  assert.match(buildRoutePrompt(request({ activity: 'caminhada' })), /÷ 5 km\/h/);
});

test('não pede o raciocínio, só o JSON final', () => {
  const prompt = buildRoutePrompt(request());
  assert.doesNotMatch(prompt, /COMO PENSAR|Chain of Thought|passo a passo/i);
  assert.match(prompt, /retorne somente o JSON final/);
});

test('exemplos few-shot passam na validação local', async () => {
  const { validateRoute } = await import('./route_contract.mjs');
  const prompt = buildRoutePrompt(request());
  const inputs = [...prompt.matchAll(/^Entrada: (.+)$/gm)].map((match) => JSON.parse(match[1]));
  const outputs = [...prompt.matchAll(/^Saída: (.+)$/gm)].map((match) => JSON.parse(match[1]));
  outputs.forEach((output, index) => {
    assert.deepEqual(validateRoute(output, inputs[index]).errors, []);
  });
});

test('seção CORREÇÃO só na regeneração', () => {
  assert.doesNotMatch(buildRoutePrompt(request()), /## CORREÇÃO/);
  const retry = buildRoutePrompt(request(), { previousErrors: ['O retorno está a 5 km do início.'] });
  assert.match(retry, /## CORREÇÃO[\s\S]*- O retorno está a 5 km do início\./);
});
