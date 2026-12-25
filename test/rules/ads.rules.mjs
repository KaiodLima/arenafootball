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

  // Vídeo premiado do álbum.
  await check('admin liga o vídeo premiado',
    assertSucceeds(setDoc(doc(admin, 'config/anuncios'), config({ videoPacote: true, videosPorDia: 2 }))));
  await check('vídeos por dia 1 e 5',
    assertSucceeds(setDoc(doc(admin, 'config/anuncios'), config({ videoPacote: true, videosPorDia: 5 }))));
  await check('vídeos por dia 0 recusado',
    assertFails(setDoc(doc(admin, 'config/anuncios'), config({ videoPacote: true, videosPorDia: 0 }))));
  await check('vídeos por dia 6 recusado',
    assertFails(setDoc(doc(admin, 'config/anuncios'), config({ videoPacote: true, videosPorDia: 6 }))));
  await check('videoPacote só booleano',
    assertFails(setDoc(doc(admin, 'config/anuncios'), config({ videoPacote: 'true' }))));

  // Vídeo que libera uma troca de repetidas.
  await check('admin liga o vídeo da troca',
    assertSucceeds(setDoc(doc(admin, 'config/anuncios'), config({ videoTroca: true, trocasVideoPorDia: 3 }))));
  await check('trocas por vídeo 1 e 10',
    assertSucceeds(setDoc(doc(admin, 'config/anuncios'), config({ videoTroca: true, trocasVideoPorDia: 10 }))));
  await check('trocas por vídeo 0 recusado',
    assertFails(setDoc(doc(admin, 'config/anuncios'), config({ videoTroca: true, trocasVideoPorDia: 0 }))));
  await check('trocas por vídeo 11 recusado',
    assertFails(setDoc(doc(admin, 'config/anuncios'), config({ videoTroca: true, trocasVideoPorDia: 11 }))));
  await check('videoTroca só booleano',
    assertFails(setDoc(doc(admin, 'config/anuncios'), config({ videoTroca: 'true' }))));
  // Vídeo que dá pontos de troca do álbum.
  await check('admin liga o vídeo de pontos',
    assertSucceeds(setDoc(doc(admin, 'config/anuncios'), config({ videoPontos: true, pontosVideoPorDia: 3 }))));
  await check('vídeos de pontos 10',
    assertSucceeds(setDoc(doc(admin, 'config/anuncios'), config({ videoPontos: true, pontosVideoPorDia: 10 }))));
  await check('vídeos de pontos 0 recusado',
    assertFails(setDoc(doc(admin, 'config/anuncios'), config({ videoPontos: true, pontosVideoPorDia: 0 }))));
  await check('vídeos de pontos 11 recusado',
    assertFails(setDoc(doc(admin, 'config/anuncios'), config({ videoPontos: true, pontosVideoPorDia: 11 }))));
  await check('videoPontos só booleano',
    assertFails(setDoc(doc(admin, 'config/anuncios'), config({ videoPontos: 'true' }))));
  await check('videoFalta booleano',
    assertSucceeds(setDoc(doc(admin, 'config/anuncios'), config({ videoFalta: true }))));
  await check('videoFalta só booleano',
    assertFails(setDoc(doc(admin, 'config/anuncios'), config({ videoFalta: 'true' }))));
  await check('videosEspacoFalta de 1 a 10',
    assertSucceeds(setDoc(doc(admin, 'config/anuncios'), config({ videosEspacoFalta: 10 }))));
  await check('videosEspacoFalta fora da faixa',
    assertFails(setDoc(doc(admin, 'config/anuncios'), config({ videosEspacoFalta: 11 }))));
  await check('videosEspacoFalta só inteiro',
    assertFails(setDoc(doc(admin, 'config/anuncios'), config({ videosEspacoFalta: '3' }))));

  // Recibos: ninguém lê nem grava pelo app (nem o admin).
  await check('usuário não lê recibo', assertFails(getDoc(doc(user, 'recompensas_video/tx1'))));
  await check('admin não grava recibo', assertFails(setDoc(doc(admin, 'recompensas_video/tx1'), { uid: 'u1' })));
}
