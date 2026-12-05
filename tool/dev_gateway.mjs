#!/usr/bin/env node

// Gateway local de desenvolvimento do MoveRoute.
// Contrato (entrada, saída e validação local): route_contract.mjs.
// Prompt: route_prompt_builder.mjs.
//
// Fluxo: gerar rota → validação local → se recusada, gerar de novo uma vez com
// os motivos no prompt → se recusada de novo, erro (nunca rota parcial).
//
// Modo "codex" (padrão): gera a rota com o Codex CLI da máquina, usando o login
// do ChatGPT (`codex login`), sem chave de API. Modo "stub": resposta fixa.
// Só para desenvolvimento: consome a cota da assinatura de quem roda.

import http from 'node:http';
import { spawn } from 'node:child_process';
import { mkdtemp, readFile, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

import { ROUTE_SCHEMA, ROUTE_TYPE, RouteRequestError, parseRouteRequest, validateRoute } from './route_contract.mjs';
import { buildRoutePrompt } from './route_prompt_builder.mjs';

const port = Number(process.env.ROUTE_GATEWAY_PORT || 8788);
const host = process.env.ROUTE_GATEWAY_HOST || '127.0.0.1';
const mode = (process.env.ROUTE_GATEWAY_MODE || 'codex').toLowerCase();
const codexBin = process.env.CODEX_BIN || 'codex';
const codexModel = process.env.CODEX_MODEL || '';
const codexEffort = process.env.CODEX_EFFORT || 'low';
const codexTimeoutMs = Number(process.env.CODEX_TIMEOUT_MS || 120_000);
const maxConcurrent = Number(process.env.CODEX_MAX_CONCURRENT || 2);
const maxAttempts = 2; // uma geração + uma regeneração

class HttpError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

let running = 0;

function sendJson(response, status, body) {
  if (response.headersSent || response.destroyed) return;
  response.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization',
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  });
  response.end(status === 204 ? undefined : JSON.stringify(body));
}

function readBody(request) {
  return new Promise((resolve, reject) => {
    let raw = '';
    request.on('data', (chunk) => {
      raw += chunk;
      if (raw.length > 32_000) {
        reject(new HttpError(413, 'Payload muito grande.'));
        request.destroy();
      }
    });
    request.on('end', () => {
      try {
        resolve(raw ? JSON.parse(raw) : {});
      } catch (_) {
        reject(new HttpError(400, 'JSON inválido.'));
      }
    });
    request.on('error', reject);
  });
}

function stubRoute(input) {
  const { distanceKm, activity } = input;
  const location = input.manualAddress || 'ponto de partida informado';
  const speedKmh = { caminhada: 5, corrida: 9, bicicleta: 18 }[activity] || 9;
  const duration = Math.max(1, Math.round((distanceKm / speedKmh) * 60));
  return {
    routeType: ROUTE_TYPE,
    description: `Circuito de ${activity} de ida e volta próximo a ${location}.`,
    waypoint: `Ponto de retorno estimado a ${(distanceKm / 2).toFixed(1)} km`,
    waypointDistanceKm: distanceKm / 2,
    distanceKm,
    durationMinutes: duration,
    notes: ['Resposta simulada do gateway local de desenvolvimento', 'Percurso de ida e volta'],
    limitations: ['Não validado para segurança ou condições reais das vias.'],
  };
}

function runCodex(prompt, cwd, schemaFile, outputFile, signal) {
  const args = [
    'exec',
    '--skip-git-repo-check',
    '--ephemeral',
    '--ignore-user-config',
    '--sandbox', 'read-only',
    '--color', 'never',
    '-c', `model_reasoning_effort="${codexEffort}"`,
    '--output-schema', schemaFile,
    '-o', outputFile,
  ];
  if (codexModel) args.push('-m', codexModel);
  args.push('-'); // prompt pelo stdin

  return new Promise((resolve, reject) => {
    const child = spawn(codexBin, args, { cwd, stdio: ['pipe', 'pipe', 'pipe'] });
    let stderr = '';
    let settled = false;
    const finish = (fn, value) => {
      if (settled) return;
      settled = true;
      clearTimeout(timer);
      signal.removeEventListener('abort', onAbort);
      fn(value);
    };
    const onAbort = () => {
      child.kill('SIGTERM');
      finish(reject, new HttpError(499, 'Cliente desconectou.'));
    };
    const timer = setTimeout(() => {
      child.kill('SIGTERM');
      finish(reject, new HttpError(504, `O Codex não respondeu em ${codexTimeoutMs / 1000}s.`));
    }, codexTimeoutMs);
    signal.addEventListener('abort', onAbort);

    child.stdout.resume();
    child.stderr.on('data', (chunk) => {
      stderr = (stderr + chunk).slice(-4000);
    });
    child.on('error', (error) => {
      const message = error.code === 'ENOENT'
        ? `Codex CLI não encontrado ("${codexBin}"). Instale ou defina CODEX_BIN.`
        : `Falha ao iniciar o Codex: ${error.message}`;
      finish(reject, new HttpError(502, message));
    });
    child.on('close', (code) => {
      if (settled) return; // já cancelado (cliente desconectou ou tempo esgotado)
      if (code === 0) return finish(resolve);
      console.error(`[codex] saiu com código ${code}\n${stderr}`);
      const notLogged = /log ?in|auth|unauthori[sz]ed|401/i.test(stderr);
      finish(reject, new HttpError(502, notLogged
        ? 'O Codex não está logado. Rode "codex login" no terminal do gateway.'
        : `O Codex falhou (código ${code}). Veja o terminal do gateway.`));
    });

    child.stdin.end(prompt);
  });
}

/** Uma chamada ao Codex: devolve o JSON da resposta. */
async function askCodex(prompt, signal) {
  const dir = await mkdtemp(join(tmpdir(), 'move-route-codex-'));
  try {
    const schemaFile = join(dir, 'schema.json');
    const outputFile = join(dir, 'route.json');
    await writeFile(schemaFile, JSON.stringify(ROUTE_SCHEMA));
    await runCodex(prompt, dir, schemaFile, outputFile, signal);
    try {
      return JSON.parse(await readFile(outputFile, 'utf8'));
    } catch (_) {
      return null;
    }
  } finally {
    await rm(dir, { recursive: true, force: true });
  }
}

/** Gera e valida; se a validação local recusar, gera de novo uma vez com os motivos. */
async function codexRoute(input, signal) {
  let previousErrors = [];
  for (let attempt = 1; attempt <= maxAttempts; attempt++) {
    const data = await askCodex(buildRoutePrompt(input, { previousErrors }), signal);
    const { route, errors } = data
      ? validateRoute(data, input)
      : { route: null, errors: ['A resposta não era um JSON válido.'] };
    if (errors.length === 0) return { route, attempts: attempt };
    console.warn(`[codex] tentativa ${attempt} recusada na validação local:\n  - ${errors.join('\n  - ')}`);
    previousErrors = errors;
  }
  throw new HttpError(502, `A IA não gerou uma rota válida após ${maxAttempts} tentativas. Tente de novo.`);
}

async function handleRoute(request, response) {
  let input;
  try {
    input = parseRouteRequest(await readBody(request));
  } catch (error) {
    if (error instanceof RouteRequestError) throw new HttpError(400, error.message);
    throw error;
  }
  const startedAt = Date.now();

  if (mode === 'stub') {
    return sendJson(response, 200, {
      ...stubRoute(input),
      meta: { provider: 'dev-gateway', generatedAt: new Date().toISOString() },
    });
  }

  if (running >= maxConcurrent) {
    throw new HttpError(429, 'Já há rotas sendo geradas. Tente de novo em instantes.');
  }

  // Cancela o Codex se o app desistir da requisição.
  const controller = new AbortController();
  response.on('close', () => {
    if (!response.writableFinished) controller.abort();
  });

  running++;
  try {
    const { route, attempts } = await codexRoute(input, controller.signal);
    console.log(`[codex] rota aprovada em ${((Date.now() - startedAt) / 1000).toFixed(1)}s (${attempts} tentativa(s))`);
    return sendJson(response, 200, {
      ...route,
      meta: {
        provider: 'codex',
        model: codexModel || 'padrão do Codex',
        attempts,
        generatedAt: new Date().toISOString(),
      },
    });
  } finally {
    running--;
  }
}

const server = http.createServer(async (request, response) => {
  try {
    if (request.method === 'OPTIONS') return sendJson(response, 204, {});
    if (request.method === 'GET' && request.url === '/health') {
      return sendJson(response, 200, { status: 'ok', service: 'move-route-dev-gateway', mode, running });
    }
    if (request.method === 'POST' && request.url === '/api/routes') {
      return await handleRoute(request, response);
    }
    return sendJson(response, 404, { error: 'Rota não encontrada.' });
  } catch (error) {
    if (error instanceof HttpError) {
      if (error.status !== 499) sendJson(response, error.status, { error: error.message });
      return;
    }
    console.error(error);
    return sendJson(response, 500, { error: 'Erro interno no gateway.' });
  }
});

server.listen(port, host, () => {
  console.log(`MoveRoute dev gateway (modo ${mode}): http://${host}:${port}`);
  console.log(`POST http://${host}:${port}/api/routes`);
  if (host === '0.0.0.0') {
    console.log(`Aceitando conexões da rede local: no app use http://<IP do Mac>:${port}`);
  }
});
