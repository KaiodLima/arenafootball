import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  candidateOf,
  electBestPlayer,
  isManualBestPlayer,
  manualBestPlayerChange,
  participantNames,
  rulesOf,
  shouldRecordBestPlayer,
  voteOf,
  votingJustClosed,
} from '../best_player';

const rules = { minVotes: 3, minPercent: 35 };
const candidates = [
  candidateOf('p1', { nome: 'Kaio', idTime: 't1', idUsuario: 'u1' }),
  candidateOf('p2', { nome: 'Dudu', idTime: 't2' }),
  candidateOf('p3', { nome: 'Kaio', idTime: 't9' }),
];
const votes = (list: [string, string, string][]) => list.map(([voter, nome, idTime]) => voteOf(voter, { nome, idTime }));

test('elege o mais votado e acha o atleta pelo nome e time', () => {
  const best = electBestPlayer(
    votes([['a', 'Kaio', 't1'], ['b', 'Kaio', 't1'], ['c', 'Dudu', 't2']]),
    candidates,
    rules,
  );
  assert.deepEqual(best, { nome: 'Kaio', idJogador: 'p1', idTime: 't1', votos: 2, percentual: 67 });
});

test('sem o mínimo de votos, empate ou sem a % mínima: sem eleito', () => {
  assert.equal(electBestPlayer(votes([['a', 'Kaio', 't1'], ['b', 'Kaio', 't1']]), candidates, rules), null);
  assert.equal(
    electBestPlayer(votes([['a', 'Kaio', 't1'], ['b', 'Dudu', 't2'], ['c', 'Kaio', 't1'], ['d', 'Dudu', 't2']]), candidates, rules),
    null,
  );
  const spread = votes([['a', 'Kaio', 't1'], ['b', 'Dudu', 't2'], ['c', 'X', 't3'], ['d', 'Y', 't4'], ['e', 'Z', 't5'], ['f', 'Kaio', 't1']]);
  assert.equal(electBestPlayer(spread, candidates, rules), null);
});

test('voto no próprio atleta não conta', () => {
  const best = electBestPlayer(
    votes([['u1', 'Kaio', 't1'], ['a', 'Dudu', 't2'], ['b', 'Dudu', 't2'], ['c', 'Kaio', 't1']]),
    candidates,
    rules,
  );
  assert.equal(best?.nome, 'Dudu');
});

test('regras do config e padrões; fechamento da votação', () => {
  assert.deepEqual(rulesOf(undefined), { minVotes: 20, minPercent: 35 });
  assert.deepEqual(rulesOf({ minVotos: 5, percentualMinimo: 50 }), { minVotes: 5, minPercent: 50 });
  assert.equal(votingJustClosed({ votacao: 'true' }, { votacao: 'false' }), true);
  assert.equal(votingJustClosed({ votacao: 'false' }, { votacao: 'false' }), false);
});

test('craque: só quem participou da partida (súmula) recebe voto que conta', () => {
  const match = {
    idTimeC: 't1',
    idTimeF: 't2',
    escalacao: {
      casa: [
        { idJogador: 'p1', jogador: 'Kaio', titular: true },
        { idJogador: 'p2', jogador: 'Banco', titular: false },
        { idJogador: 'p3', jogador: 'Rui', titular: false },
      ],
      fora: [],
    },
    substituicoes: [{ lado: 'casa', entra: 'Rui', sai: 'Kaio' }],
    gols: [{ lado: 'casa', jogador: 'Kaio', assistencia: 'Garçom' }],
    cartoes: [{ lado: 'fora', jogador: 'Dudu' }],
  };
  const participants = participantNames(match);
  assert.deepEqual([...(participants.home ?? [])].sort(), ['garçom', 'kaio', 'rui']);
  // Visitante sem escalação: nulo (todos valem).
  assert.equal(participants.away, null);

  const rules = { minVotes: 2, minPercent: 35 };
  const ballots = [
    voteOf('a', { nome: 'Banco', idTime: 't1' }),
    voteOf('b', { nome: 'Banco', idTime: 't1' }),
    voteOf('c', { nome: 'Banco', idTime: 't1' }),
    voteOf('d', { nome: 'Rui', idTime: 't1' }),
    voteOf('e', { nome: 'Rui', idTime: 't1' }),
  ];
  // Sem a regra, o reserva que não entrou venceria; com ela, os votos dele não contam.
  assert.equal(electBestPlayer(ballots, [], rules)?.nome, 'Banco');
  assert.equal(electBestPlayer(ballots, [], rules, participants)?.nome, 'Rui');
});

test('participantes: cobrador do pênalti perdido e o goleiro que defendeu', () => {
  const match = {
    escalacao: {
      casa: [{ idJogador: 'p1', jogador: 'Kaio', titular: true }],
      fora: [{ idJogador: 'g1', jogador: 'Goleiro', titular: false }],
    },
    penaltisPerdidos: [
      { lado: 'casa', jogador: 'Banco', motivo: 'fora' },
      { lado: 'fora', jogador: 'Dudu', motivo: 'defendido', goleiro: 'Kaio' },
      { lado: 'casa', jogador: 'Rui', motivo: 'defendido', goleiro: 'Goleiro' },
    ],
  };
  const participants = participantNames(match);
  assert.deepEqual([...(participants.home ?? [])].sort(), ['banco', 'kaio', 'rui']);
  assert.deepEqual([...(participants.away ?? [])].sort(), ['dudu', 'goleiro']);
});

test('craque manual: reconhece, detecta a escolha e o desfazer', () => {
  const manual = { craque: { nome: 'Kaio', idJogador: 'p1', idTime: 't1', votos: 2, percentual: 40, manual: true } };
  const elected = { craque: { nome: 'Dudu', idJogador: 'p2', idTime: 't2', votos: 9, percentual: 60 } };
  assert.equal(isManualBestPlayer(manual), true);
  assert.equal(isManualBestPlayer(elected), false);
  assert.equal(isManualBestPlayer({}), false);
  assert.equal(manualBestPlayerChange({}, manual), 'set');
  assert.equal(manualBestPlayerChange(elected, manual), 'set');
  assert.equal(manualBestPlayerChange(manual, manual), null);
  assert.equal(
    manualBestPlayerChange(manual, { craque: { ...manual.craque, idJogador: 'p3', nome: 'Rui' } }),
    'set',
  );
  assert.equal(manualBestPlayerChange(manual, {}), 'cleared');
  // "Definir craque" de novo com o mesmo atleta (nova hora da escolha): regrava o card.
  const at = (ms: number) => ({ toMillis: () => ms });
  const savedAt = { craque: { ...manual.craque, definidoEm: at(1000) } };
  assert.equal(manualBestPlayerChange(savedAt, { craque: { ...manual.craque, definidoEm: at(2000) } }), 'set');
  assert.equal(manualBestPlayerChange(savedAt, { ...savedAt, votacao: 'false' }), null);
  // A gravação do eleito pelo recordBestPlayer não dispara nada.
  assert.equal(manualBestPlayerChange({}, elected), null);
});

test('craque manual: o recordBestPlayer não sobrescreve e reapura ao desfazer', () => {
  const manual = { craque: { nome: 'Kaio', idJogador: 'p1', manual: true } };
  // Escolher com a votação aberta fecha a votação na mesma gravação: não apura pelos votos.
  assert.equal(shouldRecordBestPlayer({ votacao: 'true' }, { votacao: 'false', ...manual }), false);
  // Votação fechou sem manual: apura como sempre.
  assert.equal(shouldRecordBestPlayer({ votacao: 'true' }, { votacao: 'false' }), true);
  // Desfeito com a votação fechada: apura de novo pelos votos.
  assert.equal(shouldRecordBestPlayer({ votacao: 'false', ...manual }, { votacao: 'false' }), true);
  // Desfeito com a votação aberta: a votação segue, apura quando fechar.
  assert.equal(shouldRecordBestPlayer({ votacao: 'true', ...manual }, { votacao: 'true' }), false);
  // Nada mudou.
  assert.equal(shouldRecordBestPlayer({ votacao: 'false' }, { votacao: 'false' }), false);
});
