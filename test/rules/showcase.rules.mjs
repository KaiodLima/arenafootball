import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, serverTimestamp, setDoc } from 'firebase/firestore';

/** Vitrine do atleta (`vitrines_atleta/{uid}`): leitura pública; o dono e o admin gravam, campos limitados. */
export default async function run(env, check) {
  await env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), 'usuarios/admin'), { idUsuario: 'admin', admin: true }));
  const admin = env.authenticatedContext('admin').firestore();
  const owner = env.authenticatedContext('u1').firestore();
  const other = env.authenticatedContext('u2').firestore();
  const guest = env.unauthenticatedContext().firestore();
  const showcase = (extra = {}) => ({
    uid: 'u1',
    bio: 'Atacante rápido',
    peDominante: 'direito',
    altura: 178,
    cidade: 'Floresta',
    redes: { instagram: 'https://instagram.com/fulano' },
    capa: 'https://exemplo.com/capa.jpg',
    fotos: [{ id: 'f1', url: 'https://exemplo.com/1.jpg', legenda: 'Final' }],
    videos: [{ id: 'v1', url: 'https://youtu.be/abc', titulo: 'Golaço' }],
    titulos: [{ id: 't1', titulo: 'Copa', competicao: 'Copa X', ano: 2024, colocacao: 'campeao' }],
    atualizadoEm: serverTimestamp(),
    ...extra,
  });
  const path = 'vitrines_atleta/u1';

  await check('o dono cria a vitrine', assertSucceeds(setDoc(doc(owner, path), showcase())));
  await check('o dono edita', assertSucceeds(setDoc(doc(owner, path), showcase({ bio: 'Meia' }))));
  await check('convidado lê', assertSucceeds(getDoc(doc(guest, path))));
  await check('outra conta lê', assertSucceeds(getDoc(doc(other, path))));
  await check('outra conta não grava', assertFails(setDoc(doc(other, path), showcase())));
  await check('convidado não grava', assertFails(setDoc(doc(guest, path), showcase())));
  await check('o admin edita', assertSucceeds(setDoc(doc(admin, path), showcase({ fotos: [] }))));
  await check('uid diferente do doc recusado', assertFails(setDoc(doc(owner, path), showcase({ uid: 'u2' }))));
  await check('bio longa recusada', assertFails(setDoc(doc(owner, path), showcase({ bio: 'x'.repeat(301) }))));
  await check('pé inválido recusado', assertFails(setDoc(doc(owner, path), showcase({ peDominante: 'canhoto' }))));
  await check('altura fora da faixa recusada', assertFails(setDoc(doc(owner, path), showcase({ altura: 300 }))));
  await check('altura 0 = sem altura', assertSucceeds(setDoc(doc(owner, path), showcase({ altura: 0 }))));
  await check('altura texto recusada', assertFails(setDoc(doc(owner, path), showcase({ altura: '178' }))));
  await check('mais de 12 fotos recusado',
    assertFails(setDoc(doc(owner, path), showcase({ fotos: Array.from({ length: 13 }, (_, i) => ({ id: `f${i}` })) }))));
  await check('mais de 10 vídeos recusado',
    assertFails(setDoc(doc(owner, path), showcase({ videos: Array.from({ length: 11 }, (_, i) => ({ id: `v${i}` })) }))));
  await check('mais de 20 títulos recusado',
    assertFails(setDoc(doc(owner, path), showcase({ titulos: Array.from({ length: 21 }, (_, i) => ({ id: `t${i}` })) }))));
  await check('rede desconhecida recusada',
    assertFails(setDoc(doc(owner, path), showcase({ redes: { orkut: 'https://orkut.com/x' } }))));
  await check('campo estranho recusado', assertFails(setDoc(doc(owner, path), showcase({ admin: true }))));
  await check('sem a hora do servidor recusado',
    assertFails(setDoc(doc(owner, path), showcase({ atualizadoEm: new Date(2020, 0, 1) }))));
  await check('outra conta não apaga', assertFails(deleteDoc(doc(other, path))));
  await check('o dono apaga', assertSucceeds(deleteDoc(doc(owner, path))));
}
