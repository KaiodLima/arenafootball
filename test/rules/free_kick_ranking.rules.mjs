import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { Timestamp, deleteDoc, doc, getDoc, serverTimestamp, setDoc } from 'firebase/firestore';

/** Segunda 0h de Brasília (03:00 UTC) da semana de `now`. */
function weekStartOf(now) {
  const brasilia = new Date(now.getTime() - 3 * 3600 * 1000);
  const days = (brasilia.getUTCDay() + 6) % 7;
  const monday = Date.UTC(brasilia.getUTCFullYear(), brasilia.getUTCMonth(), brasilia.getUTCDate() - days);
  return new Date(monday + 3 * 3600 * 1000);
}

/** Ranking do Desafio de Falta (`ranking_falta/{uid}`): leitura pública, só o dono grava, com teto. */
export default async function run(env, check) {
  await env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), 'usuarios/admin'), { idUsuario: 'admin', admin: true }));
  const admin = env.authenticatedContext('admin').firestore();
  const owner = env.authenticatedContext('u1').firestore();
  const other = env.authenticatedContext('u2').firestore();
  const guest = env.unauthenticatedContext().firestore();
  const week = Timestamp.fromDate(weekStartOf(new Date()));
  const lastWeek = Timestamp.fromDate(new Date(weekStartOf(new Date()).getTime() - 7 * 86400 * 1000));
  const entry = (extra = {}) => ({
    uid: 'u1',
    nome: 'Fulano',
    urlImagem: '',
    idRegiao: 'r1',
    melhor: 1200,
    golsMelhor: 4,
    faseMelhor: 2,
    melhorEm: Timestamp.now(),
    inicioSemana: week,
    melhorSemana: 1200,
    golsSemana: 4,
    faseSemana: 2,
    melhorSemanaEm: Timestamp.now(),
    atualizadoEm: serverTimestamp(),
    ...extra,
  });
  const path = 'ranking_falta/u1';

  await check('o dono cria', assertSucceeds(setDoc(doc(owner, path), entry())));
  await check('convidado lê', assertSucceeds(getDoc(doc(guest, path))));
  await check('o dono melhora', assertSucceeds(setDoc(doc(owner, path), entry({ melhor: 2000, melhorSemana: 2000 }))));
  await check('o geral não diminui', assertFails(setDoc(doc(owner, path), entry({ melhor: 1500, melhorSemana: 1500 }))));
  await check('na mesma semana não diminui',
    assertFails(setDoc(doc(owner, path), entry({ melhor: 2000, melhorSemana: 1500 }))));
  await check('outra conta não grava', assertFails(setDoc(doc(other, path), entry())));
  await check('convidado não grava', assertFails(setDoc(doc(guest, path), entry())));
  await check('uid diferente recusado', assertFails(setDoc(doc(owner, path), entry({ uid: 'u2' }))));
  await check('acima do teto recusado',
    assertFails(setDoc(doc(owner, path), entry({ melhor: 6000, melhorSemana: 6000, golsMelhor: 4, golsSemana: 4 }))));
  await check('mais de 500 gols recusado',
    assertFails(setDoc(doc(owner, path), entry({ melhor: 3000, golsMelhor: 501 }))));
  await check('fase fora da faixa recusada', assertFails(setDoc(doc(owner, path), entry({ melhor: 3000, faseMelhor: 100 }))));
  await check('semana passada recusada',
    assertFails(setDoc(doc(owner, path), entry({ melhor: 3000, inicioSemana: lastWeek }))));
  await check('semana acima do geral recusada',
    assertFails(setDoc(doc(owner, path), entry({ melhor: 2000, melhorSemana: 2500, golsSemana: 5 }))));
  await check('campo desconhecido recusado', assertFails(setDoc(doc(owner, path), entry({ melhor: 3000, premio: 1 }))));
  await check('nome longo recusado', assertFails(setDoc(doc(owner, path), entry({ melhor: 3000, nome: 'x'.repeat(41) }))));
  await check('sem a hora do servidor recusado',
    assertFails(setDoc(doc(owner, path), entry({ melhor: 3000, melhorSemana: 3000, atualizadoEm: Timestamp.now() }))));

  // Semana nova: o melhor da semana recomeça (menor que o da semana anterior).
  await env.withSecurityRulesDisabled((ctx) =>
    setDoc(doc(ctx.firestore(), 'ranking_falta/u2'), entry({ uid: 'u2', inicioSemana: lastWeek, melhorSemana: 1200 })));
  await check('semana nova recomeça menor',
    assertSucceeds(setDoc(doc(other, 'ranking_falta/u2'), entry({ uid: 'u2', melhorSemana: 300, golsSemana: 1 }))));

  await check('o dono não apaga', assertFails(deleteDoc(doc(owner, path))));
  await check('o admin apaga', assertSucceeds(deleteDoc(doc(admin, path))));
}
