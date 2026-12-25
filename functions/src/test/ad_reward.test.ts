import assert from 'node:assert/strict';
import { createSign, generateKeyPairSync } from 'node:crypto';
import { test } from 'node:test';
import {
  DEFAULT_POINTS_VIDEOS_PER_DAY,
  DEFAULT_TRADE_VIDEOS_PER_DAY,
  DEFAULT_VIDEOS_PER_DAY,
  keysFromJson,
  nextVideoDay,
  parseRewardQuery,
  pointsRewardConfig,
  pointsVideoRefusal,
  rewardConfig,
  rewardKind,
  rewardRefusal,
  rewardTargetId,
  tradeRewardConfig,
  verifyRewardQuery,
  verifyRewardSignature,
  videosOn,
} from '../ad_reward';

const { privateKey, publicKey } = generateKeyPairSync('ec', { namedCurve: 'prime256v1' });
const pem = publicKey.export({ type: 'spki', format: 'pem' }).toString();

function signed(message: string): string {
  const signer = createSign('SHA256');
  signer.update(message);
  signer.end();
  return signer.sign(privateKey).toString('base64url');
}

const message =
  'ad_network=5450213213286189855&ad_unit=1234&custom_data=ev1&reward_amount=1&reward_item=pacotinho' +
  '&timestamp=1700000000000&transaction_id=tx123&user_id=u1';

test('parseRewardQuery separa a parte assinada e os campos', () => {
  const sig = signed(message);
  const parsed = parseRewardQuery(`${message}&signature=${sig}&key_id=42`);
  assert.ok(parsed);
  assert.equal(parsed.message, message);
  assert.equal(parsed.signature, sig);
  assert.equal(parsed.keyId, '42');
  assert.equal(parsed.transactionId, 'tx123');
  assert.equal(parsed.userId, 'u1');
  assert.equal(parsed.customData, 'ev1');
});

test('parseRewardQuery: teste de URL do console (sem assinatura) = nulo', () => {
  assert.equal(parseRewardQuery(''), null);
  assert.equal(parseRewardQuery('ad_network=1&transaction_id=t'), null);
});

test('verifyRewardSignature aceita a assinatura certa e recusa a alterada', () => {
  const sig = signed(message);
  assert.equal(verifyRewardSignature(message, sig, pem), true);
  assert.equal(verifyRewardSignature(message.replace('u1', 'u2'), sig, pem), false);
  assert.equal(verifyRewardSignature(message, sig, undefined), false);
  assert.equal(verifyRewardSignature(message, 'lixo', pem), false);
});

/** Query com o `custom_data` [data]: a assinada (decodificada) e a da URL (codificada, como o Google manda). */
function rewardUrl(data: string, sign: 'decoded' | 'raw' = 'decoded'): string {
  const plain = `ad_network=545&ad_unit=1234&custom_data=${data}&reward_amount=1&transaction_id=tx9&user_id=u1`;
  const encoded = plain.replace(`custom_data=${data}`, `custom_data=${encodeURIComponent(data)}`);
  return `${encoded}&signature=${signed(sign === 'decoded' ? plain : encoded)}&key_id=42`;
}

test('verifyRewardQuery: o AdMob assina a query decodificada (troca:, inscricao:, destaque: com o ":" em %3A)', () => {
  for (const data of ['troca:ev1', 'inscricao:not1', 'destaque:dest0_u1']) {
    const parsed = parseRewardQuery(rewardUrl(data));
    assert.ok(parsed);
    assert.equal(parsed.customData, data);
    assert.notEqual(parsed.message, parsed.decodedMessage);
    // O bug: conferir a crua recusava o vídeo da troca.
    assert.equal(verifyRewardSignature(parsed.message, parsed.signature, pem), false);
    assert.equal(verifyRewardQuery(parsed, pem), true, data);
  }
});

test('verifyRewardQuery: o id puro (pacotinho) e a assinatura sobre a crua seguem aceitos; a alterada não', () => {
  const plain = parseRewardQuery(rewardUrl('ev1'));
  assert.ok(plain);
  assert.equal(plain.message, plain.decodedMessage);
  assert.equal(verifyRewardQuery(plain, pem), true);
  const raw = parseRewardQuery(rewardUrl('troca:ev1', 'raw'));
  assert.ok(raw);
  assert.equal(verifyRewardQuery(raw, pem), true);
  const tampered = parseRewardQuery(rewardUrl('troca:ev1').replace('user_id=u1', 'user_id=u2'));
  assert.ok(tampered);
  assert.equal(verifyRewardQuery(tampered, pem), false);
  assert.equal(verifyRewardQuery(plain, undefined), false);
});

test('parseRewardQuery: % malformado não quebra (decodificada = a crua)', () => {
  const parsed = parseRewardQuery('custom_data=100%&transaction_id=t&signature=s&key_id=1');
  assert.ok(parsed);
  assert.equal(parsed.decodedMessage, parsed.message);
});

test('keysFromJson lê o formato do AdMob', () => {
  const keys = keysFromJson({ keys: [{ keyId: 3335741209, pem: 'PEM', base64: 'x' }, { keyId: 1 }] });
  assert.equal(keys.get('3335741209'), 'PEM');
  assert.equal(keys.size, 1);
  assert.equal(keysFromJson(null).size, 0);
});

test('rewardConfig: só com anúncios e vídeo ligados; limite 1 a 5', () => {
  assert.deepEqual(rewardConfig(undefined), { enabled: false, perDay: DEFAULT_VIDEOS_PER_DAY });
  assert.equal(rewardConfig({ ativo: true }).enabled, false);
  assert.equal(rewardConfig({ ativo: false, videoPacote: true }).enabled, false);
  assert.deepEqual(rewardConfig({ ativo: true, videoPacote: true, videosPorDia: 4 }), { enabled: true, perDay: 4 });
  assert.equal(rewardConfig({ ativo: true, videoPacote: true, videosPorDia: 9 }).perDay, DEFAULT_VIDEOS_PER_DAY);
});

test('limite do dia por Brasília e dia novo recomeça', () => {
  const config = { enabled: true, perDay: 2 };
  // 10/12 12:00 UTC = 09:00 em Brasília.
  const now = new Date(Date.UTC(2026, 11, 10, 12));
  assert.equal(rewardRefusal('u1', undefined, config, now), null);
  assert.equal(videosOn({ videosDia: { dia: '2026-12-10', qtd: 1 } }, '2026-12-10'), 1);
  assert.equal(rewardRefusal('u1', { videosDia: { dia: '2026-12-10', qtd: 1 } }, config, now), null);
  assert.equal(rewardRefusal('u1', { videosDia: { dia: '2026-12-10', qtd: 2 } }, config, now), 'limite_dia');
  assert.equal(rewardRefusal('u1', { videosDia: { dia: '2026-12-9', qtd: 5 } }, config, now), null);
  assert.equal(rewardRefusal('', undefined, config, now), 'sem_usuario');
  assert.equal(rewardRefusal('u1', undefined, { enabled: false, perDay: 2 }, now), 'desligado');
  assert.deepEqual(nextVideoDay({ videosDia: { dia: '2026-12-10', qtd: 1 } }, now), { dia: '2026-12-10', qtd: 2 });
  assert.deepEqual(nextVideoDay({ videosDia: { dia: '2026-12-9', qtd: 2 } }, now), { dia: '2026-12-10', qtd: 1 });
  // 02:00 UTC do dia 11 ainda é dia 10 em Brasília.
  assert.equal(nextVideoDay(undefined, new Date(Date.UTC(2026, 11, 11, 2))).dia, '2026-12-10');
});

test('rewardKind: troca:<evento> = troca; id puro = pacotinho (apps antigos)', () => {
  assert.equal(rewardKind('troca:ev1'), 'troca');
  assert.equal(rewardKind('ev1'), 'pacote');
  assert.equal(rewardKind(''), 'pacote');
});

test('rewardKind: transmissao:<partida> = vídeo da transmissão (sem prêmio)', () => {
  assert.equal(rewardKind('transmissao:m1'), 'transmissao');
});

test('rewardKind: falta:<uid> = vida extra do Desafio de Falta (sem prêmio no servidor)', () => {
  assert.equal(rewardKind('falta:u1'), 'falta');
});

test('tradeRewardConfig: só com anúncios e vídeo de troca ligados; limite 1 a 10', () => {
  assert.deepEqual(tradeRewardConfig(undefined), { enabled: false, perDay: DEFAULT_TRADE_VIDEOS_PER_DAY });
  assert.equal(tradeRewardConfig({ ativo: true, videoPacote: true }).enabled, false);
  assert.equal(tradeRewardConfig({ ativo: false, videoTroca: true }).enabled, false);
  assert.deepEqual(tradeRewardConfig({ ativo: true, videoTroca: true, trocasVideoPorDia: 7 }), { enabled: true, perDay: 7 });
  assert.equal(tradeRewardConfig({ ativo: true, videoTroca: true, trocasVideoPorDia: 11 }).perDay, DEFAULT_TRADE_VIDEOS_PER_DAY);
});

test('vídeo de troca tem o contador do dia próprio', () => {
  const config = { enabled: true, perDay: 1 };
  const now = new Date(Date.UTC(2026, 11, 10, 12));
  const referral = { videosDia: { dia: '2026-12-10', qtd: 5 }, videosTrocaDia: { dia: '2026-12-10', qtd: 1 } };
  assert.equal(rewardRefusal('u1', referral, config, now), 'limite_dia');
  assert.equal(rewardRefusal('u1', referral, config, now, 'videosTrocaDia'), 'limite_dia');
  assert.equal(rewardRefusal('u1', { videosDia: { dia: '2026-12-10', qtd: 5 } }, config, now, 'videosTrocaDia'), null);
  assert.equal(videosOn(referral, '2026-12-10', 'videosTrocaDia'), 1);
  assert.deepEqual(nextVideoDay(referral, now, 'videosTrocaDia'), { dia: '2026-12-10', qtd: 2 });
  assert.deepEqual(nextVideoDay(undefined, now, 'videosTrocaDia'), { dia: '2026-12-10', qtd: 1 });
});

test('rewardKind: os quatro tipos e o id do recibo sem o prefixo', () => {
  assert.equal(rewardKind('ev1'), 'pacote');
  assert.equal(rewardKind('troca:ev1'), 'troca');
  assert.equal(rewardKind('inscricao:n1'), 'inscricao');
  assert.equal(rewardKind('destaque:dest0_p1'), 'destaque');
  assert.equal(rewardTargetId('destaque:dest0_p1'), 'dest0_p1');
  assert.equal(rewardTargetId('inscricao:n1'), 'n1');
  assert.equal(rewardTargetId('troca:ev1'), 'ev1');
  assert.equal(rewardTargetId('ev1'), 'ev1');
});

test('vídeo de pontos: tipo, id e configuração', () => {
  assert.equal(rewardKind('pontos:ev1'), 'pontos');
  assert.equal(rewardTargetId('pontos:ev1'), 'ev1');
  assert.deepEqual(pointsRewardConfig(undefined), { enabled: false, perDay: DEFAULT_POINTS_VIDEOS_PER_DAY });
  assert.deepEqual(pointsRewardConfig({ ativo: true, videoPontos: true, pontosVideoPorDia: 5 }), {
    enabled: true,
    perDay: 5,
  });
  assert.equal(pointsRewardConfig({ ativo: false, videoPontos: true }).enabled, false);
  assert.equal(pointsRewardConfig({ ativo: true, videoPontos: true, pontosVideoPorDia: 11 }).perDay, 3);
});

test('vídeo de pontos: recusas', () => {
  const now = new Date('2026-12-24T15:00:00Z');
  const ads = { ativo: true, videoPontos: true, pontosVideoPorDia: 2 };
  const event = { ativo: true, pontosPorPacote: 2, pontosPorVideo: 5 };
  assert.equal(pointsVideoRefusal('u1', ads, event, {}, {}, now), null);
  assert.equal(pointsVideoRefusal('u1', undefined, event, {}, {}, now), 'desligado');
  assert.equal(pointsVideoRefusal('', ads, event, {}, {}, now), 'sem_usuario');
  assert.equal(pointsVideoRefusal('u1', ads, { ...event, ativo: false }, {}, {}, now), 'evento');
  assert.equal(pointsVideoRefusal('u1', ads, { ...event, pontosPorPacote: 0 }, {}, {}, now), 'evento');
  assert.equal(pointsVideoRefusal('u1', ads, { ...event, pontosPorVideo: 0 }, {}, {}, now), 'evento');
  assert.equal(pointsVideoRefusal('u1', ads, undefined, {}, {}, now), 'evento');
  assert.equal(pointsVideoRefusal('u1', ads, event, { completo: true }, {}, now), 'completo');
  const day = nextVideoDay({ videosPontosDia: nextVideoDay(undefined, now, 'videosPontosDia') }, now, 'videosPontosDia');
  assert.equal(day.qtd, 2);
  assert.equal(pointsVideoRefusal('u1', ads, event, {}, { videosPontosDia: day }, now), 'limite_dia');
  // Outro dia recomeça.
  assert.equal(pointsVideoRefusal('u1', ads, event, {}, { videosPontosDia: { dia: '2026-1-1', qtd: 9 } }, now), null);
});
