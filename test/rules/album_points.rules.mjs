import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, serverTimestamp, setDoc, updateDoc } from 'firebase/firestore';

/** Álbum: pontos de troca (config do evento e o pedido de resgate). */
export default async function run(env, check) {
  const seed = (path, data) => env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), path), data));
  await seed('usuarios/admin', { idUsuario: 'admin', admin: true });
  await seed('album_eventos/ev1', { titulo: 'Copa', ativo: true, pontosPorPacote: 2, custoFigurinha: 10, custoRara: 30 });
  await seed('album_eventos/ev2', { titulo: 'Velha', ativo: false, pontosPorPacote: 2 });
  await seed('album_eventos/ev3', { titulo: 'Teste', ativo: true, somenteAdmin: true, pontosPorPacote: 2 });
  await seed('album_eventos/ev4', { titulo: 'Sem pontos', ativo: true });

  const u1 = env.authenticatedContext('u1').firestore();
  const u2 = env.authenticatedContext('u2').firestore();
  const admin = env.authenticatedContext('admin').firestore();
  const anon = env.unauthenticatedContext().firestore();
  const redeem = (extra = {}) => ({
    uid: 'u1',
    idEvento: 'ev1',
    idFigurinha: 'f1',
    status: 'pedido',
    pedidoEm: serverTimestamp(),
    ...extra,
  });

  // Config do evento (admin).
  await check('admin liga os pontos', assertSucceeds(updateDoc(doc(admin, 'album_eventos/ev1'), { pontosPorPacote: 3 })));
  await check('admin: pontos por pacote acima de 20 recusado', assertFails(updateDoc(doc(admin, 'album_eventos/ev1'), { pontosPorPacote: 21 })));
  await check('admin: pontos não inteiros recusado', assertFails(updateDoc(doc(admin, 'album_eventos/ev1'), { pontosPorPacote: 1.5 })));
  await check('admin: custo 0 recusado', assertFails(updateDoc(doc(admin, 'album_eventos/ev1'), { custoFigurinha: 0 })));
  await check('admin: rara mais barata que a comum recusada', assertFails(updateDoc(doc(admin, 'album_eventos/ev1'), { custoFigurinha: 40, custoRara: 30 })));
  await check('admin: rara acima de 1000 recusada', assertFails(updateDoc(doc(admin, 'album_eventos/ev1'), { custoRara: 1001 })));
  await check('admin: custos válidos', assertSucceeds(updateDoc(doc(admin, 'album_eventos/ev1'), { custoFigurinha: 12, custoRara: 40 })));
  await check('admin: pontos por vídeo 0 a 50', assertSucceeds(updateDoc(doc(admin, 'album_eventos/ev1'), { pontosPorVideo: 50 })));
  await check('admin: pontos por vídeo acima de 50 recusado', assertFails(updateDoc(doc(admin, 'album_eventos/ev1'), { pontosPorVideo: 51 })));
  await check('admin: pontos por vídeo só inteiro', assertFails(updateDoc(doc(admin, 'album_eventos/ev1'), { pontosPorVideo: 2.5 })));
  await check('usuário não mexe nos pontos do evento', assertFails(updateDoc(doc(u1, 'album_eventos/ev1'), { pontosPorPacote: 5 })));

  // Pedido de resgate.
  await check('pede o resgate', assertSucceeds(setDoc(doc(u1, 'album_resgates/r1'), redeem())));
  await check('resgate no nome de outro recusado', assertFails(setDoc(doc(u1, 'album_resgates/r2'), redeem({ uid: 'u2' }))));
  await check('resgate já aberto recusado', assertFails(setDoc(doc(u1, 'album_resgates/r3'), redeem({ status: 'aberto' }))));
  await check('resgate com campo a mais recusado', assertFails(setDoc(doc(u1, 'album_resgates/r4'), redeem({ custo: 0 }))));
  await check('resgate sem figurinha recusado', assertFails(setDoc(doc(u1, 'album_resgates/r5'), redeem({ idFigurinha: '' }))));
  await check('resgate com data do app recusado', assertFails(setDoc(doc(u1, 'album_resgates/r6'), redeem({ pedidoEm: new Date(0) }))));
  await check('evento desligado recusado', assertFails(setDoc(doc(u1, 'album_resgates/r7'), redeem({ idEvento: 'ev2' }))));
  await check('evento sem pontos recusado', assertFails(setDoc(doc(u1, 'album_resgates/r8'), redeem({ idEvento: 'ev4' }))));
  await check('evento em teste: usuário recusado', assertFails(setDoc(doc(u1, 'album_resgates/r9'), redeem({ idEvento: 'ev3' }))));
  await check('evento em teste: admin pede', assertSucceeds(setDoc(doc(admin, 'album_resgates/r10'), redeem({ uid: 'admin', idEvento: 'ev3' }))));
  await check('convidado não pede', assertFails(setDoc(doc(anon, 'album_resgates/r11'), redeem())));

  await check('dono lê o próprio resgate', assertSucceeds(getDoc(doc(u1, 'album_resgates/r1'))));
  await check('não lê o resgate de outro', assertFails(getDoc(doc(u2, 'album_resgates/r1'))));
  await check('convidado não lê', assertFails(getDoc(doc(anon, 'album_resgates/r1'))));
  await check('admin lê', assertSucceeds(getDoc(doc(admin, 'album_resgates/r1'))));
  await check('dono não altera o resgate', assertFails(updateDoc(doc(u1, 'album_resgates/r1'), { status: 'aberto' })));
  await check('dono não apaga o resgate', assertFails(deleteDoc(doc(u1, 'album_resgates/r1'))));
  await check('admin não altera o resgate', assertFails(updateDoc(doc(admin, 'album_resgates/r1'), { status: 'aberto' })));
}
