/**
 * Inscrições em evento (`noticias/{id}` com `tag: "inscricao"`, ex.: "Copa
 * Açaí de Futsal Sub 14"). Partes puras (testes em test/registration.test.ts);
 * quem grava é o index.ts:
 * - `onRegistrationWritten` (`noticias/{id}/inscricoes/{uid}`): status inicial
 *   (pendente ou lista de espera pelas vagas), métrica `inscricoes` das
 *   conquistas (só a aprovada conta), vaga liberada sobe a mais antiga da
 *   espera e a contagem `apuracao/inscricoes`;
 * - vídeo premiado (`adReward`, `custom_data` `inscricao:<idNoticia>`): +1 em
 *   `noticias/{id}/requisitos/{uid}.videos`, até o que o evento pede.
 */

type Doc = Record<string, unknown> | undefined;

export const REGISTRATION_TAG = 'inscricao';
export const REGISTRATIONS = 'inscricoes';
export const REQUIREMENTS = 'requisitos';
export const REGISTRATION_TALLY_ID = 'inscricoes';

export type RegistrationStatus = 'pendente' | 'espera' | 'aprovada' | 'rejeitada';
export const REGISTRATION_STATUSES: RegistrationStatus[] = ['pendente', 'espera', 'aprovada', 'rejeitada'];

const text = (value: unknown): string => (value === undefined || value === null ? '' : String(value).trim());

function int(value: unknown): number {
  const n = Number(value);
  return Number.isFinite(n) && n > 0 ? Math.floor(n) : 0;
}

function millisOf(value: unknown): number | null {
  if (value instanceof Date) return value.getTime();
  const ts = value as { toMillis?: () => number } | undefined;
  if (ts && typeof ts.toMillis === 'function') return ts.toMillis();
  return null;
}

export interface RegistrationConfig {
  /** Vagas (0 = sem limite). */
  slots: number;
  /** Vídeos premiados pedidos (0 a 10). */
  videos: number;
  closed: boolean;
  closesAt: number | null;
}

/** Configuração do evento (`inscricao` do doc); nula quando não é inscrição. */
export function registrationConfig(news: Doc): RegistrationConfig | null {
  if (!news || news.tag !== REGISTRATION_TAG) return null;
  const config = (news.inscricao ?? {}) as Record<string, unknown>;
  const requirements = (config.requisitos ?? {}) as Record<string, unknown>;
  return {
    slots: int(config.vagas),
    videos: Math.min(10, int(requirements.videos)),
    closed: config.encerrado === true,
    closesAt: millisOf(config.encerraEm),
  };
}

/** Inscrições abertas: não encerradas na mão e antes do prazo. */
export function registrationOpen(config: RegistrationConfig, now: Date): boolean {
  return !config.closed && (config.closesAt === null || now.getTime() < config.closesAt);
}

/** Status da inscrição (vazio = recém-criada, sem status ainda). */
export function statusOf(doc: Doc): RegistrationStatus | '' {
  const status = text(doc?.status);
  return (REGISTRATION_STATUSES as string[]).includes(status) ? (status as RegistrationStatus) : '';
}

/** Ocupa vaga: pendente (esperando o admin) ou aprovada. */
export function holdsSlot(doc: Doc): boolean {
  const status = statusOf(doc);
  return status === 'pendente' || status === 'aprovada';
}

/**
 * Status da inscrição nova: com vagas e todas ocupadas ([holding] = pendentes
 * + aprovadas, sem contar a nova), lista de espera; senão, pendente.
 */
export function initialStatus(slots: number, holding: number): RegistrationStatus {
  return slots > 0 && holding >= slots ? 'espera' : 'pendente';
}

/** Ordem de chegada (desempate da lista de espera): a hora de criação em ms. */
export function registrationOrder(doc: Doc, fallback: number): number {
  return millisOf(doc?.criadoEm) ?? fallback;
}

/** Diferença na métrica `inscricoes` das conquistas: aprovada conta 1. */
export function metricDelta(before: Doc, after: Doc): number {
  const was = statusOf(before) === 'aprovada' ? 1 : 0;
  const is = statusOf(after) === 'aprovada' ? 1 : 0;
  return is - was;
}

/** Uma vaga abriu: a inscrição ocupava vaga e deixou de ocupar (rejeitada, para a espera ou apagada). */
export function freedSlot(before: Doc, after: Doc): boolean {
  return holdsSlot(before) && !holdsSlot(after);
}

/** O admin respondeu (aprovada ou rejeitada agora): o push para o inscrito. */
export function answeredStatus(before: Doc, after: Doc): 'aprovada' | 'rejeitada' | null {
  if (!before || !after) return null;
  const from = statusOf(before);
  const to = statusOf(after);
  if (from === to) return null;
  return to === 'aprovada' || to === 'rejeitada' ? to : null;
}

/** A próxima da espera (a mais antiga pela `ordem`, depois pelo id); nula sem ninguém. */
export function nextInLine(waiting: { id: string; data: Doc }[]): string | null {
  const sorted = [...waiting]
    .filter((item) => statusOf(item.data) === 'espera')
    .sort((a, b) => {
      const oa = Number(a.data?.ordem ?? Number.MAX_SAFE_INTEGER);
      const ob = Number(b.data?.ordem ?? Number.MAX_SAFE_INTEGER);
      return oa !== ob ? oa - ob : a.id.localeCompare(b.id);
    });
  return sorted[0]?.id ?? null;
}

/** Pode subir alguém da espera: sem limite de vagas ou com vaga sobrando. */
export function hasFreeSlot(slots: number, holding: number): boolean {
  return slots === 0 || holding < slots;
}

/** Doc da contagem (`apuracao/inscricoes`): por status e o total. */
export function registrationTallyDoc(counts: Partial<Record<RegistrationStatus, number>>): {
  total: number;
  pendentes: number;
  aprovadas: number;
  espera: number;
  rejeitadas: number;
} {
  const pendentes = int(counts.pendente);
  const aprovadas = int(counts.aprovada);
  const espera = int(counts.espera);
  const rejeitadas = int(counts.rejeitada);
  return { total: pendentes + aprovadas + espera + rejeitadas, pendentes, aprovadas, espera, rejeitadas };
}

export type RegistrationVideoRefusal = 'desligado' | 'sem_usuario' | 'sem_evento' | 'encerrado' | 'completo';

/**
 * Motivo para não contar o vídeo da inscrição; nulo = conta. Só pede os
 * anúncios ligados (sem o limite diário do álbum): o evento já limita pelos
 * vídeos que pede.
 */
export function registrationVideoRefusal(
  userId: string,
  adsConfig: Doc,
  news: Doc,
  requirement: Doc,
  now: Date,
): RegistrationVideoRefusal | null {
  if (adsConfig?.ativo !== true) return 'desligado';
  if (!userId) return 'sem_usuario';
  const config = registrationConfig(news);
  if (!config) return 'sem_evento';
  if (!registrationOpen(config, now)) return 'encerrado';
  if (int(requirement?.videos) >= config.videos) return 'completo';
  return null;
}
