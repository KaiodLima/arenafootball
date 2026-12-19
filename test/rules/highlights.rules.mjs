import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { Timestamp, deleteDoc, doc, getDoc, serverTimestamp, setDoc, updateDoc } from 'firebase/firestore';

/**
 * Prazo de exibição dos destaques dos parceiros: `config/destaques` (leitura
 * pública, escrita do admin validada) e os campos `exibeAte`/`vencido`/
 * `videosReativar` em `destaques/*`, que só as functions gravam.
 */
export default async function run(env, check) {
  const day = 24 * 60 * 60 * 1000;
  const future = Timestamp.fromMillis(Date.now() + 3 * day);
  const past = Timestamp.fromMillis(Date.now() - day);
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'usuarios/admin'), { idUsuario: 'admin', admin: true });
    await setDoc(doc(db, 'solicitacoes_parceiro/p1'), {
      uid: 'p1',
      status: 'aprovada',
      regiao: 'Floresta',
      idRegiao: 'r1',
      podeDestaques: true,
      limiteDestaques: 3,
    });
    await setDoc(doc(db, 'config/destaques'), { prazoAtivo: true, diasIniciais: 7, videosReativar: 3, diasReativar: 7, diasPorVideo: 1, videosPorDia: 5 });
    // No ar e vencido pelo servidor (o dest2 o parceiro cria abaixo).
    await setDoc(doc(db, 'destaques/dest0_p1'), highlight({ exibeAte: future }));
    await setDoc(doc(db, 'destaques/dest1_p1'), highlight({ exibir: 'false', vencido: true, exibeAte: past, videosReativar: 1 }));
  });
  const admin = env.authenticatedContext('admin').firestore();
  const partner = env.authenticatedContext('p1').firestore();
  const user = env.authenticatedContext('u1').firestore();
  const guest = env.unauthenticatedContext().firestore();

  function highlight(extra = {}) {
    return {
      id: 'dest0_p1',
      title: 'Loja',
      link: '',
      urlImagem: '',
      exibir: 'true',
      priority: '900',
      regiao: 'Floresta',
      idRegiao: 'r1',
      idAutor: 'p1',
      ...extra,
    };
  }

  const config = (extra = {}) => ({
    prazoAtivo: true,
    diasIniciais: 7,
    videosReativar: 3,
    diasReativar: 7,
    diasPorVideo: 1,
    videosPorDia: 5,
    atualizadoEm: serverTimestamp(),
    ...extra,
  });

  // config/destaques
  await check('convidado lê o prazo', assertSucceeds(getDoc(doc(guest, 'config/destaques'))));
  await check('admin grava o prazo', assertSucceeds(setDoc(doc(admin, 'config/destaques'), config())));
  await check('limites mínimos', assertSucceeds(setDoc(doc(admin, 'config/destaques'),
    config({ diasIniciais: 1, videosReativar: 1, diasReativar: 1, diasPorVideo: 1, videosPorDia: 1 }))));
  await check('limites máximos', assertSucceeds(setDoc(doc(admin, 'config/destaques'),
    config({ diasIniciais: 60, videosReativar: 10, diasReativar: 60, diasPorVideo: 7, videosPorDia: 20 }))));
  await check('dias iniciais 61 recusado', assertFails(setDoc(doc(admin, 'config/destaques'), config({ diasIniciais: 61 }))));
  await check('vídeos para reativar 0 recusado', assertFails(setDoc(doc(admin, 'config/destaques'), config({ videosReativar: 0 }))));
  await check('dias por vídeo 8 recusado', assertFails(setDoc(doc(admin, 'config/destaques'), config({ diasPorVideo: 8 }))));
  await check('vídeos por dia 21 recusado', assertFails(setDoc(doc(admin, 'config/destaques'), config({ videosPorDia: 21 }))));
  await check('prazoAtivo só booleano', assertFails(setDoc(doc(admin, 'config/destaques'), config({ prazoAtivo: 'true' }))));
  await check('sem a hora do servidor recusado',
    assertFails(setDoc(doc(admin, 'config/destaques'), config({ atualizadoEm: new Date(2020, 0, 1) }))));
  await check('campo estranho recusado', assertFails(setDoc(doc(admin, 'config/destaques'), config({ outro: 1 }))));
  await check('usuário comum não grava', assertFails(setDoc(doc(user, 'config/destaques'), config())));
  await check('parceiro não grava', assertFails(setDoc(doc(partner, 'config/destaques'), config())));
  // Volta ao prazo ligado (o resto depende dele).
  await setDoc(doc(admin, 'config/destaques'), config());

  // Criar: sem os campos do prazo.
  await check('parceiro não cria com exibeAte',
    assertFails(setDoc(doc(partner, 'destaques/dest2_p1'), highlight({ id: 'dest2_p1', exibeAte: future }))));
  await check('parceiro não cria com vencido',
    assertFails(setDoc(doc(partner, 'destaques/dest2_p1'), highlight({ id: 'dest2_p1', vencido: false }))));
  await check('parceiro cria o destaque sem prazo',
    assertSucceeds(setDoc(doc(partner, 'destaques/dest2_p1'), highlight({ id: 'dest2_p1' }))));
  // Oculto e ainda sem o prazo (a function grava em seguida).
  await env.withSecurityRulesDisabled((ctx) =>
    setDoc(doc(ctx.firestore(), 'destaques/dest2_p1'), highlight({ id: 'dest2_p1', exibir: 'false' })));

  // Editar: o app manda os campos de sempre (o update mantém os do prazo).
  await check('parceiro edita o título do destaque no ar',
    assertSucceeds(updateDoc(doc(partner, 'destaques/dest0_p1'), { title: 'Loja nova', exibir: 'true' })));
  await check('parceiro não muda o exibeAte',
    assertFails(updateDoc(doc(partner, 'destaques/dest0_p1'), { exibeAte: Timestamp.fromMillis(Date.now() + 30 * day) })));
  await check('parceiro não apaga o exibeAte',
    assertFails(setDoc(doc(partner, 'destaques/dest0_p1'), highlight())));
  await check('parceiro não zera o progresso',
    assertFails(updateDoc(doc(partner, 'destaques/dest1_p1'), { videosReativar: 3 })));
  await check('parceiro não desmarca o vencido',
    assertFails(updateDoc(doc(partner, 'destaques/dest1_p1'), { vencido: false })));
  await check('parceiro edita o vencido mantendo oculto',
    assertSucceeds(updateDoc(doc(partner, 'destaques/dest1_p1'), { title: 'Promo', exibir: 'false' })));
  await check('parceiro não reativa o vencido pelo formulário',
    assertFails(updateDoc(doc(partner, 'destaques/dest1_p1'), { exibir: 'true' })));
  await check('parceiro oculta e mostra de novo o que está no prazo',
    assertSucceeds(updateDoc(doc(partner, 'destaques/dest0_p1'), { exibir: 'false' })));
  await check('… mostrar de novo',
    assertSucceeds(updateDoc(doc(partner, 'destaques/dest0_p1'), { exibir: 'true' })));
  await check('parceiro mostra o que ainda não tem prazo',
    assertSucceeds(updateDoc(doc(partner, 'destaques/dest2_p1'), { exibir: 'true' })));

  // Prazo desligado: o vencido pode voltar pelo formulário.
  await setDoc(doc(admin, 'config/destaques'), config({ prazoAtivo: false }));
  await check('prazo desligado: parceiro mostra o vencido',
    assertSucceeds(updateDoc(doc(partner, 'destaques/dest1_p1'), { exibir: 'true' })));
  await setDoc(doc(admin, 'config/destaques'), config());

  // Admin: renova o prazo e grava tudo.
  await check('admin renova o prazo', assertSucceeds(updateDoc(doc(admin, 'destaques/dest1_p1'), {
    exibeAte: future, exibir: 'true', vencido: false, videosReativar: 0,
  })));
  await check('parceiro apaga o dele', assertSucceeds(deleteDoc(doc(partner, 'destaques/dest2_p1'))));
}
