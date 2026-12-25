import assert from 'node:assert/strict';
import { test } from 'node:test';
import { ALL_TOPIC, newsMessage } from '../messages';

test('push do card do Desafio de Falta: para todos, com a frase, abre a notícia', () => {
  const message = newsMessage(
    {
      tag: 'desafio_falta',
      exibir: 'true',
      titulo: 'Desafio de Falta',
      descricao: 'Bata o seu recorde!',
      fk_competicao: 'Floresta',
      idRegiao: 'r1',
      idsRegioes: ['r1', 'r2'],
    },
    'dk1',
  );
  assert.equal(message?.titulo, '⚽ Desafio de Falta');
  assert.equal(message?.corpo, 'Bata o seu recorde!');
  assert.deepEqual(message?.alvo, { topic: ALL_TOPIC });
  assert.deepEqual(message?.abrir, { tela: 'noticia', id: 'dk1' });
});

test('push do card do Desafio de Falta: sem frase usa o convite; oculto não manda', () => {
  const base = { tag: 'desafio_falta', exibir: 'true', titulo: 'Desafio', fk_competicao: 'Floresta' };
  assert.equal(newsMessage(base)?.corpo, 'Jogue o Desafio de Falta no Arena Football');
  assert.equal(newsMessage({ ...base, exibir: 'false' }), null);
});
