import { brasiliaDay } from './album';
import { videosOn } from './ad_reward';

/**
 * Prazo de exibição dos destaques dos parceiros (`destaques/{id}` com
 * `idAutor`). Partes puras (testes em test/highlight_expiry.test.ts); quem
 * grava é o index.ts:
 * - `onHighlightWritten`: destaque de parceiro sem `exibeAte`, com o prazo
 *   ligado, ganha `exibeAte` = criação + `diasIniciais`;
 * - `onHighlightConfigWritten`: o admin ligou o prazo → os destaques de
 *   parceiro antigos (sem `exibeAte`) ganham o prazo contado de agora;
 * - `closeVotings` (a cada 15 min) → `expireHighlights`: `exibir == "true"` com
 *   `exibeAte <= agora` vira `exibir: "false"` + `vencido: true`; antes, os de
 *   parceiro que ainda estão sem `exibeAte` ganham o prazo (`missingDeadlines`);
 * - vídeo premiado (`adReward`, `custom_data` `destaque:<id>`): no ar = +`diasPorVideo`
 *   dias; vencido = +1 no `videosReativar` e, no N-ésimo, volta por `diasReativar`.
 * Os destaques do admin (sem `idAutor`) não têm prazo.
 */

type Doc = Record<string, unknown> | undefined;

const DAY_MS = 24 * 60 * 60 * 1000;

/** Padrões e faixas do `config/destaques` (iguais ao `HighlightConfigDTO` do app e às regras). */
export const HIGHLIGHT_DEADLINE_DEFAULTS = {
  initialDays: 7,
  reactivateVideos: 3,
  reactivateDays: 7,
  daysPerVideo: 1,
  videosPerDay: 5,
};

export const HIGHLIGHT_DEADLINE_RANGES = {
  initialDays: [1, 60],
  reactivateVideos: [1, 10],
  reactivateDays: [1, 60],
  daysPerVideo: [1, 7],
  videosPerDay: [1, 20],
} as const;

export interface HighlightDeadlineConfig {
  /** `prazoAtivo` (sem o doc = desligado). */
  enabled: boolean;
  /** `diasIniciais`: dias no ar depois de criado. */
  initialDays: number;
  /** `videosReativar`: vídeos para o vencido voltar. */
  reactivateVideos: number;
  /** `diasReativar`: dias no ar depois de reativado. */
  reactivateDays: number;
  /** `diasPorVideo`: dias a mais por vídeo com o destaque no ar. */
  daysPerVideo: number;
  /** `videosPorDia`: vídeos por parceiro e dia de Brasília (reativar + "+1 dia"). */
  videosPerDay: number;
}

function intIn(value: unknown, [min, max]: readonly [number, number], fallback: number): number {
  const n = Number(value);
  return typeof value === 'number' && Number.isInteger(n) && n >= min && n <= max ? n : fallback;
}

/** Do `config/destaques`; fora da faixa = o padrão. */
export function highlightDeadlineConfig(config: Doc): HighlightDeadlineConfig {
  const d = HIGHLIGHT_DEADLINE_DEFAULTS;
  const r = HIGHLIGHT_DEADLINE_RANGES;
  return {
    enabled: config?.prazoAtivo === true,
    initialDays: intIn(config?.diasIniciais, r.initialDays, d.initialDays),
    reactivateVideos: intIn(config?.videosReativar, r.reactivateVideos, d.reactivateVideos),
    reactivateDays: intIn(config?.diasReativar, r.reactivateDays, d.reactivateDays),
    daysPerVideo: intIn(config?.diasPorVideo, r.daysPerVideo, d.daysPerVideo),
    videosPerDay: intIn(config?.videosPorDia, r.videosPerDay, d.videosPerDay),
  };
}

/** O admin acabou de ligar o prazo (os antigos ganham o `exibeAte`). */
export function deadlineJustEnabled(before: Doc, after: Doc): boolean {
  return highlightDeadlineConfig(after).enabled && !highlightDeadlineConfig(before).enabled;
}

const text = (value: unknown): string => (value === undefined || value === null ? '' : String(value).trim());

export function millisOf(value: unknown): number | null {
  if (value instanceof Date) return value.getTime();
  const ts = value as { toMillis?: () => number } | undefined;
  if (ts && typeof ts.toMillis === 'function') return ts.toMillis();
  return null;
}

/** Destaque de parceiro: tem `idAutor` (os do admin não têm prazo). */
export function isPartnerHighlight(doc: Doc): boolean {
  return text(doc?.idAutor) !== '';
}

/** Fim da exibição (`exibeAte`) em ms; nulo = sem prazo. */
export function deadlineOf(doc: Doc): number | null {
  return millisOf(doc?.exibeAte);
}

export function addDays(from: number, days: number): Date {
  return new Date(from + days * DAY_MS);
}

/**
 * Prazo inicial: destaque de parceiro ainda sem `exibeAte`, com o prazo
 * ligado = [from] + `diasIniciais`; nulo = nada a gravar.
 */
export function initialDeadline(doc: Doc, config: HighlightDeadlineConfig, from: Date): Date | null {
  if (!doc || !config.enabled || !isPartnerHighlight(doc) || deadlineOf(doc) !== null) return null;
  return addDays(from.getTime(), config.initialDays);
}

/**
 * Preenchimento de segurança: dos destaques [docs], os de parceiro ainda sem
 * `exibeAte` (com o prazo ligado) e o prazo de cada um, contado de [from].
 * Usado pelo `onHighlightConfigWritten` (ligou agora) e pelo `expireHighlights`
 * a cada 15 min (os que escaparam: passada que falhou, criados antes do deploy).
 */
export function missingDeadlines(
  docs: { id: string; data: Doc }[],
  config: HighlightDeadlineConfig,
  from: Date,
): { id: string; until: Date }[] {
  if (!config.enabled) return [];
  const result: { id: string; until: Date }[] = [];
  for (const doc of docs) {
    const until = initialDeadline(doc.data, config, from);
    if (until) result.push({ id: doc.id, until });
  }
  return result;
}

/** Vencido: marcado pelo servidor ou com o `exibeAte` já passado. */
export function isExpired(doc: Doc, now: Date): boolean {
  if (doc?.vencido === true) return true;
  const until = deadlineOf(doc);
  return until !== null && until <= now.getTime();
}

/** A limpeza oculta: ainda no carrossel (`exibir` "true") com o prazo vencido. */
export function shouldExpire(doc: Doc, now: Date): boolean {
  if (text(doc?.exibir) !== 'true') return false;
  const until = deadlineOf(doc);
  return until !== null && until <= now.getTime();
}

/** O que a limpeza grava no vencido. */
export function expireUpdate(): Record<string, unknown> {
  return { exibir: 'false', vencido: true };
}

export type HighlightVideoRefusal = 'desligado' | 'sem_usuario' | 'sem_destaque' | 'nao_dono' | 'limite_dia';

/**
 * Motivo para não contar o vídeo do destaque; nulo = conta. Só exige os
 * anúncios ligados (`config/anuncios.ativo`) e o prazo ligado: o parceiro não
 * vê os outros anúncios, então não depende do `videoPacote`.
 */
export function highlightVideoRefusal(
  userId: string,
  adsConfig: Doc,
  config: HighlightDeadlineConfig,
  highlight: Doc,
  referral: Doc,
  now: Date,
): HighlightVideoRefusal | null {
  if (adsConfig?.ativo !== true || !config.enabled) return 'desligado';
  if (!userId) return 'sem_usuario';
  if (!highlight || !isPartnerHighlight(highlight)) return 'sem_destaque';
  if (text(highlight.idAutor) !== userId) return 'nao_dono';
  if (videosOn(referral, brasiliaDay(now), 'videosDestaqueDia') >= config.videosPerDay) return 'limite_dia';
  return null;
}

export interface HighlightVideoResult {
  /** Campos a gravar no destaque. */
  fields: Record<string, unknown>;
  /** O vencido voltou ao carrossel com este vídeo. */
  reactivated: boolean;
}

/**
 * Um vídeo assistido pelo dono: no ar = `exibeAte` + `diasPorVideo`; vencido =
 * +1 no `videosReativar` e, ao chegar em N, volta por `diasReativar` (progresso
 * zerado). Sem prazo ainda (destaque recém-criado) conta como no ar a partir de agora.
 */
export function highlightVideoUpdate(highlight: Doc, config: HighlightDeadlineConfig, now: Date): HighlightVideoResult {
  if (isExpired(highlight, now)) {
    const done = Math.max(0, Math.floor(Number(highlight?.videosReativar) || 0)) + 1;
    if (done >= config.reactivateVideos) {
      return {
        fields: {
          exibeAte: addDays(now.getTime(), config.reactivateDays),
          exibir: 'true',
          vencido: false,
          videosReativar: 0,
        },
        reactivated: true,
      };
    }
    return { fields: { videosReativar: done }, reactivated: false };
  }
  const base = deadlineOf(highlight) ?? now.getTime();
  return { fields: { exibeAte: addDays(Math.max(base, now.getTime()), config.daysPerVideo) }, reactivated: false };
}

/** Dias que faltam no ar: restante arredondado para cima (como o app, `HighlightExpiry.daysLeft`); 0 = vencido/sem prazo. */
export function daysLeftOf(doc: Doc, now: Date): number {
  const until = deadlineOf(doc);
  if (until === null) return 0;
  const left = until - now.getTime();
  return left <= 0 ? 0 : Math.ceil(left / DAY_MS);
}

/**
 * Aviso do prazo ao parceiro dono: 2 (penúltimo dia) ou 1 (último dia) para o
 * destaque de parceiro no carrossel com o prazo ainda correndo; senão nulo.
 */
export function expiryReminderDay(doc: Doc, now: Date): 1 | 2 | null {
  if (!doc || !isPartnerHighlight(doc) || text(doc.exibir) !== 'true' || doc.vencido === true) return null;
  const days = daysLeftOf(doc, now);
  return days === 1 || days === 2 ? days : null;
}

/** Os avisos do prazo só saem entre 8h e 22h de Brasília (de madrugada, esperam as 8h). */
export function reminderHoursOpen(now: Date): boolean {
  const hour = new Date(now.getTime() - 3 * 3600 * 1000).getUTCHours();
  return hour >= 8 && hour < 22;
}
