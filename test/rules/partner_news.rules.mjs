import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { doc, serverTimestamp, setDoc, updateDoc, writeBatch } from 'firebase/firestore';

/**
 * Notícia do parceiro vinculada a um destaque (`tag` = título do destaque):
 * só aos destaques dele, com o `idDestaque` da vaga `dest<n>_<uid>` e o título
 * igual à tag. Vale na criação, no update que muda a tag e em
 * `noticias_pendentes`. O admin não muda.
 */
export default async function run(env, check) {
  // Dia de hoje em Brasília (UTC-3), igual ao `brasiliaDay()` das regras.
  const now = new Date(Date.now() - 3 * 60 * 60 * 1000);
  const day = `${now.getUTCFullYear()}-${now.getUTCMonth() + 1}-${now.getUTCDate()}`;
  const slot = (n) => `not${n}_p1_${day}`;

  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'usuarios/admin'), { idUsuario: 'admin', admin: true });
    for (const uid of ['p1', 'p2']) {
      await setDoc(doc(db, `solicitacoes_parceiro/${uid}`), {
        uid,
        status: 'aprovada',
        regiao: 'Floresta',
        idRegiao: 'r1',
        // 10 = as vagas not0..not9 (a última é a notícia com WhatsApp).
        limiteNoticiasDia: 10,
        limitePublicidadeDia: 9,
      });
    }
    const highlight = (id, title, idAutor) => ({ id, title, exibir: 'true', priority: '900', idRegiao: 'r1', ...(idAutor ? { idAutor } : {}) });
    await setDoc(doc(db, 'destaques/dest0_p1'), highlight('dest0_p1', 'Loja do Zé', 'p1'));
    // Oculto, mas dele: também vale.
    await setDoc(doc(db, 'destaques/dest1_p1'), { ...highlight('dest1_p1', 'Açaí', 'p1'), exibir: 'false' });
    await setDoc(doc(db, 'destaques/dest0_p2'), highlight('dest0_p2', 'Mercado', 'p2'));
    await setDoc(doc(db, 'destaques/admin1'), highlight('admin1', 'Seleção Floresta'));
    // Notícia antiga do p1, presa ao destaque do admin (antes da regra).
    await setDoc(doc(db, `noticias/old_p1`), news({ id: 'old_p1', tag: 'Seleção Floresta' }));
  });
  const admin = env.authenticatedContext('admin').firestore();
  const partner = env.authenticatedContext('p1').firestore();

  function news(extra = {}) {
    return {
      id: '',
      titulo: 'Promoção',
      descricao: '',
      urlImagem: '',
      link: '',
      exibir: 'true',
      fk_competicao: 'Floresta',
      idRegiao: 'r1',
      time_casa: '',
      time_fora: '',
      gol_time_casa: '',
      gol_time_fora: '',
      tag: '',
      idAutor: 'p1',
      ...extra,
    };
  }

  // Notícia na vaga + o marcador no mesmo lote, como o app.
  let next = 0;
  function publish(extra) {
    const id = slot(next++);
    const batch = writeBatch(partner);
    batch.set(doc(partner, `noticias/${id}`), { ...news({ id, ...extra }), data: serverTimestamp() });
    batch.set(doc(partner, `vagas_parceiro/${id}`), { idAutor: 'p1', criadoEm: serverTimestamp() });
    return batch.commit();
  }

  await check('parceiro publica sem vínculo', assertSucceeds(publish({})));
  await check('parceiro vincula ao próprio destaque',
    assertSucceeds(publish({ tag: 'Loja do Zé', idDestaque: 'dest0_p1' })));
  await check('parceiro vincula ao próprio destaque oculto',
    assertSucceeds(publish({ tag: 'Açaí', idDestaque: 'dest1_p1' })));
  await check('destaque de outro parceiro recusado',
    assertFails(publish({ tag: 'Mercado', idDestaque: 'dest0_p2' })));
  await check('destaque do admin recusado',
    assertFails(publish({ tag: 'Seleção Floresta', idDestaque: 'admin1' })));
  // Card do Desafio de Falta: tag reservada, só o admin publica.
  await check('parceiro não publica o card do Desafio de Falta',
    assertFails(publish({ tag: 'desafio_falta' })));
  await check('admin publica o card do Desafio de Falta (todas as regiões)',
    assertSucceeds(setDoc(doc(admin, 'noticias/desafio1'), {
      ...news({ id: 'desafio1', tag: 'desafio_falta', idAutor: 'admin', idsRegioes: ['r1', 'r2'] }),
      data: serverTimestamp(),
    })));
  await check('título diferente do destaque recusado',
    assertFails(publish({ tag: 'Mercado', idDestaque: 'dest0_p1' })));
  await check('tag sem idDestaque recusada', assertFails(publish({ tag: 'Loja do Zé' })));
  await check('idDestaque sem tag recusado', assertFails(publish({ idDestaque: 'dest0_p1' })));
  await check('destaque inexistente recusado',
    assertFails(publish({ tag: 'Loja do Zé', idDestaque: 'dest5_p1' })));

  // Update: só quando a tag (ou o id) muda.
  const first = `noticias/${slot(0)}`;
  await check('editar sem mexer no vínculo', assertSucceeds(updateDoc(doc(partner, first), { titulo: 'Outra' })));
  await check('editar vinculando ao próprio',
    assertSucceeds(updateDoc(doc(partner, first), { tag: 'Loja do Zé', idDestaque: 'dest0_p1' })));
  await check('editar vinculando ao de outro parceiro recusado',
    assertFails(updateDoc(doc(partner, first), { tag: 'Mercado', idDestaque: 'dest0_p2' })));
  await check('editar trocando a tag sem idDestaque recusado',
    assertFails(updateDoc(doc(partner, first), { tag: 'Açaí' })));
  await check('antiga presa ao destaque alheio: editar o texto passa',
    assertSucceeds(updateDoc(doc(partner, 'noticias/old_p1'), { titulo: 'Corrigido' })));

  // Admin não muda.
  await check('admin vincula a qualquer destaque',
    assertSucceeds(setDoc(doc(admin, 'noticias/adm1'), news({ id: 'adm1', idAutor: 'admin', tag: 'Mercado' }))));

  // Notícia além do limite do dia (pendente).
  // Publicidade com o botão "Entrar em contato" (`whatsapp`, só dígitos).
  let nextAd = 0;
  function publishAd(extra) {
    const id = `pub${nextAd++}_p1_${day}`;
    const batch = writeBatch(partner);
    batch.set(doc(partner, `noticias/${id}`), {
      ...news({ id, tag: 'publicidade', urlImagem: 'https://x/ad.jpg', ...extra }),
      data: serverTimestamp(),
    });
    batch.set(doc(partner, `vagas_parceiro/${id}`), { idAutor: 'p1', criadoEm: serverTimestamp() });
    return batch.commit();
  }
  await check('publicidade com WhatsApp válido', assertSucceeds(publishAd({ whatsapp: '68999990000' })));
  await check('publicidade com WhatsApp com 55', assertSucceeds(publishAd({ whatsapp: '5568999990000' })));
  await check('publicidade sem WhatsApp', assertSucceeds(publishAd({})));
  await check('WhatsApp com letras recusado', assertFails(publishAd({ whatsapp: '6899999abcd' })));
  await check('WhatsApp formatado recusado', assertFails(publishAd({ whatsapp: '(68) 99999-0000' })));
  await check('WhatsApp curto recusado', assertFails(publishAd({ whatsapp: '999990000' })));
  await check('WhatsApp numérico (não texto) recusado', assertFails(publishAd({ whatsapp: 68999990000 })));
  // Notícia comum também tem o botão (vaga not9, a última).
  await check('notícia com WhatsApp válido', assertSucceeds(publish({ whatsapp: '68999990000' })));
  const firstAd = `noticias/pub0_p1_${day}`;
  await check('editar o WhatsApp da publicidade',
    assertSucceeds(updateDoc(doc(partner, firstAd), { whatsapp: '68988887777' })));
  await check('editar com WhatsApp inválido recusado',
    assertFails(updateDoc(doc(partner, firstAd), { whatsapp: '12' })));
  await check('notícia editada ganhando WhatsApp',
    assertSucceeds(updateDoc(doc(partner, first), { whatsapp: '68999990000' })));
  await check('notícia com WhatsApp inválido recusada',
    assertFails(updateDoc(doc(partner, first), { whatsapp: '(68) 99999-0000' })));
  await check('notícia com WhatsApp curto recusada',
    assertFails(updateDoc(doc(partner, first), { whatsapp: '999990000' })));

  const pending = (extra) => setDoc(doc(partner, `noticias_pendentes/pend${next++}`), {
    ...news(extra),
    status: 'pendente',
    data: serverTimestamp(),
    criadoEm: serverTimestamp(),
  });
  await check('pendente sem vínculo', assertSucceeds(pending({})));
  await check('pendente com o próprio destaque',
    assertSucceeds(pending({ tag: 'Loja do Zé', idDestaque: 'dest0_p1' })));
  await check('pendente com destaque de outro recusada',
    assertFails(pending({ tag: 'Mercado', idDestaque: 'dest0_p2' })));
  await check('pendente com destaque do admin recusada',
    assertFails(pending({ tag: 'Seleção Floresta', idDestaque: 'admin1' })));
  await check('pendente com tag sem idDestaque recusada', assertFails(pending({ tag: 'Loja do Zé' })));
  await check('pendente com WhatsApp', assertSucceeds(pending({ whatsapp: '5568999990000' })));
  await check('pendente com WhatsApp inválido recusada', assertFails(pending({ whatsapp: '68-9999' })));
}
