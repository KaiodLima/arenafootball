import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { Timestamp, deleteDoc, doc, getDoc, serverTimestamp, setDoc, updateDoc } from 'firebase/firestore';

const inHours = (h) => Timestamp.fromMillis(Date.now() + h * 3600 * 1000);

/**
 * Inscrição em evento: o dono cria com o evento aberto e os requisitos
 * cumpridos, edita/cancela enquanto pendente ou na espera; o admin responde
 * só status/motivo; leitura do dono e do admin; requisitos só das functions.
 */
export default async function run(env, check) {
  const seed = (path, data) => env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), path), data));
  const event = (config = {}) => ({
    tag: 'inscricao',
    titulo: 'Copa Açaí de Futsal Sub 14',
    exibir: 'true',
    inscricao: {
      faixa: 'Sub 14',
      vagas: 2,
      encerraEm: inHours(24),
      encerrado: false,
      requisitos: { videos: 2, perfilCompleto: true },
      perguntas: [
        { id: 'p1', titulo: 'Tamanho da camisa', obrigatoria: true },
        { id: 'p2', titulo: 'Alergias', obrigatoria: false },
      ],
      idsPerguntas: ['p1', 'p2'],
      idsObrigatorias: ['p1'],
      ...config,
    },
  });
  await seed('usuarios/admin1', { idUsuario: 'admin1', admin: true });
  await seed('usuarios/ana', { idUsuario: 'ana', idTime: 't1', urlImagem: 'https://x/ana.jpg' });
  await seed('usuarios/bia', { idUsuario: 'bia', idTime: 't1', urlImagem: 'https://x/bia.jpg' });
  await seed('usuarios/caio', { idUsuario: 'caio', idTime: '', urlImagem: '' });
  await seed('noticias/copa', event());
  await seed('noticias/livre', event({ requisitos: { videos: 0, perfilCompleto: false } }));
  await seed('noticias/vencida', event({ encerraEm: inHours(-1), requisitos: { videos: 0 } }));
  await seed('noticias/fechada', event({ encerrado: true, requisitos: { videos: 0 } }));
  await seed('noticias/comum', { titulo: 'Notícia' });
  await seed('noticias/copa/requisitos/ana', { uid: 'ana', videos: 2 });
  await seed('noticias/copa/requisitos/bia', { uid: 'bia', videos: 1 });
  await seed('noticias/copa/requisitos/caio', { uid: 'caio', videos: 2 });
  await seed('noticias/copa/apuracao/inscricoes', { total: 1, pendentes: 1 });
  await seed('noticias/copa/inscricoes/dudu', { uid: 'dudu', nome: 'Dudu', status: 'aprovada' });

  const ana = env.authenticatedContext('ana').firestore();
  const bia = env.authenticatedContext('bia').firestore();
  const caio = env.authenticatedContext('caio').firestore();
  const dudu = env.authenticatedContext('dudu').firestore();
  const admin = env.authenticatedContext('admin1').firestore();
  const guest = env.unauthenticatedContext().firestore();
  const entry = (uid, extra = {}) => ({
    uid,
    nome: 'Ana Souza',
    nascimento: '2012-05-10',
    whatsapp: '91999990000',
    responsavel: { nome: 'Maria Souza', whatsapp: '91988887777' },
    autorizado: true,
    posicao: 'meia',
    timeAtual: 'Escolinha Açaí',
    urlImagem: 'https://firebasestorage.googleapis.com/v0/b/x/o/inscricoes%2Fcopa%2Fana_1.jpg',
    respostas: { p1: 'M' },
    criadoEm: serverTimestamp(),
    atualizadoEm: serverTimestamp(),
    ...extra,
  });

  await check('inscreve com os requisitos cumpridos', assertSucceeds(setDoc(doc(ana, 'noticias/copa/inscricoes/ana'), entry('ana'))));
  await check('lê a própria inscrição', assertSucceeds(getDoc(doc(ana, 'noticias/copa/inscricoes/ana'))));
  await check('não lê a inscrição de outro', assertFails(getDoc(doc(bia, 'noticias/copa/inscricoes/ana'))));
  await check('o admin lê', assertSucceeds(getDoc(doc(admin, 'noticias/copa/inscricoes/ana'))));
  await check('faltam vídeos: recusada', assertFails(setDoc(doc(bia, 'noticias/copa/inscricoes/bia'), entry('bia'))));
  await check('perfil incompleto: recusada', assertFails(setDoc(doc(caio, 'noticias/copa/inscricoes/caio'), entry('caio'))));
  await check('sem requisitos: inscreve', assertSucceeds(setDoc(doc(caio, 'noticias/livre/inscricoes/caio'), entry('caio'))));
  await check('com status recusada', assertFails(setDoc(doc(bia, 'noticias/livre/inscricoes/bia'), entry('bia', { status: 'aprovada' }))));
  await check('sem o aceite do responsável', assertFails(setDoc(doc(bia, 'noticias/livre/inscricoes/bia'), entry('bia', { autorizado: false }))));
  await check('nascimento fora do formato', assertFails(setDoc(doc(bia, 'noticias/livre/inscricoes/bia'), entry('bia', { nascimento: '10/05/2012' }))));
  await check('pergunta obrigatória vazia', assertFails(setDoc(doc(bia, 'noticias/livre/inscricoes/bia'), entry('bia', { respostas: { p2: 'nada' } }))));
  await check('resposta de pergunta que não existe', assertFails(setDoc(doc(bia, 'noticias/livre/inscricoes/bia'), entry('bia', { respostas: { p1: 'M', p9: 'x' } }))));
  await check('campo extra recusado', assertFails(setDoc(doc(bia, 'noticias/livre/inscricoes/bia'), entry('bia', { pontos: 10 }))));
  await check('no nome de outro recusada', assertFails(setDoc(doc(bia, 'noticias/livre/inscricoes/ana'), entry('ana'))));
  await check('prazo vencido: recusada', assertFails(setDoc(doc(bia, 'noticias/vencida/inscricoes/bia'), entry('bia'))));
  await check('encerrada: recusada', assertFails(setDoc(doc(bia, 'noticias/fechada/inscricoes/bia'), entry('bia'))));
  await check('notícia comum: recusada', assertFails(setDoc(doc(bia, 'noticias/comum/inscricoes/bia'), entry('bia'))));
  await check('convidado não inscreve', assertFails(setDoc(doc(guest, 'noticias/livre/inscricoes/x'), entry('x'))));

  await check(
    'o dono corrige os dados enquanto pendente',
    assertSucceeds(updateDoc(doc(ana, 'noticias/copa/inscricoes/ana'), { whatsapp: '91911112222', atualizadoEm: serverTimestamp() })),
  );
  await check('o dono não se aprova', assertFails(updateDoc(doc(ana, 'noticias/copa/inscricoes/ana'), { status: 'aprovada' })));
  await check(
    'o admin aprova (só status e motivo)',
    assertSucceeds(updateDoc(doc(admin, 'noticias/copa/inscricoes/ana'), { status: 'aprovada', motivo: '' })),
  );
  await check('o admin não mexe nos dados', assertFails(updateDoc(doc(admin, 'noticias/copa/inscricoes/ana'), { nome: 'Outro' })));
  await check('status desconhecido recusado', assertFails(updateDoc(doc(admin, 'noticias/copa/inscricoes/ana'), { status: 'vip' })));
  await check(
    'aprovada: o dono não edita',
    assertFails(updateDoc(doc(ana, 'noticias/copa/inscricoes/ana'), { whatsapp: '91900000000', atualizadoEm: serverTimestamp() })),
  );
  await check('aprovada: o dono não cancela', assertFails(deleteDoc(doc(dudu, 'noticias/copa/inscricoes/dudu'))));
  await check('pendente: o dono cancela', assertSucceeds(deleteDoc(doc(caio, 'noticias/livre/inscricoes/caio'))));
  await check('o admin apaga', assertSucceeds(deleteDoc(doc(admin, 'noticias/copa/inscricoes/dudu'))));

  await check('lê os próprios vídeos', assertSucceeds(getDoc(doc(ana, 'noticias/copa/requisitos/ana'))));
  await check('não lê os vídeos de outro', assertFails(getDoc(doc(bia, 'noticias/copa/requisitos/ana'))));
  await check('ninguém grava os vídeos', assertFails(setDoc(doc(bia, 'noticias/copa/requisitos/bia'), { uid: 'bia', videos: 5 })));
  await check('contagem das inscrições pública', assertSucceeds(getDoc(doc(guest, 'noticias/copa/apuracao/inscricoes'))));
  await check('ninguém grava a contagem', assertFails(setDoc(doc(admin, 'noticias/copa/apuracao/inscricoes'), { total: 0 })));
}
