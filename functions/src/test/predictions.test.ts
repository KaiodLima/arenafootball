import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  isOnTime,
  predictionDeadline,
  predictionPoints,
  predictionRules,
  rankingDelta,
  rulesToDoc,
  scorePrediction,
  unscoreDelta,
} from '../predictions';

const ts = (iso: string) => ({ toDate: () => new Date(iso) });

test('pontos: só a maior faixa (resultado 2×1)', () => {
  const result = { home: 2, away: 1 };
  const points = (home: number, away: number) => predictionPoints({ home, away }, result);
  assert.deepEqual(points(2, 1), { points: 10, exact: true });
  assert.deepEqual(points(3, 2), { points: 7, exact: false }); // vencedor + saldo
  assert.deepEqual(points(2, 0), { points: 5, exact: false }); // vencedor + gols do mandante
  assert.deepEqual(points(3, 1), { points: 5, exact: false }); // vencedor + gols do visitante
  assert.deepEqual(points(4, 2), { points: 3, exact: false }); // só o vencedor
  assert.deepEqual(points(1, 1), { points: 1, exact: false }); // só os gols do visitante
  assert.deepEqual(points(0, 1), { points: 1, exact: false }); // só os gols do visitante
  assert.deepEqual(points(0, 2), { points: 0, exact: false });
  // Empate com outro empate segue 7; empate palpitado contra 1×2 acerta só um time.
  assert.deepEqual(predictionPoints({ home: 1, away: 1 }, { home: 2, away: 2 }), { points: 7, exact: false });
  assert.deepEqual(predictionPoints({ home: 1, away: 1 }, { home: 1, away: 2 }), { points: 1, exact: false });
  assert.deepEqual(predictionPoints({ home: 2, away: 0 }, { home: 3, away: 2 }), { points: 3, exact: false });
});

test('prazo: horário marcado (Brasília) ou início manual antes dele', () => {
  const match = { data: '24/10', horario: '21:00' };
  assert.equal(predictionDeadline(match, '2026')?.toISOString(), '2026-10-25T00:00:00.000Z');
  const early = { ...match, inicioEm: ts('2026-10-24T23:30:00Z') };
  assert.equal(predictionDeadline(early, '2026')?.toISOString(), '2026-10-24T23:30:00.000Z');
  assert.equal(predictionDeadline({ data: '' }, '2026'), null);
  // Iniciada às 21:10 (00:10 UTC) "há 20 min": o prazo é o início real, 20:50.
  const late = { ...match, inicioEm: ts('2026-10-25T00:10:00Z'), inicioAjusteMin: 20 };
  assert.equal(predictionDeadline(late, '2026')?.toISOString(), '2026-10-24T23:50:00.000Z');
  const deadline = predictionDeadline(match, '2026');
  assert.equal(isOnTime(ts('2026-10-24T23:59:00Z'), deadline), true);
  assert.equal(isOnTime(ts('2026-10-25T00:01:00Z'), deadline), false);
  assert.equal(isOnTime(undefined, null), true);
});

test('palpite atrasado não vale', () => {
  const match = { data: '24/10', horario: '21:00', golTimeCasa: 2, golTimeFora: 1 };
  const late = { golsCasa: 2, golsFora: 1, atualizadoEm: ts('2026-10-25T00:10:00Z') };
  const pick = ({ valid, points, exact }: { valid: boolean; points: number; exact: boolean }) => ({ valid, points, exact });
  assert.deepEqual(pick(scorePrediction(late, match, '2026')), { valid: false, points: 0, exact: false });
  const onTime = { ...late, atualizadoEm: ts('2026-10-24T20:00:00Z') };
  assert.deepEqual(pick(scorePrediction(onTime, match, '2026')), { valid: true, points: 10, exact: true });
});

test('ranking soma só a diferença (placar corrigido) e nada quando não muda', () => {
  // Primeira pontuação.
  assert.deepEqual(rankingDelta({}, { valid: true, points: 10, exact: true }), { points: 10, exact: 1, counted: 1 });
  // Placar corrigido: de 10 (exato) para 7.
  assert.deepEqual(rankingDelta({ valido: true, pontos: 10, exato: true }, { valid: true, points: 7, exact: false }), {
    points: -3,
    exact: -1,
    counted: 0,
  });
  // Já pontuado igual.
  assert.equal(rankingDelta({ valido: true, pontos: 7, exato: false }, { valid: true, points: 7, exact: false }), null);
  // Atrasado: conta 0 e não entra em "palpites".
  assert.deepEqual(rankingDelta({}, { valid: false, points: 0, exact: false }), { points: 0, exact: 0, counted: 0 });
});

test('regras do bolão: config do admin, inválidas = padrão, congeladas no palpite', () => {
  const defaults = { exact: 10, winnerAndDiff: 7, winnerAndGoals: 5, winner: 3, oneTeam: 1 };
  assert.deepEqual(predictionRules({}), defaults);
  assert.deepEqual(predictionRules({ exato: 15, vencedorSaldo: 8, vencedorGols: 6, vencedor: 4, umTime: 2 }), {
    exact: 15,
    winnerAndDiff: 8,
    winnerAndGoals: 6,
    winner: 4,
    oneTeam: 2,
  });
  assert.deepEqual(predictionRules({ exato: 3, vencedorSaldo: 8, vencedor: 4 }), defaults);
  assert.deepEqual(predictionRules({ exato: 51 }), defaults);
  // Fora da ordem nas faixas novas: padrão.
  assert.deepEqual(predictionRules({ vencedorGols: 2, vencedor: 3 }), defaults);
  assert.deepEqual(predictionRules({ vencedor: 3, umTime: 4 }), defaults);
  // Doc salvo antes das faixas novas (vencedor 5): as novas assumem 5 e 1.
  assert.deepEqual(predictionRules({ exato: 10, vencedorSaldo: 7, vencedor: 5 }), {
    ...defaults,
    winner: 5,
  });
  // Congelada antiga: vencedor + gols = vencedor, gols de um time = 0.
  assert.deepEqual(predictionRules({ exato: 12, vencedorSaldo: 6, vencedor: 3 }, { legacy: true }), {
    exact: 12,
    winnerAndDiff: 6,
    winnerAndGoals: 3,
    winner: 3,
    oneTeam: 0,
  });
  assert.deepEqual(predictionRules({ exato: 10 }, { legacy: true }), {
    exact: 10,
    winnerAndDiff: 7,
    winnerAndGoals: 5,
    winner: 5,
    oneTeam: 0,
  });
  const custom = { exact: 15, winnerAndDiff: 8, winnerAndGoals: 6, winner: 4, oneTeam: 2 };
  assert.deepEqual(predictionPoints({ home: 2, away: 1 }, { home: 2, away: 1 }, custom), { points: 15, exact: true });
  assert.deepEqual(predictionPoints({ home: 2, away: 0 }, { home: 2, away: 1 }, custom), { points: 6, exact: false });
  assert.deepEqual(predictionPoints({ home: 1, away: 1 }, { home: 2, away: 1 }, custom), { points: 2, exact: false });
  const match = { golTimeCasa: 2, golTimeFora: 1 };
  const config = { exato: 15, vencedorSaldo: 8, vencedorGols: 6, vencedor: 4, umTime: 2 };
  // Palpite novo: as regras atuais (e são elas que ficam gravadas).
  const fresh = scorePrediction({ golsCasa: 2, golsFora: 1 }, match, '2026', config);
  assert.equal(fresh.points, 15);
  assert.deepEqual(rulesToDoc(fresh.rules), config);
  assert.equal(scorePrediction({ golsCasa: 1, golsFora: 1 }, match, '2026', config).points, 2);
  // Já pontuado com as dele: segue com elas.
  const frozen = { golsCasa: 2, golsFora: 1, valido: true, regras: { exato: 12, vencedorSaldo: 6, vencedor: 3 } };
  assert.equal(scorePrediction(frozen, match, '2026', config).points, 12);
  // Congelada antiga e placar corrigido: a mesma pontuação de antes.
  assert.equal(scorePrediction({ ...frozen, golsCasa: 2, golsFora: 0 }, match, '2026', config).points, 3);
  assert.equal(scorePrediction({ ...frozen, golsCasa: 1, golsFora: 1 }, match, '2026', config).points, 0);
  // Congelada já no formato novo: as faixas novas dela.
  const frozenNew = { ...frozen, golsCasa: 2, golsFora: 0, regras: rulesToDoc(custom) };
  assert.equal(scorePrediction(frozenNew, match, '2026', config).points, 6);
  // Pontuado antes das regras editáveis (sem `regras`): os padrões antigos 10/7/5.
  assert.equal(scorePrediction({ golsCasa: 2, golsFora: 1, valido: true }, match, '2026', config).points, 10);
  assert.equal(scorePrediction({ golsCasa: 4, golsFora: 2, valido: true }, match, '2026', config).points, 5);
  assert.equal(scorePrediction({ golsCasa: 2, golsFora: 0, valido: true }, match, '2026', config).points, 5);
  assert.equal(scorePrediction({ golsCasa: 1, golsFora: 1, valido: true }, match, '2026', config).points, 0);
});

test('reabrir: desfaz pela diferença até o "sem resultado" e depois pontua do zero', () => {
  const match = { data: '24/10', horario: '21:00', golTimeCasa: 0, golTimeFora: 0 };
  const palpite = { golsCasa: 0, golsFora: 0, atualizadoEm: ts('2026-10-24T20:00:00Z') };
  // 0 × 0 pelo relógio: exato.
  const first = scorePrediction(palpite, match, '2026');
  const scored = { ...palpite, pontos: first.points, exato: first.exact, valido: first.valid, regras: { exato: 10 } };
  assert.deepEqual(unscoreDelta(scored), { points: -10, exact: -1, counted: -1 });
  // Desfeito (sem valido/pontos/exato): nada mais a desfazer; o resultado real conta do zero.
  const undone = { ...palpite, regras: { exato: 10 } };
  assert.equal(unscoreDelta(undone), null);
  const final = scorePrediction(undone, { ...match, golTimeCasa: 2, golTimeFora: 1 }, '2026');
  assert.deepEqual(rankingDelta(undone, final), { points: 0, exact: 0, counted: 1 });
  // Inválido (fora do prazo): só sai da contagem.
  assert.deepEqual(unscoreDelta({ valido: false, pontos: 0, exato: false }), { points: 0, exact: 0, counted: 0 });
  // Somado com a pontuação de antes, o ranking volta a zero.
  const delta = rankingDelta({}, first)!;
  const undo = unscoreDelta(scored)!;
  assert.equal(delta.points + undo.points, 0);
  assert.equal(delta.exact + undo.exact, 0);
  assert.equal(delta.counted + undo.counted, 0);
});
