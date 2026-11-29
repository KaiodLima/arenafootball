import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { doc, getDoc, serverTimestamp, setDoc } from 'firebase/firestore';

/** Configuração das partidas (`config/partidas`): leitura pública, escrita do admin validada. */
export default async function run(env, check) {
  await env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), 'usuarios/admin'), { idUsuario: 'admin', admin: true }));
  const admin = env.authenticatedContext('admin').firestore();
  const user = env.authenticatedContext('u1').firestore();
  const guest = env.unauthenticatedContext().firestore();
  const config = (extra = {}) => ({ inicioAutomatico: false, atualizadoEm: serverTimestamp(), ...extra });

  await check('admin desliga o início automático', assertSucceeds(setDoc(doc(admin, 'config/partidas'), config())));
  await check('admin liga o início automático',
    assertSucceeds(setDoc(doc(admin, 'config/partidas'), config({ inicioAutomatico: true }))));
  await check('convidado lê', assertSucceeds(getDoc(doc(guest, 'config/partidas'))));
  await check('usuário comum lê', assertSucceeds(getDoc(doc(user, 'config/partidas'))));
  await check('usuário comum não grava', assertFails(setDoc(doc(user, 'config/partidas'), config())));
  await check('início automático só booleano',
    assertFails(setDoc(doc(admin, 'config/partidas'), config({ inicioAutomatico: 'false' }))));
  await check('sem a hora do servidor recusado',
    assertFails(setDoc(doc(admin, 'config/partidas'), config({ atualizadoEm: new Date(2020, 0, 1) }))));
  await check('campo estranho recusado', assertFails(setDoc(doc(admin, 'config/partidas'), config({ outro: 1 }))));
}
