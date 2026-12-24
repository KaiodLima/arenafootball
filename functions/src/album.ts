/**
 * Álbum de figurinhas (evento do admin): o pacotinho grátis é sorteado aqui,
 * no servidor (o app só pede). Um pacote a cada 24 h por conta, contadas do
 * último pedido (não acumula). Funções puras; quem grava é o index.ts.
 */
import { PushMessage, userTopic } from './messages';

export type Doc = Record<string, unknown>;

export interface Sticker {
  id: string;
  teamId: string;
  /** Rara (marcada pelo admin): sai com peso [RARE_WEIGHT] no sorteio. */
  rare?: boolean;
}

/** Peso da figurinha rara no sorteio (a comum vale 1): ~5× mais difícil. */
export const RARE_WEIGHT = 0.2;

export interface AlbumProgress {
  /** idFig → quantidade (repetidas contam). */
  figurinhas: Record<string, number>;
  /** Figurinhas diferentes já coladas. */
  coladas: number;
  /** Times (ids) com todas as figurinhas coladas. */
  paginasCompletas: string[];
  completo: boolean;
}

/** Figurinhas por pacote quando o evento não diz. */
export const DEFAULT_PER_PACK = 5;

const text = (value: unknown): string => (value === undefined || value === null ? '' : String(value).trim());

/** Dia de [now] em Brasília (UTC-3), igual ao app (`PartnerSlots.brasiliaDay`) e às regras. */
export function brasiliaDay(now: Date): string {
  const local = new Date(now.getTime() - 3 * 3600 * 1000);
  return `${local.getUTCFullYear()}-${local.getUTCMonth() + 1}-${local.getUTCDate()}`;
}

/** Intervalo entre dois pacotes da mesma conta. */
export const PACK_INTERVAL_MS = 24 * 3600 * 1000;

/** Id do [n]-ésimo pacote da conta no evento: `<evento>_<uid>_<n>` (n = pacotes + 1). */
export function packId(eventId: string, uid: string, n: number): string {
  return `${eventId}_${uid}_${n}`;
}

/** Evento, uid e número do id do pacote (o uid não tem "_"; o evento pode ter). */
export function parsePackId(id: string): { eventId: string; uid: string; n: number } | null {
  const parts = id.split('_');
  if (parts.length < 3) return null;
  const last = parts[parts.length - 1];
  const uid = parts[parts.length - 2];
  const eventId = parts.slice(0, -2).join('_');
  if (!eventId || !uid || !/^[1-9]\d*$/.test(last)) return null;
  return { eventId, uid, n: Number(last) };
}

/** Quando libera o próximo pacote, a partir do último pedido. */
export function nextPackAt(last: Date): Date {
  return new Date(last.getTime() + PACK_INTERVAL_MS);
}

/**
 * O pedido [n] feito em [requestedAt] vale: é o próximo da sequência
 * (`pacotes + 1`) e já passaram 24 h do último (ou é o primeiro).
 */
export function canOpenPack(album: Doc | undefined, n: number, requestedAt: Date): boolean {
  return packKind(album, n, requestedAt) === 'diario';
}

/**
 * Que pacote abre: o do dia ('diario', 24 h depois do último), ou, antes
 * disso, um pacotinho extra da indicação ('extra', pedido com `extra` e
 * [extraPacks] > 0, que não mexe no relógio do diário), ou a troca de
 * repetidas ('troca', pedido com `troca`; também fora do relógio); nulo =
 * recusado.
 */
export function packKind(
  album: Doc | undefined,
  n: number,
  requestedAt: Date,
  extra: { requested: boolean; extraPacks: number; trade?: boolean } = { requested: false, extraPacks: 0 },
): 'diario' | 'extra' | 'troca' | null {
  const opened = typeof album?.pacotes === 'number' ? album.pacotes : 0;
  if (n !== opened + 1) return null;
  // Troca de repetidas: nunca vira o diário nem gasta o extra (o resto é o [tradeRefusal]).
  if (extra.trade) return extra.requested ? null : 'troca';
  const last = dateOf(album?.ultimoPacote);
  if (last === null || requestedAt.getTime() >= nextPackAt(last).getTime()) return 'diario';
  return extra.requested && extra.extraPacks > 0 ? 'extra' : null;
}

/** Timestamp do Firestore (ou Date) → Date; nulo se não for data. */
export function dateOf(value: unknown): Date | null {
  if (value instanceof Date) return value;
  const toDate = (value as { toDate?: () => Date } | null | undefined)?.toDate;
  return typeof toDate === 'function' ? toDate.call(value) : null;
}

/** Push "pacotinho liberado" para a própria conta; o toque abre o álbum do evento [eventId]. */
export function albumPackMessage(uid: string, eventTitle: string, perPack: number, eventId = ''): PushMessage {
  return {
    tipo: 'album_pacote',
    titulo: '🎁 Seu pacotinho chegou!',
    corpo: eventTitle
      ? `${perPack} figurinhas grátis te esperando no álbum ${eventTitle}.`
      : `${perPack} figurinhas grátis te esperando no álbum.`,
    aba: 'album',
    regiao: '',
    alvo: { topic: userTopic(uid) },
    ...(eventId ? { abrir: { tela: 'album' as const, id: eventId } } : {}),
  };
}

/**
 * Sorteia [count] figurinhas (pode repetir). Comum pesa 1 e rara
 * [RARE_WEIGHT]; com todas do mesmo tipo, chance igual. [random] em [0, 1).
 */
export function drawPack(stickers: Sticker[], count: number, random: () => number = Math.random): string[] {
  if (stickers.length === 0 || count <= 0) return [];
  const weights = stickers.map((s) => (s.rare ? RARE_WEIGHT : 1));
  const total = weights.reduce((sum, w) => sum + w, 0);
  const drawn: string[] = [];
  for (let i = 0; i < count; i++) {
    let r = random() * total;
    let index = stickers.length - 1;
    for (let j = 0; j < stickers.length; j++) {
      r -= weights[j];
      if (r < 0) {
        index = j;
        break;
      }
    }
    drawn.push(stickers[index].id);
  }
  return drawn;
}

/**
 * Linha do colecionador em `album_eventos/{evento}/ranking/{uid}` depois do
 * pacote: coladas, raras diferentes coladas e completo. [alcancadoEm] (o
 * desempate: quem chegou primeiro) só muda quando as coladas sobem;
 * [completoEm] fica na 1ª vez que completa.
 */
export function rankingEntry(
  uid: string,
  before: Doc | undefined,
  album: AlbumProgress,
  stickers: Sticker[],
  profile: { nome: string; urlImagem: string },
  now: Date,
): Doc {
  const previous = typeof before?.coladas === 'number' ? before.coladas : -1;
  const rares = stickers.filter((s) => s.rare && album.figurinhas[s.id]).length;
  return {
    uid,
    nome: profile.nome,
    urlImagem: profile.urlImagem,
    coladas: album.coladas,
    raras: rares,
    completo: album.completo,
    completoEm: before?.completoEm ?? (album.completo ? now : null),
    alcancadoEm: album.coladas > previous || !before?.alcancadoEm ? now : before.alcancadoEm,
    atualizadoEm: now,
  };
}

/** Álbum gravado (campos ausentes = vazio). */
export function albumOf(data: Doc | undefined): AlbumProgress {
  const raw = (data?.figurinhas ?? {}) as Record<string, unknown>;
  const figurinhas: Record<string, number> = {};
  for (const [id, value] of Object.entries(raw)) {
    const n = typeof value === 'number' ? value : Number(value);
    if (Number.isFinite(n) && n > 0) figurinhas[id] = n;
  }
  return {
    figurinhas,
    coladas: Object.keys(figurinhas).length,
    paginasCompletas: Array.isArray(data?.paginasCompletas) ? (data!.paginasCompletas as unknown[]).map(text) : [],
    completo: data?.completo === true,
  };
}

/**
 * Cola o pacote [drawn] no álbum [before]: soma as quantidades, recalcula as
 * coladas, as páginas completas e o álbum completo. Devolve também quais
 * figurinhas do pacote eram novas (a 1ª vez de cada uma).
 */
export function applyPack(
  before: AlbumProgress,
  drawn: string[],
  stickers: Sticker[],
): { album: AlbumProgress; novas: string[]; newPages: string[]; justCompleted: boolean } {
  const figurinhas = { ...before.figurinhas };
  const novas: string[] = [];
  for (const id of drawn) {
    if (!figurinhas[id]) novas.push(id);
    figurinhas[id] = (figurinhas[id] ?? 0) + 1;
  }
  const byTeam = new Map<string, string[]>();
  for (const sticker of stickers) {
    const list = byTeam.get(sticker.teamId) ?? [];
    list.push(sticker.id);
    byTeam.set(sticker.teamId, list);
  }
  const paginasCompletas = [...byTeam.entries()]
    .filter(([teamId, ids]) => teamId && ids.every((id) => figurinhas[id]))
    .map(([teamId]) => teamId);
  const coladas = stickers.filter((s) => figurinhas[s.id]).length;
  const completo = stickers.length > 0 && coladas === stickers.length;
  return {
    album: { figurinhas, coladas, paginasCompletas, completo },
    novas,
    newPages: paginasCompletas.filter((id) => !before.paginasCompletas.includes(id)),
    justCompleted: completo && !before.completo,
  };
}

/**
 * Figurinha do catálogo (doc de `album_eventos/{id}/figurinhas`). A página é o
 * time ou, no álbum por campeonato, o `idPagina`.
 */
export function stickerOf(id: string, data: Doc): Sticker {
  return { id, teamId: text(data.idPagina) || text(data.idTime), rare: data.rara === true };
}

/** Troca de repetidas do evento: [size] repetidas diferentes por pacote (0 = desligada) e [perDay] trocas por dia. */
export interface TradeConfig {
  size: number;
  perDay: number;
}

export const TRADE_MIN = 2;
export const TRADE_MAX = 30;
export const TRADES_PER_DAY_MAX = 10;

/** `trocaQtd` (2 a 30; fora disso/sem o campo = desligada) e `trocasPorDia` (1 a 10, padrão 1). */
export function tradeConfig(event: Doc | undefined): TradeConfig {
  const size = Number(event?.trocaQtd);
  const perDay = Number(event?.trocasPorDia);
  return {
    size: Number.isInteger(size) && size >= TRADE_MIN && size <= TRADE_MAX ? size : 0,
    perDay: Number.isInteger(perDay) && perDay >= 1 ? Math.min(TRADES_PER_DAY_MAX, perDay) : 1,
  };
}

/** Trocas já feitas no dia [day] (Brasília) pelo `trocasDia` do álbum. */
export function tradesOn(album: Doc | undefined, day: string): number {
  const record = album?.trocasDia as Doc | undefined;
  return record && text(record.dia) === day && typeof record.qtd === 'number' ? record.qtd : 0;
}

/** Por que a troca foi recusada. */
export type TradeRefusal = 'desligada' | 'tamanho' | 'repetida' | 'sem_repetida' | 'limite_dia';

/**
 * Confere a troca dos [ids] (repetidas diferentes, cada uma com 2 ou mais no
 * [album], exatamente o tamanho do evento e dentro do limite do dia de [now]
 * em Brasília, ou, passado o limite, com troca liberada por vídeo no saldo
 * [videoCredits]); nulo = vale.
 */
export function tradeRefusal(
  album: Doc | undefined,
  ids: unknown,
  config: TradeConfig,
  now: Date,
  catalog: Set<string>,
  videoCredits = 0,
): TradeRefusal | null {
  if (config.size === 0) return 'desligada';
  if (!Array.isArray(ids) || ids.length !== config.size || ids.some((id) => typeof id !== 'string')) return 'tamanho';
  if (new Set(ids).size !== ids.length) return 'repetida';
  const counts = albumOf(album).figurinhas;
  if (ids.some((id) => !catalog.has(id as string) || (counts[id as string] ?? 0) < 2)) return 'sem_repetida';
  if (tradeUsesVideo(album, config, now) && videoCredits <= 0) return 'limite_dia';
  return null;
}

/** A troca de [now] passa do limite grátis do dia: gasta uma troca liberada por vídeo. */
export function tradeUsesVideo(album: Doc | undefined, config: TradeConfig, now: Date): boolean {
  return tradesOn(album, brasiliaDay(now)) >= config.perDay;
}

/**
 * Pedido de pacotinho ainda por abrir. O gatilho pode ser entregue duas vezes:
 * só o pedido `pedido` é processado (aberto, recusado ou com erro = já tratado).
 */
export function packStillPending(pack: Doc | undefined): boolean {
  return pack?.status === 'pedido';
}

/** Trocas liberadas por vídeo ainda não usadas (`indicacoes/{uid}.trocasExtras`). */
export function tradeCreditsOf(referral: Doc | undefined): number {
  const n = Number(referral?.trocasExtras);
  return Number.isFinite(n) && n > 0 ? Math.floor(n) : 0;
}

/** Tira 1 de cada figurinha trocada (todas tinham 2 ou mais: seguem coladas). */
export function applyTrade(before: AlbumProgress, ids: string[]): AlbumProgress {
  const figurinhas = { ...before.figurinhas };
  for (const id of ids) {
    if ((figurinhas[id] ?? 0) > 1) figurinhas[id] -= 1;
  }
  return { ...before, figurinhas };
}

/** `trocasDia` depois de mais uma troca em [now] (dia novo recomeça do 1). */
export function nextTradeDay(album: Doc | undefined, now: Date): { dia: string; qtd: number } {
  const day = brasiliaDay(now);
  return { dia: day, qtd: tradesOn(album, day) + 1 };
}

/** Figurinhas por pacote do evento (1 a 10; sem o campo, 5). */
export function perPackOf(event: Doc | undefined): number {
  const n = Number(event?.porPacote);
  return Number.isFinite(n) && n >= 1 ? Math.min(10, Math.floor(n)) : DEFAULT_PER_PACK;
}

/**
 * O atleta trocou a foto ([oldUrl] → [newUrl]): a nova URL da figurinha de
 * atleta [data] que ainda tem a foto antiga (ou nenhuma); `null` = não mexe
 * (escudo, foto própria enviada pelo admin ou já atualizada).
 */
export function stickerPhotoUpdate(data: Doc, oldUrl: string, newUrl: string): string | null {
  if (text(data.tipo) === 'escudo' || !newUrl) return null;
  const current = text(data.urlImagem);
  if (current === newUrl) return null;
  return !current || current === oldUrl ? newUrl : null;
}

/** Pontos de troca do evento: [perPack] por pacotinho aberto (0 = desligado), [cost] da comum e [rareCost] da rara. */
export interface PointsConfig {
  perPack: number;
  cost: number;
  rareCost: number;
  /** Pontos por vídeo premiado (`pontosPorVideo`, 0 a 50; 0 = sem vídeo de pontos). */
  perVideo: number;
}

export const POINTS_PER_PACK_MAX = 20;
export const POINTS_PER_VIDEO_MAX = 50;
export const POINTS_COST_MAX = 500;
export const POINTS_RARE_COST_MAX = 1000;
export const DEFAULT_POINTS_COST = 10;
export const DEFAULT_POINTS_RARE_COST = 30;

/**
 * `pontosPorPacote` (0 a 20; fora disso/sem o campo = desligado),
 * `custoFigurinha` (1 a 500, padrão 10) e `custoRara` (1 a 1000, padrão 30;
 * nunca abaixo da comum).
 */
export function pointsConfig(event: Doc | undefined): PointsConfig {
  const perPack = Number(event?.pontosPorPacote);
  const perVideo = Number(event?.pontosPorVideo);
  const cost = Number(event?.custoFigurinha);
  const rare = Number(event?.custoRara);
  const validCost = Number.isInteger(cost) && cost >= 1 && cost <= POINTS_COST_MAX ? cost : DEFAULT_POINTS_COST;
  const validRare =
    Number.isInteger(rare) && rare >= 1 && rare <= POINTS_RARE_COST_MAX ? rare : DEFAULT_POINTS_RARE_COST;
  return {
    perPack: Number.isInteger(perPack) && perPack >= 0 && perPack <= POINTS_PER_PACK_MAX ? perPack : 0,
    cost: validCost,
    rareCost: Math.max(validCost, validRare),
    perVideo: Number.isInteger(perVideo) && perVideo >= 0 && perVideo <= POINTS_PER_VIDEO_MAX ? perVideo : 0,
  };
}

/** Saldo de pontos de troca do álbum (`pontos`; ausente/inválido = 0). */
export function pointsOf(album: Doc | undefined): number {
  const n = Number(album?.pontos);
  return Number.isFinite(n) && n > 0 ? Math.floor(n) : 0;
}

/** Preço da figurinha [sticker] em pontos (a rara tem o próprio). */
export function redeemCost(sticker: Sticker, config: PointsConfig): number {
  return sticker.rare ? config.rareCost : config.cost;
}

/** Por que o resgate foi recusado. */
export type RedeemRefusal = 'evento' | 'desligado' | 'sem_figurinha' | 'ja_tem' | 'saldo';

/**
 * Confere o resgate da figurinha [stickerId] com os pontos do [album]: evento
 * ativo (no modo teste, só o admin, [isAdmin]), pontos ligados, figurinha do
 * catálogo, ainda não colada e saldo suficiente; nulo = vale.
 */
export function redeemRefusal(
  event: Doc | undefined,
  album: Doc | undefined,
  stickerId: unknown,
  stickers: Sticker[],
  isAdmin = false,
): RedeemRefusal | null {
  if (event?.ativo !== true || (event.somenteAdmin === true && !isAdmin)) return 'evento';
  const config = pointsConfig(event);
  if (config.perPack === 0) return 'desligado';
  const sticker = typeof stickerId === 'string' ? stickers.find((s) => s.id === stickerId) : undefined;
  if (!sticker) return 'sem_figurinha';
  if ((albumOf(album).figurinhas[sticker.id] ?? 0) > 0) return 'ja_tem';
  if (pointsOf(album) < redeemCost(sticker, config)) return 'saldo';
  return null;
}
