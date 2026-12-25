import { createVerify } from 'node:crypto';
import { brasiliaDay, pointsConfig } from './album';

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
  /** A query crua até antes de `&signature=`. */
  message: string;
  /**
   * A mesma parte sem os `%XX`: é a que o AdMob assina (o verificador oficial
   * usa `URI.getQuery()`, decodificado). Só difere da crua quando há caractere
   * codificado, como o `:` do `custom_data` `troca:<id>` (`%3A`).
   */
  decodedMessage: string;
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
  const message = query.slice(0, cut);
  return {
    message,
    decodedMessage: decodeQuery(message),
    signature,
    keyId,
    transactionId,
    userId: (params.get('user_id') ?? '').trim(),
    adUnit: params.get('ad_unit') ?? '',
    customData: params.get('custom_data') ?? '',
  };
}

/** A query sem os `%XX` (o `+` fica como está, igual ao `URI.getQuery()`); malformada = a crua. */
function decodeQuery(raw: string): string {
  try {
    return decodeURIComponent(raw);
  } catch {
    return raw;
  }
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

/**
 * Confere a assinatura da [query]: na parte decodificada (a que o AdMob
 * assina) e, se não bater, na crua (igual a ela sem caractere codificado).
 * Só aceita assinatura válida do Google nas duas.
 */
export function verifyRewardQuery(
  query: Pick<RewardQuery, 'message' | 'decodedMessage' | 'signature'>,
  pem: string | undefined,
): boolean {
  if (verifyRewardSignature(query.decodedMessage, query.signature, pem)) return true;
  return query.decodedMessage !== query.message && verifyRewardSignature(query.message, query.signature, pem);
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
export type VideoDayField = 'videosDia' | 'videosTrocaDia' | 'videosDestaqueDia' | 'videosPontosDia';

/**
 * Prêmio do vídeo: `troca:<idEvento>` libera uma troca; `inscricao:<idNoticia>`
 * conta um vídeo do requisito da inscrição em evento; `destaque:<idDestaque>`
 * renova o prazo de exibição do destaque do parceiro; `pontos:<idEvento>` soma
 * pontos de troca no álbum da conta; o id puro = pacotinho
 * (apps antigos).
 */
export type RewardKind = 'pacote' | 'troca' | 'inscricao' | 'destaque' | 'transmissao' | 'pontos' | 'falta';

export const TRADE_REWARD_PREFIX = 'troca:';
export const REGISTRATION_REWARD_PREFIX = 'inscricao:';
export const HIGHLIGHT_REWARD_PREFIX = 'destaque:';
export const POINTS_REWARD_PREFIX = 'pontos:';
/** Vídeo antes do "Abrir no YouTube" da transmissão: sem prêmio nem recibo. */
export const STREAM_REWARD_PREFIX = 'transmissao:';
/** Vídeo da vida extra do Desafio de Falta: prêmio só no aparelho. */
export const FREE_KICK_REWARD_PREFIX = 'falta:';

export function rewardKind(customData: string): RewardKind {
  if (customData.startsWith(TRADE_REWARD_PREFIX)) return 'troca';
  if (customData.startsWith(REGISTRATION_REWARD_PREFIX)) return 'inscricao';
  if (customData.startsWith(HIGHLIGHT_REWARD_PREFIX)) return 'destaque';
  if (customData.startsWith(STREAM_REWARD_PREFIX)) return 'transmissao';
  if (customData.startsWith(FREE_KICK_REWARD_PREFIX)) return 'falta';
  if (customData.startsWith(POINTS_REWARD_PREFIX)) return 'pontos';
  return 'pacote';
}

/** Id gravado no recibo: o do evento/notícia/destaque sem o prefixo do tipo. */
export function rewardTargetId(customData: string): string {
  const kind = rewardKind(customData);
  if (kind === 'troca') return customData.slice(TRADE_REWARD_PREFIX.length);
  if (kind === 'inscricao') return customData.slice(REGISTRATION_REWARD_PREFIX.length);
  if (kind === 'destaque') return customData.slice(HIGHLIGHT_REWARD_PREFIX.length);
  if (kind === 'pontos') return customData.slice(POINTS_REWARD_PREFIX.length);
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

/** Vídeos de pontos por dia quando o admin não diz (1 a 10). */
export const DEFAULT_POINTS_VIDEOS_PER_DAY = 3;

/** Do `config/anuncios`: vídeo que dá pontos de troca, só com os anúncios e o `videoPontos` ligados. */
export function pointsRewardConfig(config: Doc): RewardConfig {
  const n = Number(config?.pontosVideoPorDia);
  return {
    enabled: config?.ativo === true && config?.videoPontos === true,
    perDay: Number.isInteger(n) && n >= 1 && n <= 10 ? n : DEFAULT_POINTS_VIDEOS_PER_DAY,
  };
}

export type PointsVideoRefusal = RewardRefusal | 'evento' | 'completo';

/**
 * Motivo para não dar os pontos do vídeo `pontos:<idEvento>`; nulo = dá
 * `pointsConfig(event).perVideo`. O evento precisa estar ativo, com os pontos
 * de troca (`pontosPorPacote`) e o `pontosPorVideo` ligados; álbum completo não ganha.
 */
export function pointsVideoRefusal(
  userId: string,
  adsConfig: Doc,
  event: Doc,
  album: Doc,
  referral: Doc,
  now: Date,
): PointsVideoRefusal | null {
  const config = pointsRewardConfig(adsConfig);
  if (!config.enabled) return 'desligado';
  if (!userId) return 'sem_usuario';
  const points = pointsConfig(event);
  if (event?.ativo !== true || points.perPack === 0 || points.perVideo === 0) return 'evento';
  if (album?.completo === true) return 'completo';
  if (videosOn(referral, brasiliaDay(now), 'videosPontosDia') >= config.perDay) return 'limite_dia';
  return null;
}
