/**
 * Palpites (bolão grátis): pontos de cada palpite quando a partida acaba e
 * o quanto muda no ranking da região. Funções puras (testes em
 * test/predictions.test.ts); quem lê e grava é o index.ts.
 */

import { offsetMinutes, START_OFFSET_FIELD } from './voting_close';

type Doc = Record<string, unknown>;

const text = (value: unknown): string => (value === undefined || value === null ? '' : String(value).trim());
const int = (value: unknown): number => {
  const n = Number.parseInt(text(value), 10);
  return Number.isFinite(n) ? n : 0;
};

export const PREDICTION_POINTS = { exact: 10, winnerAndDiff: 7, winnerAndGoals: 5, winner: 3, oneTeam: 1 } as const;

/** Base das regras antes de serem editáveis (palpite pontuado sem `regras`). */
const LEGACY_POINTS = { exato: 10, vencedorSaldo: 7, vencedor: 5 } as const;

/**
 * Pontos do bolão (padrão [PREDICTION_POINTS]; o admin edita em `config/bolao`).
 * Vale só a maior faixa, sem somar.
 */
export interface PredictionRules {
  exact: number;
  winnerAndDiff: number;
  /** Vencedor + os gols exatos de um dos times. */
  winnerAndGoals: number;
  winner: number;
  /** Só os gols de um time, sem acertar o vencedor. */
  oneTeam: number;
}

const ruleValue = (value: unknown): value is number =>
  typeof value === 'number' && Number.isInteger(value) && value >= 0 && value <= 50;

/**
 * Regras pelo doc (`config/bolao` ou `palpites.regras`: exato, vencedorSaldo,
 * vencedorGols, vencedor, umTime); inválidas ou fora de ordem (exato ≥ saldo ≥
 * vencedor + gols ≥ vencedor ≥ gols de um time) = padrão.
 *
 * [legacy] (regras congeladas num palpite já pontuado): sem as chaves novas,
 * "vencedor + gols" vale o `vencedor` gravado e "gols de um time" vale 0, para
 * a correção do placar dar a mesma pontuação de antes.
 */
export function predictionRules(doc: unknown, { legacy = false }: { legacy?: boolean } = {}): PredictionRules {
  const data = doc && typeof doc === 'object' ? (doc as Doc) : {};
  const winner = ruleValue(data.vencedor) ? data.vencedor : legacy ? LEGACY_POINTS.vencedor : PREDICTION_POINTS.winner;
  const rules: PredictionRules = {
    exact: ruleValue(data.exato) ? data.exato : PREDICTION_POINTS.exact,
    winnerAndDiff: ruleValue(data.vencedorSaldo) ? data.vencedorSaldo : PREDICTION_POINTS.winnerAndDiff,
    winnerAndGoals: ruleValue(data.vencedorGols)
      ? data.vencedorGols
      : legacy
        ? winner
        : PREDICTION_POINTS.winnerAndGoals,
    winner,
    oneTeam: ruleValue(data.umTime) ? data.umTime : legacy ? 0 : PREDICTION_POINTS.oneTeam,
  };
  const ordered =
    rules.exact >= rules.winnerAndDiff &&
    rules.winnerAndDiff >= rules.winnerAndGoals &&
    rules.winnerAndGoals >= rules.winner &&
    rules.winner >= rules.oneTeam;
  return ordered ? rules : { ...PREDICTION_POINTS };
}

/** As regras no formato gravado no palpite (`regras`). */
export const rulesToDoc = (rules: PredictionRules): Doc => ({
  exato: rules.exact,
  vencedorSaldo: rules.winnerAndDiff,
  vencedorGols: rules.winnerAndGoals,
  vencedor: rules.winner,
  umTime: rules.oneTeam,
});

/** Id do doc do palpiteiro no ranking da região. */
export const rankingDocId = (regionId: string, uid: string): string => `${regionId}_${uid}`;

/**
 * Pontos do palpite (só a maior faixa): placar exato 10; vencedor e saldo (ou
 * empate com outro placar) 7; vencedor + os gols de um dos times 5; só o
 * vencedor 3; errou o vencedor mas acertou os gols de um time 1; nada 0.
 */
export function predictionPoints(
  prediction: { home: number; away: number },
  result: { home: number; away: number },
  rules: PredictionRules = PREDICTION_POINTS,
): { points: number; exact: boolean } {
  if (prediction.home === result.home && prediction.away === result.away) {
    return { points: rules.exact, exact: true };
  }
  const predictedDiff = prediction.home - prediction.away;
  const resultDiff = result.home - result.away;
  const oneTeamGoals = prediction.home === result.home || prediction.away === result.away;
  if (Math.sign(predictedDiff) !== Math.sign(resultDiff)) {
    return { points: oneTeamGoals ? rules.oneTeam : 0, exact: false };
  }
  if (predictedDiff === resultDiff) return { points: rules.winnerAndDiff, exact: false };
  if (oneTeamGoals) return { points: rules.winnerAndGoals, exact: false };
  return { points: rules.winner, exact: false };
}

const dateOf = (value: unknown): Date | null => {
  if (value instanceof Date) return value;
  const toDate = (value as { toDate?: () => Date } | null | undefined)?.toDate;
  return typeof toDate === 'function' ? toDate.call(value) : null;
};

/**
 * Prazo do palpite: o horário marcado (data "dd/MM" do ano da temporada ou
 * "dd/MM/aaaa" + "HH:mm", Brasília) ou o início manual do admin (menos o
 * `inicioAjusteMin`), o que vier antes. Nulo sem data/hora legível (aí vale todo palpite).
 */
export function predictionDeadline(match: Doc, season: string): Date | null {
  const [dayText, monthText, yearText] = text(match.data).split('/');
  const [hourText, minuteText] = text(match.horario).split(':');
  const day = Number.parseInt(dayText ?? '', 10);
  const month = Number.parseInt(monthText ?? '', 10);
  const hour = Number.parseInt(hourText ?? '', 10);
  const minute = Number.parseInt(minuteText ?? '0', 10);
  let kickoff: Date | null = null;
  if (day && month && Number.isFinite(hour) && Number.isFinite(minute)) {
    const year = Number.parseInt(yearText ?? '', 10) || Number.parseInt(season, 10) || new Date().getUTCFullYear();
    kickoff = new Date(Date.UTC(year, month - 1, day, hour + 3, minute));
  }
  // "Começou há X minutos": o início real é o toque menos o ajuste.
  const tapped = dateOf(match.inicioEm);
  const manualStart = tapped ? new Date(tapped.getTime() - offsetMinutes(match[START_OFFSET_FIELD]) * 60_000) : null;
  if (manualStart && (!kickoff || manualStart < kickoff)) return manualStart;
  return kickoff;
}

/** O palpite foi feito/alterado dentro do prazo. */
export function isOnTime(savedAt: unknown, deadline: Date | null): boolean {
  if (!deadline) return true;
  const at = dateOf(savedAt);
  return at !== null && at.getTime() < deadline.getTime();
}

/**
 * Pontuação de um palpite para a partida (com o prazo). Regras: as já
 * gravadas no palpite (`regras`, 1ª pontuação; sem as chaves novas = como
 * eram) ou as atuais [current] (`config/bolao`; já pontuado sem `regras` =
 * os padrões antigos 10/7/5); [rules] = as usadas, para gravar no palpite.
 */
export function scorePrediction(prediction: Doc, match: Doc, season: string, current: unknown = {}) {
  const frozen = prediction.regras && typeof prediction.regras === 'object' ? prediction.regras : null;
  // Pontuado antes das regras editáveis (sem `regras`): os padrões de então.
  const scoredBefore = typeof prediction.valido === 'boolean';
  const rules = frozen
    ? predictionRules(frozen, { legacy: true })
    : scoredBefore
      ? predictionRules(LEGACY_POINTS, { legacy: true })
      : predictionRules(current);
  const valid = isOnTime(prediction.atualizadoEm, predictionDeadline(match, season));
  const score = valid
    ? predictionPoints(
        { home: int(prediction.golsCasa), away: int(prediction.golsFora) },
        { home: int(match.golTimeCasa), away: int(match.golTimeFora) },
        rules,
      )
    : { points: 0, exact: false };
  return { valid, points: score.points, exact: score.exact, rules };
}

/**
 * O que somar no ranking ao (re)pontuar: a diferença para o que já tinha
 * sido contado (placar corrigido = só a diferença). Nulo se nada muda.
 */
export function rankingDelta(
  previous: Doc,
  next: { valid: boolean; points: number; exact: boolean },
): { points: number; exact: number; counted: number } | null {
  const scoredBefore = typeof previous.valido === 'boolean';
  const prevCounted = previous.valido === true ? 1 : 0;
  const delta = {
    points: next.points - (scoredBefore ? int(previous.pontos) : 0),
    exact: (next.exact ? 1 : 0) - (previous.exato === true ? 1 : 0),
    counted: (next.valid ? 1 : 0) - prevCounted,
  };
  const unchanged =
    scoredBefore && delta.points === 0 && delta.exact === 0 && delta.counted === 0 && previous.valido === next.valid;
  return unchanged ? null : delta;
}

/**
 * Partida reaberta (terminou pelo relógio e começou de verdade depois): o
 * que tirar do ranking e das conquistas para voltar ao "sem resultado".
 * Nulo se o palpite nem foi pontuado (nada a desfazer; repetir é seguro,
 * porque o palpite desfeito fica sem `valido`).
 */
export function unscoreDelta(previous: Doc): { points: number; exact: number; counted: number } | null {
  if (typeof previous.valido !== 'boolean') return null;
  return {
    points: -int(previous.pontos) || 0,
    exact: previous.exato === true ? -1 : 0,
    counted: previous.valido === true ? -1 : 0,
  };
}
