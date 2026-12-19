import { createVerify } from 'node:crypto';
import { brasiliaDay } from './album';

/**
 * Vídeo premiado do AdMob (SSV, verificação no servidor): quando o usuário
 * assiste até o fim, o Google chama a function `adReward` com a query
 * assinada. Aqui ficam as partes puras: ler a query, conferir a assinatura
 * e decidir se o prêmio é dado (limite do dia): o pacotinho extra ou, com o
 * `custom_data` `troca:<idEvento>`, uma troca de repetidas a mais (e, com
 * `inscricao:<idNoticia>`, um vídeo do requisito da inscrição: `registration.ts`).
 */

type Doc = Record<string, unknown> | undefined;

/** Chaves públicas do AdMob para conferir a assinatura. */
export const VERIFIER_KEYS_URL = 'https://www.gstatic.com/admob/reward/verifier-keys.json';

/** Vídeos por dia quando o admin não diz (1 a 5). */
export const DEFAULT_VIDEOS_PER_DAY = 2;

export interface RewardQuery {
  /** Parte assinada: a query até antes de `&signature=`. */
  message: string;
  signature: string;
  keyId: string;
  transactionId: string;
  userId: string;
  adUnit: string;
  customData: string;
}

/**
 * Lê a query crua (sem o `?`). Nulo sem assinatura/chave/transação (o teste
 * de URL do console do AdMob manda só alguns campos).
 */
export function parseRewardQuery(raw: string): RewardQuery | null {
  const query = raw.startsWith('?') ? raw.slice(1) : raw;
  const cut = query.indexOf('&signature=');
  if (cut <= 0) return null;
  const params = new URLSearchParams(query);
  const signature = params.get('signature') ?? '';
  const keyId = params.get('key_id') ?? '';
  const transactionId = params.get('transaction_id') ?? '';
  if (!signature || !keyId || !transactionId) return null;
  return {
    message: query.slice(0, cut),
    signature,
    keyId,
    transactionId,
    userId: (params.get('user_id') ?? '').trim(),
    adUnit: params.get('ad_unit') ?? '',
    customData: params.get('custom_data') ?? '',
  };
}

/** `{keyId: pem}` a partir do JSON das chaves do AdMob. */
export function keysFromJson(json: unknown): Map<string, string> {
  const keys = new Map<string, string>();
  const list = (json as { keys?: unknown })?.keys;
  if (!Array.isArray(list)) return keys;
  for (const item of list) {
    const id = (item as { keyId?: unknown })?.keyId;
    const pem = (item as { pem?: unknown })?.pem;
    if ((typeof id === 'number' || typeof id === 'string') && typeof pem === 'string') keys.set(String(id), pem);
  }
  return keys;
}

/** Assinatura ECDSA (SHA-256, DER em base64 "web safe") da [message]. */
export function verifyRewardSignature(message: string, signature: string, pem: string | undefined): boolean {
  if (!pem) return false;
  try {
    const verifier = createVerify('SHA256');
    verifier.update(message);
    verifier.end();
    return verifier.verify(pem, Buffer.from(signature, 'base64url'));
  } catch {
    return false;
  }
}

export interface RewardConfig {
  enabled: boolean;
  perDay: number;
}

/** Do `config/anuncios`: só com os anúncios e o vídeo premiado ligados. */
export function rewardConfig(config: Doc): RewardConfig {
  const n = Number(config?.videosPorDia);
  return {
    enabled: config?.ativo === true && config?.videoPacote === true,
    perDay: Number.isInteger(n) && n >= 1 && n <= 5 ? n : DEFAULT_VIDEOS_PER_DAY,
  };
}

/** Vídeos de troca por dia quando o admin não diz (1 a 10). */
export const DEFAULT_TRADE_VIDEOS_PER_DAY = 3;

/**
 * Contador do dia do pacotinho (`videosDia`), o da troca (`videosTrocaDia`) e
 * o dos destaques do parceiro (`videosDestaqueDia`, `highlight_expiry.ts`).
 */
export type VideoDayField = 'videosDia' | 'videosTrocaDia' | 'videosDestaqueDia';

/**
 * Prêmio do vídeo: `troca:<idEvento>` libera uma troca; `inscricao:<idNoticia>`
 * conta um vídeo do requisito da inscrição em evento; `destaque:<idDestaque>`
 * renova o prazo de exibição do destaque do parceiro; o id puro = pacotinho
 * (apps antigos).
 */
export type RewardKind = 'pacote' | 'troca' | 'inscricao' | 'destaque';

export const TRADE_REWARD_PREFIX = 'troca:';
export const REGISTRATION_REWARD_PREFIX = 'inscricao:';
export const HIGHLIGHT_REWARD_PREFIX = 'destaque:';

export function rewardKind(customData: string): RewardKind {
  if (customData.startsWith(TRADE_REWARD_PREFIX)) return 'troca';
  if (customData.startsWith(REGISTRATION_REWARD_PREFIX)) return 'inscricao';
  if (customData.startsWith(HIGHLIGHT_REWARD_PREFIX)) return 'destaque';
  return 'pacote';
}

/** Id gravado no recibo: o do evento/notícia/destaque sem o prefixo do tipo. */
export function rewardTargetId(customData: string): string {
  const kind = rewardKind(customData);
  if (kind === 'troca') return customData.slice(TRADE_REWARD_PREFIX.length);
  if (kind === 'inscricao') return customData.slice(REGISTRATION_REWARD_PREFIX.length);
  if (kind === 'destaque') return customData.slice(HIGHLIGHT_REWARD_PREFIX.length);
  return customData;
}

/** Do `config/anuncios`: vídeo que libera troca, só com os anúncios e o `videoTroca` ligados. */
export function tradeRewardConfig(config: Doc): RewardConfig {
  const n = Number(config?.trocasVideoPorDia);
  return {
    enabled: config?.ativo === true && config?.videoTroca === true,
    perDay: Number.isInteger(n) && n >= 1 && n <= 10 ? n : DEFAULT_TRADE_VIDEOS_PER_DAY,
  };
}

/** Vídeos premiados já ganhos no [day] (`indicacoes/{uid}.videosDia`, ou o [field] da troca). */
export function videosOn(referral: Doc, day: string, field: VideoDayField = 'videosDia'): number {
  const today = referral?.[field] as { dia?: unknown; qtd?: unknown } | undefined;
  if (!today || today.dia !== day) return 0;
  const n = Number(today.qtd);
  return Number.isFinite(n) && n > 0 ? Math.floor(n) : 0;
}

export type RewardRefusal = 'desligado' | 'sem_usuario' | 'limite_dia';

/** Motivo para não dar o pacotinho; nulo = dá. */
export function rewardRefusal(
  userId: string,
  referral: Doc,
  config: RewardConfig,
  now: Date,
  field: VideoDayField = 'videosDia',
): RewardRefusal | null {
  if (!config.enabled) return 'desligado';
  if (!userId) return 'sem_usuario';
  if (videosOn(referral, brasiliaDay(now), field) >= config.perDay) return 'limite_dia';
  return null;
}

/** `videosDia` depois de mais um vídeo em [now] (dia novo recomeça do 1). */
export function nextVideoDay(
  referral: Doc,
  now: Date,
  field: VideoDayField = 'videosDia',
): { dia: string; qtd: number } {
  const day = brasiliaDay(now);
  return { dia: day, qtd: videosOn(referral, day, field) + 1 };
}
