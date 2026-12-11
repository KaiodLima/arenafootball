import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { doc, getDoc, serverTimestamp, setDoc } from 'firebase/firestore';

/** Anúncios do AdMob (`config/anuncios`): leitura pública, escrita do admin validada. */
export default async function run(env, check) {
  await env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), 'usuarios/admin'), { idUsuario: 'admin', admin: true }));
  const admin = env.authenticatedContext('admin').firestore();
  const user = env.authenticatedContext('u1').firestore();
  const guest = env.unauthenticatedContext().firestore();
  const config = (extra = {}) => ({ ativo: true, intervaloFeed: 8, banner: true, atualizadoEm: serverTimestamp(), ...extra });

  await check('admin liga os anúncios', assertSucceeds(setDoc(doc(admin, 'config/anuncios'), config())));
  await check('admin desliga os anúncios',
    assertSucceeds(setDoc(doc(admin, 'config/anuncios'), config({ ativo: false, banner: false }))));
  await check('intervalo nos limites (5 e 20)',
    assertSucceeds(setDoc(doc(admin, 'config/anuncios'), config({ intervaloFeed: 5 }))));
  await check('intervalo 20', assertSucceeds(setDoc(doc(admin, 'config/anuncios'), config({ intervaloFeed: 20 }))));
  await check('convidado lê', assertSucceeds(getDoc(doc(guest, 'config/anuncios'))));
  await check('usuário comum lê', assertSucceeds(getDoc(doc(user, 'config/anuncios'))));
  await check('usuário comum não grava', assertFails(setDoc(doc(user, 'config/anuncios'), config({ ativo: false }))));
  await check('intervalo abaixo de 5 recusado',
    assertFails(setDoc(doc(admin, 'config/anuncios'), config({ intervaloFeed: 4 }))));
  await check('intervalo acima de 20 recusado',
    assertFails(setDoc(doc(admin, 'config/anuncios'), config({ intervaloFeed: 21 }))));
  await check('ativo só booleano', assertFails(setDoc(doc(admin, 'config/anuncios'), config({ ativo: 'true' }))));
  await check('sem a hora do servidor recusado',
    assertFails(setDoc(doc(admin, 'config/anuncios'), config({ atualizadoEm: new Date(2020, 0, 1) }))));
  await check('campo estranho recusado', assertFails(setDoc(doc(admin, 'config/anuncios'), config({ outro: 1 }))));
}
