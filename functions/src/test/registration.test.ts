import assert from 'node:assert/strict';
import { test } from 'node:test';
import { REGISTRATION_REWARD_PREFIX, rewardKind, rewardTargetId } from '../ad_reward';
import { METRIC_KEYS } from '../achievements';
import { registrationPhotoPath } from '../account_cleanup';
import {
  DEFAULT_ENABLED,
  newsMessage,
  registrationAdminMessage,
  registrationAnswerMessage,
  registrationPushTitle,
} from '../messages';
import {
  answeredStatus,
  freedSlot,
  hasFreeSlot,
  initialStatus,
  metricDelta,
  nextInLine,
  registrationConfig,
  registrationOpen,
  registrationOrder,
  registrationTallyDoc,
  registrationVideoRefusal,
  statusOf,
} from '../registration';
import { newsPageData } from '../share_page';

const now = new Date('2026-12-18T12:00:00Z');
const ts = (date: Date) => ({ toMillis: () => date.getTime() });

const event = (extra: Record<string, unknown> = {}, config: Record<string, unknown> = {}) => ({
  tag: 'inscricao',
  titulo: 'Copa Açaí de Futsal Sub 14',
  fk_competicao: 'Floresta',
  exibir: 'true',
  inscricao: {
    faixa: 'Sub 14',
    vagas: 2,
    encerraEm: ts(new Date('2026-12-20T00:00:00Z')),
    requisitos: { videos: 2, perfilCompleto: true },
    ...config,
  },
  ...extra,
});

test('rewardKind: inscricao:<id> = inscrição; os tipos antigos seguem', () => {
  assert.equal(rewardKind(`${REGISTRATION_REWARD_PREFIX}n1`), 'inscricao');
  assert.equal(rewardKind('troca:ev1'), 'troca');
  assert.equal(rewardKind('ev1'), 'pacote');
  assert.equal(rewardTargetId('inscricao:n1'), 'n1');
  assert.equal(rewardTargetId('troca:ev1'), 'ev1');
  assert.equal(rewardTargetId('ev1'), 'ev1');
});

test('config do evento: vagas, vídeos (até 10), encerramento; outra tag = nula', () => {
  assert.deepEqual(registrationConfig(event()), {
    slots: 2,
    videos: 2,
    closed: false,
    closesAt: new Date('2026-12-20T00:00:00Z').getTime(),
  });
  assert.equal(registrationConfig(event({}, { requisitos: { videos: 40 } }))?.videos, 10);
  assert.equal(registrationConfig(event({}, { vagas: -3 }))?.slots, 0);
  assert.equal(registrationConfig({ tag: 'evento' }), null);
  assert.equal(registrationConfig(undefined), null);
});

test('aberto: sem "encerrado" e antes do prazo', () => {
  const config = registrationConfig(event())!;
  assert.equal(registrationOpen(config, now), true);
  assert.equal(registrationOpen(config, new Date('2026-12-21T00:00:00Z')), false);
  assert.equal(registrationOpen(registrationConfig(event({}, { encerrado: true }))!, now), false);
  assert.equal(registrationOpen(registrationConfig(event({}, { encerraEm: null }))!, now), true);
});

test('vídeo da inscrição: anúncios ligados, evento aberto e só até os vídeos pedidos', () => {
  const ads = { ativo: true };
  assert.equal(registrationVideoRefusal('u1', ads, event(), undefined, now), null);
  assert.equal(registrationVideoRefusal('u1', ads, event(), { videos: 1 }, now), null);
  assert.equal(registrationVideoRefusal('u1', ads, event(), { videos: 2 }, now), 'completo');
  assert.equal(registrationVideoRefusal('u1', { ativo: false }, event(), undefined, now), 'desligado');
  assert.equal(registrationVideoRefusal('', ads, event(), undefined, now), 'sem_usuario');
  assert.equal(registrationVideoRefusal('u1', ads, undefined, undefined, now), 'sem_evento');
  assert.equal(registrationVideoRefusal('u1', ads, { tag: 'evento' }, undefined, now), 'sem_evento');
  assert.equal(registrationVideoRefusal('u1', ads, event({}, { encerrado: true }), undefined, now), 'encerrado');
  // Sem o vídeo do álbum ligado também conta (só `ativo`).
  assert.equal(registrationVideoRefusal('u1', { ativo: true, videoPacote: false }, event(), undefined, now), null);
});

test('status inicial: pendente com vaga; espera com as vagas cheias; sem limite, sempre pendente', () => {
  assert.equal(initialStatus(2, 0), 'pendente');
  assert.equal(initialStatus(2, 1), 'pendente');
  assert.equal(initialStatus(2, 2), 'espera');
  assert.equal(initialStatus(2, 5), 'espera');
  assert.equal(initialStatus(0, 99), 'pendente');
});

test('ordem pela criação; sem a data, o reserva', () => {
  assert.equal(registrationOrder({ criadoEm: ts(now) }, 1), now.getTime());
  assert.equal(registrationOrder({}, 7), 7);
});

test('status: só os conhecidos', () => {
  assert.equal(statusOf({ status: 'aprovada' }), 'aprovada');
  assert.equal(statusOf({ status: 'qualquer' }), '');
  assert.equal(statusOf(undefined), '');
});

test('métrica: +1 ao aprovar, −1 ao deixar de estar aprovada (ou apagada)', () => {
  assert.equal(metricDelta({ status: 'pendente' }, { status: 'aprovada' }), 1);
  assert.equal(metricDelta({ status: 'aprovada' }, { status: 'rejeitada' }), -1);
  assert.equal(metricDelta({ status: 'aprovada' }, undefined), -1);
  assert.equal(metricDelta({ status: 'aprovada' }, { status: 'aprovada', motivo: 'x' }), 0);
  assert.equal(metricDelta(undefined, { nome: 'Ana' }), 0);
});

test('vaga liberada: pendente/aprovada que sai (rejeitada, espera ou apagada)', () => {
  assert.equal(freedSlot({ status: 'aprovada' }, { status: 'rejeitada' }), true);
  assert.equal(freedSlot({ status: 'pendente' }, undefined), true);
  assert.equal(freedSlot({ status: 'pendente' }, { status: 'espera' }), true);
  assert.equal(freedSlot({ status: 'pendente' }, { status: 'aprovada' }), false);
  assert.equal(freedSlot({ status: 'espera' }, undefined), false);
  assert.equal(freedSlot(undefined, { status: 'pendente' }), false);
});

test('próxima da espera: a mais antiga, depois pelo id', () => {
  assert.equal(
    nextInLine([
      { id: 'c', data: { status: 'espera', ordem: 30 } },
      { id: 'b', data: { status: 'espera', ordem: 10 } },
      { id: 'a', data: { status: 'espera', ordem: 10 } },
      { id: 'z', data: { status: 'pendente', ordem: 1 } },
    ]),
    'a',
  );
  assert.equal(nextInLine([]), null);
  assert.equal(hasFreeSlot(2, 1), true);
  assert.equal(hasFreeSlot(2, 2), false);
  assert.equal(hasFreeSlot(0, 50), true);
});

test('resposta do admin: só aprovada/rejeitada e quando o status muda', () => {
  assert.equal(answeredStatus({ status: 'pendente' }, { status: 'aprovada' }), 'aprovada');
  assert.equal(answeredStatus({ status: 'espera' }, { status: 'rejeitada' }), 'rejeitada');
  assert.equal(answeredStatus({ status: 'aprovada' }, { status: 'aprovada' }), null);
  assert.equal(answeredStatus({ status: 'espera' }, { status: 'pendente' }), null);
  assert.equal(answeredStatus(undefined, { status: 'aprovada' }), null);
});

test('contagem: por status e o total', () => {
  assert.deepEqual(registrationTallyDoc({ pendente: 3, aprovada: 2, espera: 1, rejeitada: 4 }), {
    total: 10,
    pendentes: 3,
    aprovadas: 2,
    espera: 1,
    rejeitadas: 4,
  });
  assert.deepEqual(registrationTallyDoc({}), { total: 0, pendentes: 0, aprovadas: 0, espera: 0, rejeitadas: 0 });
});

test('mensagens: admins na inscrição nova; o inscrito na resposta, com o motivo', () => {
  const admin = registrationAdminMessage(event(), 'n1', { nome: 'Davi' });
  assert.equal(admin?.tipo, 'inscricao');
  assert.equal(admin?.titulo, 'Nova inscrição: Copa Açaí de Futsal Sub 14');
  assert.deepEqual(admin?.alvo, { topic: 'admins' });
  assert.deepEqual(admin?.abrir, { tela: 'noticia', id: 'n1' });
  assert.equal(registrationAdminMessage(event(), 'n1', undefined), null);

  const approved = registrationAnswerMessage(event(), 'n1', 'u1', 'aprovada', { status: 'aprovada' });
  assert.equal(approved.tipo, 'inscricao_resposta');
  assert.equal(approved.titulo, '✅ Inscrição aprovada!');
  assert.deepEqual(approved.alvo, { topic: 'usuario_u1' });
  const rejected = registrationAnswerMessage(event(), 'n1', 'u1', 'rejeitada', { motivo: 'Fora da idade' });
  assert.match(rejected.corpo, /Motivo: Fora da idade/);
  assert.equal(DEFAULT_ENABLED.inscricao, true);
  assert.equal(DEFAULT_ENABLED.inscricao_resposta, true);
});

test('push do evento novo: "Inscrições abertas" e abre a notícia', () => {
  const message = newsMessage(event({ descricao: '' }), 'n1');
  assert.equal(message?.titulo, registrationPushTitle('Copa Açaí de Futsal Sub 14'));
  assert.equal(message?.corpo, 'Faça a sua inscrição no Arena Football');
  assert.deepEqual(message?.abrir, { tela: 'noticia', id: 'n1' });
});

test('página do link: "Inscrições abertas" com a faixa e a região', () => {
  const page = newsPageData(event());
  assert.equal(page.title, 'Inscrições abertas: Copa Açaí de Futsal Sub 14');
  assert.equal(page.kicker, 'Inscrições · Sub 14 · Floresta');
});

test('conquista: métrica inscricoes no servidor', () => {
  assert.ok((METRIC_KEYS as readonly string[]).includes('inscricoes'));
});

test('foto da inscrição: só a pasta inscricoes/ do bucket', () => {
  const url = (path: string, bucket = 'b1') =>
    `https://firebasestorage.googleapis.com/v0/b/${bucket}/o/${encodeURIComponent(path)}?alt=media`;
  assert.equal(registrationPhotoPath(url('inscricoes/n1/u1_1.jpg'), 'b1'), 'inscricoes/n1/u1_1.jpg');
  assert.equal(registrationPhotoPath(url('usuarios/u1.jpg'), 'b1'), null);
  assert.equal(registrationPhotoPath(url('inscricoes/n1/u1.jpg', 'outro'), 'b1'), null);
  assert.equal(registrationPhotoPath('', 'b1'), null);
});
