import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  HIGHLIGHT_DEADLINE_DEFAULTS,
  daysLeftOf,
  deadlineJustEnabled,
  expireUpdate,
  expiryReminderDay,
  highlightDeadlineConfig,
  highlightVideoRefusal,
  highlightVideoUpdate,
  initialDeadline,
  isExpired,
  missingDeadlines,
  reminderHoursOpen,
  shouldExpire,
} from '../highlight_expiry';
import { highlightExpiryMessage } from '../messages';

const DAY = 24 * 60 * 60 * 1000;
const now = new Date('2026-12-19T15:00:00Z');
const on = highlightDeadlineConfig({
  prazoAtivo: true,
  diasIniciais: 7,
  videosReativar: 3,
  diasReativar: 5,
  diasPorVideo: 1,
  videosPorDia: 2,
});
const ads = { ativo: true };
const partner = (extra: Record<string, unknown> = {}) => ({ idAutor: 'p1', exibir: 'true', ...extra });

test('config: sem o doc = desligado com os padrões; fora da faixa = padrão', () => {
  assert.deepEqual(highlightDeadlineConfig(undefined), { enabled: false, ...HIGHLIGHT_DEADLINE_DEFAULTS });
  const config = highlightDeadlineConfig({ prazoAtivo: true, diasIniciais: 61, videosReativar: 0, diasPorVideo: 2 });
  assert.equal(config.enabled, true);
  assert.equal(config.initialDays, 7);
  assert.equal(config.reactivateVideos, 3);
  assert.equal(config.daysPerVideo, 2);
});

test('deadlineJustEnabled: só na passagem de desligado para ligado', () => {
  assert.equal(deadlineJustEnabled(undefined, { prazoAtivo: true }), true);
  assert.equal(deadlineJustEnabled({ prazoAtivo: false }, { prazoAtivo: true }), true);
  assert.equal(deadlineJustEnabled({ prazoAtivo: true }, { prazoAtivo: true, diasIniciais: 3 }), false);
  assert.equal(deadlineJustEnabled({ prazoAtivo: true }, { prazoAtivo: false }), false);
});

test('prazo inicial: só destaque de parceiro, sem exibeAte e com o prazo ligado', () => {
  assert.equal(initialDeadline(partner(), on, now)?.getTime(), now.getTime() + 7 * DAY);
  assert.equal(initialDeadline({ exibir: 'true' }, on, now), null, 'do admin');
  assert.equal(initialDeadline(partner({ exibeAte: new Date(now.getTime() + DAY) }), on, now), null, 'já tem');
  assert.equal(initialDeadline(partner(), highlightDeadlineConfig({ prazoAtivo: false }), now), null, 'desligado');
  assert.equal(initialDeadline(undefined, on, now), null);
});

test('vencimento: exibir "true" com o exibeAte passado (Timestamp ou Date)', () => {
  const past = { toMillis: () => now.getTime() - 1 };
  assert.equal(shouldExpire(partner({ exibeAte: past }), now), true);
  assert.equal(shouldExpire(partner({ exibeAte: now }), now), true, 'no limite vence');
  assert.equal(shouldExpire(partner({ exibeAte: new Date(now.getTime() + 1) }), now), false);
  assert.equal(shouldExpire(partner({ exibir: 'false', exibeAte: past }), now), false, 'já oculto');
  assert.equal(shouldExpire(partner(), now), false, 'sem prazo');
  assert.deepEqual(expireUpdate(), { exibir: 'false', vencido: true });
  assert.equal(isExpired({ vencido: true }, now), true);
  assert.equal(isExpired(partner({ exibeAte: past }), now), true);
  assert.equal(isExpired(partner({ exibeAte: new Date(now.getTime() + DAY) }), now), false);
});

test('vídeo no ar: +diasPorVideo no exibeAte', () => {
  const until = new Date(now.getTime() + 3 * DAY);
  const result = highlightVideoUpdate(partner({ exibeAte: until }), on, now);
  assert.equal(result.reactivated, false);
  assert.equal((result.fields.exibeAte as Date).getTime(), until.getTime() + DAY);
  assert.deepEqual(Object.keys(result.fields), ['exibeAte']);
});

test('vídeo vencido: conta o progresso e, no N-ésimo, reativa por diasReativar', () => {
  const expired = partner({ exibir: 'false', vencido: true, exibeAte: new Date(now.getTime() - DAY) });
  assert.deepEqual(highlightVideoUpdate(expired, on, now), { fields: { videosReativar: 1 }, reactivated: false });
  assert.deepEqual(highlightVideoUpdate({ ...expired, videosReativar: 1 }, on, now), {
    fields: { videosReativar: 2 },
    reactivated: false,
  });
  const last = highlightVideoUpdate({ ...expired, videosReativar: 2 }, on, now);
  assert.equal(last.reactivated, true);
  assert.equal((last.fields.exibeAte as Date).getTime(), now.getTime() + 5 * DAY);
  assert.equal(last.fields.exibir, 'true');
  assert.equal(last.fields.vencido, false);
  assert.equal(last.fields.videosReativar, 0);
});

test('recusas: desligado, sem usuário, sem destaque, não dono e limite do dia', () => {
  const highlight = partner({ exibeAte: new Date(now.getTime() + DAY) });
  assert.equal(highlightVideoRefusal('p1', ads, on, highlight, undefined, now), null);
  assert.equal(highlightVideoRefusal('p1', { ativo: false }, on, highlight, undefined, now), 'desligado');
  assert.equal(
    highlightVideoRefusal('p1', ads, highlightDeadlineConfig({ prazoAtivo: false }), highlight, undefined, now),
    'desligado',
  );
  assert.equal(highlightVideoRefusal('', ads, on, highlight, undefined, now), 'sem_usuario');
  assert.equal(highlightVideoRefusal('p1', ads, on, undefined, undefined, now), 'sem_destaque');
  assert.equal(highlightVideoRefusal('p1', ads, on, { exibir: 'true' }, undefined, now), 'sem_destaque', 'do admin');
  assert.equal(highlightVideoRefusal('p2', ads, on, highlight, undefined, now), 'nao_dono');
  // 2026-12-19 12:00 em Brasília.
  const today = { videosDestaqueDia: { dia: '2026-12-19', qtd: 2 } };
  assert.equal(highlightVideoRefusal('p1', ads, on, highlight, today, now), 'limite_dia');
  const yesterday = { videosDestaqueDia: { dia: '2026-12-18', qtd: 2 } };
  assert.equal(highlightVideoRefusal('p1', ads, on, highlight, yesterday, now), null);
  // Os vídeos do álbum não contam no limite do destaque.
  assert.equal(highlightVideoRefusal('p1', ads, on, highlight, { videosDia: { dia: '2026-12-19', qtd: 9 } }, now), null);
});

test('missingDeadlines: só os de parceiro sem exibeAte, com o prazo ligado', () => {
  const docs = [
    { id: 'dest0_p1', data: { idAutor: 'p1', exibir: 'true' } },
    { id: 'dest1_p1', data: { idAutor: 'p1', exibir: 'false' } },
    { id: 'dest0_p2', data: { idAutor: 'p2', exibeAte: new Date(now.getTime() + DAY) } },
    { id: 'admin1', data: { exibir: 'true' } },
    { id: 'blank', data: { idAutor: '  ' } },
  ];
  const missing = missingDeadlines(docs, on, now);
  assert.deepEqual(
    missing.map((item) => item.id),
    ['dest0_p1', 'dest1_p1'],
  );
  assert.equal(missing[0].until.getTime(), now.getTime() + 7 * DAY);
  assert.deepEqual(missingDeadlines(docs, highlightDeadlineConfig({ prazoAtivo: false }), now), []);
  assert.deepEqual(missingDeadlines([], on, now), []);
});

test('aviso do prazo: penúltimo (faltam 2) e último dia (falta 1), como o app conta', () => {
  const at = (hours: number) => ({ idAutor: 'p1', exibir: 'true', exibeAte: new Date(now.getTime() + hours * 3600 * 1000) });
  assert.equal(daysLeftOf(at(47), now), 2);
  assert.equal(expiryReminderDay(at(49), now), null);
  assert.equal(expiryReminderDay(at(47), now), 2);
  assert.equal(expiryReminderDay(at(24.5), now), 2);
  assert.equal(expiryReminderDay(at(24), now), 1);
  assert.equal(expiryReminderDay(at(1), now), 1);
  assert.equal(expiryReminderDay(at(-1), now), null);
  // Oculto, vencido, do admin (sem autor) ou sem prazo: nada.
  assert.equal(expiryReminderDay({ ...at(10), exibir: 'false' }, now), null);
  assert.equal(expiryReminderDay({ ...at(10), vencido: true }, now), null);
  assert.equal(expiryReminderDay({ ...at(10), idAutor: '' }, now), null);
  assert.equal(expiryReminderDay({ idAutor: 'p1', exibir: 'true' }, now), null);
  assert.equal(expiryReminderDay(undefined, now), null);
});

test('aviso do prazo: só das 8h às 22h de Brasília', () => {
  assert.equal(reminderHoursOpen(new Date('2026-12-19T10:59:00Z')), false); // 7h59
  assert.equal(reminderHoursOpen(new Date('2026-12-19T11:00:00Z')), true); // 8h
  assert.equal(reminderHoursOpen(new Date('2026-12-20T00:59:00Z')), true); // 21h59
  assert.equal(reminderHoursOpen(new Date('2026-12-20T01:00:00Z')), false); // 22h
});

test('aviso do prazo: mensagem para o dono que abre o detalhe do destaque', () => {
  const two = highlightExpiryMessage('p1', 'dest0_p1', 'Loja do Zé', 2);
  assert.equal(two.tipo, 'destaque_prazo');
  assert.deepEqual(two.alvo, { topic: 'usuario_p1' });
  assert.equal(two.aba, 'parceiro');
  assert.deepEqual(two.abrir, { tela: 'destaque', id: 'dest0_p1' });
  assert.match(two.titulo, /sai amanhã/);
  assert.match(two.corpo, /"Loja do Zé" fica no carrossel até amanhã\. Toque para renovar\./);
  const one = highlightExpiryMessage('p1', 'dest0_p1', '', 1);
  assert.match(one.titulo, /Último dia/);
  assert.match(one.corpo, /^Seu destaque fica no carrossel só até hoje/);
});
