import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  ALL_TEMPLATES,
  fillTemplate,
  isMatchOver,
  liveCardStatusOf,
  liveCardStatusUpdate,
  liveClockChanged,
  liveClockOf,
  liveNewsId,
  matchReopened,
  reopenPlan,
  reopenWrite,
  resultAction,
  recentDays,
  resultChanged,
  resultGroup,
  resultNews,
  resultTexts,
  shouldPostResult,
} from '../match_result';

const match = {
  timeC: 'Lava Jato',
  timeF: 'Volta',
  idTimeC: '1',
  idTimeF: '2',
  golTimeCasa: 3,
  golTimeFora: 1,
  data: '22/10',
  horario: '15:00',
  duracao: 90,
  id_campeonato: 7,
  local: 'Campo do Gralle',
  fk_competicao: 'Floresta',
  idRegiao: 'r1',
  gols: [
    { lado: 'casa', idJogador: 'dudu', jogador: 'Dudu' },
    { lado: 'casa', idJogador: 'dudu', jogador: 'Dudu' },
    { lado: 'casa', idJogador: '', jogador: '' },
    { lado: 'fora', idJogador: 'ana', jogador: 'Ana' },
  ],
};

test('pelo menos 50 títulos e 50 textos', () => {
  const count = (group: Record<string, string[]>) => Object.values(group).reduce((n, list) => n + list.length, 0);
  assert.ok(count(ALL_TEMPLATES.titles) >= 50);
  assert.ok(count(ALL_TEMPLATES.descriptions) >= 50);
});

test('grupo do resultado: vitória, goleada, empate e 0 × 0', () => {
  assert.equal(resultGroup(2, 1), 'vitoria');
  assert.equal(resultGroup(0, 2), 'vitoria');
  assert.equal(resultGroup(4, 1), 'goleada');
  assert.equal(resultGroup(2, 2), 'empate');
  assert.equal(resultGroup(0, 0), 'zero');
});

test('toda frase fica preenchida (nenhuma chave sobra)', () => {
  const vars = { vencedor: 'A', perdedor: 'B', gv: 2, gp: 1, casa: 'A', fora: 'B', gc: 1, gf: 1, total: 2 };
  for (const group of [ALL_TEMPLATES.titles, ALL_TEMPLATES.descriptions]) {
    for (const list of Object.values(group)) {
      for (const template of list) assert.doesNotMatch(fillTemplate(template, vars), /\{\w+\}/, template);
    }
  }
});

test('texto: frase estável pelo id + gols, competição e local', () => {
  const first = resultTexts(match, 'm1', 'Copa Verde');
  assert.deepEqual(resultTexts(match, 'm1', 'Copa Verde'), first);
  assert.match(first.descricao, /Gols: Dudu \(2\) · Ana/);
  assert.match(first.descricao, /Competição: Copa Verde/);
  assert.match(first.descricao, /Local: Campo do Gralle/);
  // Goleada (3 × 0 seria goleada; 3 × 1 é vitória): vencedor no texto.
  assert.match(first.titulo + first.descricao, /Lava Jato/);
  const friendly = resultTexts({ ...match, id_campeonato: 0 }, 'm1');
  assert.match(friendly.descricao, /Amistoso/);
});

test('campos do card', () => {
  const news = resultNews(match, 'm1', '2026', { home: { crest: 'lj.png', color: '#00AA00' } });
  assert.equal(news.id, 'resultado_m1');
  assert.equal(news.tag, 'resultado');
  assert.equal(news.exibir, 'true');
  assert.equal(news.gol_time_casa, '3');
  assert.equal(news.escudo_casa, 'lj.png');
  assert.equal(news.escudo_fora, '');
  assert.equal(news.idRegiao, 'r1');
  assert.equal(news.id_partida, 'm1');
});

test('quando postar: depois do fim, encerrada na mão, nunca duas vezes', () => {
  // 15:00 Brasília + 90 min = 19:30 UTC.
  assert.equal(isMatchOver(match, '2026', new Date('2026-10-22T19:29:00Z')), false);
  assert.equal(isMatchOver(match, '2026', new Date('2026-10-22T19:30:00Z')), true);
  // Pausada até começar: não acabou, mesmo depois do horário + duração.
  assert.equal(isMatchOver({ ...match, status: 'aguardando' }, '2026', new Date('2026-10-22T23:00:00Z')), false);
  assert.equal(isMatchOver({ ...match, status: 'encerrada' }, '2026', new Date('2026-10-22T18:00:00Z')), true);
  // Em andamento/intervalo na mão: não acabou até o fim esperado + 30 min (19:30 + 30 UTC).
  assert.equal(isMatchOver({ ...match, status: 'andamento' }, '2026', new Date('2026-10-22T19:45:00Z')), false);
  assert.equal(isMatchOver({ ...match, status: 'intervalo' }, '2026', new Date('2026-10-22T19:45:00Z')), false);
  // Esquecida: acabou.
  assert.equal(isMatchOver({ ...match, status: 'andamento' }, '2026', new Date('2026-10-22T23:00:00Z')), true);
  assert.equal(shouldPostResult({ ...match, resultadoNoticia: 'resultado_m1' }, '2026', new Date('2026-10-23T00:00:00Z')), false);
});

test('placar ou gols mudaram', () => {
  assert.equal(resultChanged(match, { ...match }), false);
  assert.equal(resultChanged(match, { ...match, golTimeFora: 2 }), true);
  assert.equal(resultChanged(match, { ...match, gols: [] }), true);
});

test('dias recentes em Brasília', () => {
  // 02h UTC do dia 23 ainda é dia 22 em Brasília.
  assert.deepEqual(recentDays(new Date('2026-10-23T02:00:00Z')), ['22/10', '21/10']);
});

test('card de resultado aparece no feed de cada região envolvida', () => {
  const base = { timeC: 'Alfa', timeF: 'Beta', golTimeCasa: 1, golTimeFora: 0, idRegiao: 'r1', fk_competicao: 'Centro' };
  const between = resultNews({ ...base, idsRegioes: ['r2', 'r3', 'r1', 'r2'] }, 'm1', '2026');
  assert.deepEqual(between.idsRegioes, ['r2', 'r3', 'r1']);
  assert.equal(between.idRegiao, 'r1');
  assert.equal('idsRegioes' in resultNews(base, 'm1', '2026'), false);
});

test('card ao vivo: fase da partida e o título do app antigo', () => {
  const match = { timeC: 'Leões', timeF: 'Tigres', golTimeCasa: 2, golTimeFora: '1' };
  assert.equal(liveNewsId('m1'), 'aovivo_m1');
  assert.deepEqual(liveCardStatusUpdate('encerrada', match), {
    status_partida: 'encerrada',
    relogio: { data: '', horario: '', duracao: 90, status: '' },
    titulo: 'Leões 2 × 1 Tigres · fim de jogo',
  });
  assert.equal(liveCardStatusUpdate('intervalo', match).titulo, 'Leões 2 × 1 Tigres · intervalo');
  assert.equal(liveCardStatusUpdate('andamento', match).status_partida, 'andamento');
  assert.equal(liveCardStatusOf('intervalo'), 'intervalo');
  assert.equal(liveCardStatusOf('aguardando'), null);
  assert.equal(liveCardStatusOf(undefined), null);
});

test('card ao vivo: relógio copiado da partida e o que muda o minuto', () => {
  const started = { toMillis: () => 1000 };
  const match = { data: '18/11', horario: '16:00', duracao: '70', status: 'andamento', inicioEm: started, golTimeCasa: 1 };
  assert.deepEqual(liveClockOf(match), {
    data: '18/11',
    horario: '16:00',
    duracao: 70,
    status: 'andamento',
    inicioEm: started,
  });
  assert.equal(liveClockOf({}).duracao, 90);
  assert.equal(liveClockChanged(match, { ...match, inicioEm: { toMillis: () => 2000 } }), true);
  assert.equal(liveClockChanged(match, { ...match, horario: '16:15' }), true);
  assert.equal(liveClockChanged(match, { ...match, segundoTempoEm: started }), true);
  assert.equal(liveClockChanged(match, { ...match, duracao: '80' }), true);
  assert.equal(liveClockChanged(match, { ...match, golTimeCasa: 2, votacao: 'true' }), false);
  assert.equal(liveClockChanged(match, { ...match, inicioEm: { toMillis: () => 1000 } }), false);
  // "Começou há X minutos": o ajuste vai junto e muda o relógio do feed.
  const late = { ...match, inicioAjusteMin: 20, segundoTempoAjusteMin: 0 };
  assert.equal(liveClockOf(late).inicioAjusteMin, 20);
  assert.equal('segundoTempoAjusteMin' in liveClockOf(late), false);
  assert.equal(liveClockChanged(match, late), true);
});

test('card de resultado da partida de teste também é de teste', () => {
  const base = { timeC: 'A', timeF: 'B', golTimeCasa: 1, golTimeFora: 0, fk_competicao: 'Floresta' };
  assert.equal(resultNews({ ...base, teste: true }, 'm1', '2026').teste, true);
  assert.equal('teste' in resultNews(base, 'm1', '2026'), false);
});

test('início manual pendente: o horário não encerra (sem card de resultado); iniciada segue o relógio', () => {
  const manual = { ...match, inicioManual: true };
  assert.equal(isMatchOver(manual, '2026', new Date('2026-10-22T23:00:00Z')), false);
  assert.equal(isMatchOver(manual, '2026', new Date('2026-10-25T12:00:00Z')), false);
  assert.equal(shouldPostResult(manual, '2026', new Date('2026-10-25T12:00:00Z')), false);
  assert.equal(isMatchOver({ ...manual, status: 'encerrada' }, '2026', new Date('2026-10-22T18:00:00Z')), true);
  // Iniciada às 16:00 (19:00 UTC), 90 min, esquecida: encerra 30 min depois do fim real (20:30 + 30 UTC).
  const started = { ...manual, status: 'andamento', inicioEm: { toDate: () => new Date('2026-10-22T19:00:00Z') } };
  assert.equal(isMatchOver(started, '2026', new Date('2026-10-22T20:59:00Z')), false);
  assert.equal(isMatchOver(started, '2026', new Date('2026-10-22T21:00:00Z')), true);
  // O relógio do card ao vivo leva a chave.
  assert.equal(liveClockOf(manual).inicioManual, true);
  assert.equal('inicioManual' in liveClockOf(match), false);
  assert.equal(liveClockChanged(match, manual), true);
});

const at = (iso: string) => ({ toDate: () => new Date(iso), toMillis: () => new Date(iso).getTime() });

test('encerrada com o resultado já postado pelo relógio: passagem final (card ao vivo em FIM)', () => {
  const clockFinished = { data: '28/11', horario: '16:00', resultadoNoticia: 'resultado_m1' };
  // Sem iniciar, o admin encerra direto: 'final' (card ao vivo + bolão/tabela pelo placar final).
  assert.equal(resultAction(clockFinished, { ...clockFinished, status: 'encerrada', golTimeCasa: 2 }), 'final');
  // Sem card ainda: posta.
  assert.equal(resultAction({ status: 'andamento' }, { status: 'encerrada' }), 'post');
  // Placar corrigido depois de encerrada: atualiza.
  const closed = { ...clockFinished, status: 'encerrada' };
  assert.equal(resultAction(closed, { ...closed, golTimeCasa: 1 }), 'update');
  assert.equal(resultAction(closed, closed), null);
});

test('reabre a partida terminada pelo relógio quando começa de verdade', () => {
  const clockFinished = { data: '28/11', horario: '16:00', resultadoNoticia: 'resultado_m1' };
  assert.equal(matchReopened(clockFinished, { ...clockFinished, status: 'andamento', inicioEm: at('2026-11-28T20:00:00Z') }), true);
  assert.equal(matchReopened(clockFinished, { ...clockFinished, status: 'intervalo' }), true);
  assert.equal(matchReopened(clockFinished, { ...clockFinished, status: 'aguardando' }), true);
  assert.equal(matchReopened(clockFinished, { ...clockFinished, inicioEm: at('2026-11-28T20:00:00Z') }), true);
  assert.equal(resultAction(clockFinished, { ...clockFinished, status: 'andamento' }), 'reopen');
  // Encerrada antes (o admin voltando a partida): não reabre o resultado.
  const closed = { ...clockFinished, status: 'encerrada' };
  assert.equal(matchReopened(closed, { ...closed, status: 'andamento' }), false);
  // Sem resultado: nada a desfazer; sem mudança de status/início: nada.
  assert.equal(matchReopened({}, { status: 'andamento' }), false);
  const running = { ...clockFinished, status: 'andamento', inicioEm: at('2026-11-28T20:00:00Z') };
  assert.equal(matchReopened(running, { ...running, golTimeCasa: 1 }), false);
  // Depois da reabertura (sem `resultadoNoticia`), a própria gravação não reabre de novo.
  const { resultadoNoticia: _r, ...reopened } = running;
  assert.equal(matchReopened(running, reopened), false);
});

test('reabertura: o card de votação postado antes do início sai e a votação que ele abriu fecha', () => {
  assert.deepEqual(reopenPlan({ votacaoNoticia: 'votacao_m1', votacao: 'true' }), { voteCard: 'votacao_m1', closeVoting: true });
  assert.deepEqual(reopenPlan({ votacaoNoticia: 'votacao_m1', votacao: 'false' }), { voteCard: 'votacao_m1', closeVoting: false });
  assert.deepEqual(reopenPlan({ votacao: 'true' }), { voteCard: null, closeVoting: false });
  // A gravação da reabertura (`reabertaEm` novo) é reconhecida (sem push de votação encerrada).
  assert.equal(reopenWrite({}, { reabertaEm: at('2026-11-28T20:00:00Z') }), true);
  const done = { reabertaEm: at('2026-11-28T20:00:00Z') };
  assert.equal(reopenWrite(done, { ...done, votacao: 'false' }), false);
});
