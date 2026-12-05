import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { deleteField, doc, setDoc, updateDoc } from 'firebase/firestore';

/** Pausar/retomar a votação do craque (`votacaoPausada`) e os votos durante a pausa. */
export default async function run(env, check) {
  const seed = (path, data) => env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), path), data));
  await seed('usuarios/admin', { idUsuario: 'admin', admin: true });
  await seed('campeonatos/c1', { titulo: 'Copa Verde', idRegiao: 'co', id_campeonato: 8, idOrganizador: 'org1' });
  await seed('campeonatos_org/c8', { idOrganizador: 'org1', idCampeonatoDoc: 'c1' });
  await seed('partidas2026/m1', {
    id_partida: 'm1', id_campeonato: 8, idTimeC: 't1', idTimeF: 't2', timeC: 'Leões', timeF: 'Tigres',
    votacao: 'true',
  });

  const org = env.authenticatedContext('org1').firestore();
  const fan = env.authenticatedContext('u2').firestore();
  const admin = env.authenticatedContext('admin').firestore();
  const vote = { nome: 'Ana', time: 'Leões', idTime: 't1' };

  await check('vota com a votação aberta', assertSucceeds(setDoc(doc(fan, 'partidas2026/m1/votos/u2'), vote)));
  await check('organizador pausa a votação', assertSucceeds(updateDoc(doc(org, 'partidas2026/m1'), { votacaoPausada: true })));
  await check('votar pausada é negado', assertFails(setDoc(doc(fan, 'partidas2026/m1/votos/u2'), { ...vote, nome: 'Bia' })));
  await check('admin grava voto mesmo pausada', assertSucceeds(setDoc(doc(admin, 'partidas2026/m1/votos/admin'), vote)));
  await check('pausa não-booleana recusada', assertFails(updateDoc(doc(org, 'partidas2026/m1'), { votacaoPausada: 'sim' })));
  await check('torcedor não grava a pausa', assertFails(updateDoc(doc(fan, 'partidas2026/m1'), { votacaoPausada: deleteField() })));
  await check('organizador retoma a votação', assertSucceeds(updateDoc(doc(org, 'partidas2026/m1'), { votacaoPausada: deleteField() })));
  await check('votar retomada é permitido', assertSucceeds(setDoc(doc(fan, 'partidas2026/m1/votos/u2'), { ...vote, nome: 'Bia' })));
  await check('torcedor não pausa', assertFails(updateDoc(doc(fan, 'partidas2026/m1'), { votacaoPausada: true })));
  await check('admin pausa', assertSucceeds(updateDoc(doc(admin, 'partidas2026/m1'), { votacaoPausada: true })));
}
