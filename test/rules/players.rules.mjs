// Atletas: o dono do time aprova o "Sou jogador" de quem já é atleta de outro
// time. Um time por competição na temporada: o dono só mexe na inscrição da
// competição do pedido, e só se ela não é de outro time.
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { doc, setDoc, updateDoc } from 'firebase/firestore';

export default async function run(env, check) {
  const seed = (path, data) => env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), path), data));
  // Dono da Mulekada (tB); Paulo (u1) joga pelo Açaí (tA) na Copa Verde (c3).
  await seed('usuarios/dono', { idUsuario: 'dono', admin: false });
  await seed('solicitacoes_time/dono', { status: 'aprovada', idTime: 'tB', nome: 'Mulekada' });
  await seed('solicitacoes_jogador/u1', { uid: 'u1', idTime: 'tB', time: 'Mulekada', idCampeonato: 5, status: 'pendente' });
  const paulo = {
    idUsuario: 'u1',
    nome: 'Paulo',
    time: 'Açaí',
    idTime: 'tA',
    inscricoes: { c3: { idTime: 'tA', time: 'Açaí', nGols: 2, nAssistencias: 0 } },
    idsTimes: ['tA'],
  };
  await seed('jogadores2026/p1', paulo);
  // Zé (u2) já está no Municipal (c5) pelo Açaí e pediu a Mulekada no Municipal.
  await seed('solicitacoes_jogador/u2', { uid: 'u2', idTime: 'tB', time: 'Mulekada', idCampeonato: 5, status: 'pendente' });
  await seed('jogadores2026/p2', {
    ...paulo,
    idUsuario: 'u2',
    nome: 'Zé',
    inscricoes: { c5: { idTime: 'tA', time: 'Açaí', nGols: 1, nAssistencias: 0 } },
  });

  const dono = env.authenticatedContext('dono').firestore();
  const mulekada = { idTime: 'tB', time: 'Mulekada', nGols: 0, nAssistencias: 0 };

  await check(
    'dono põe o atleta na competição do pedido',
    assertSucceeds(updateDoc(doc(dono, 'jogadores2026/p1'), { 'inscricoes.c5': mulekada, idsTimes: ['tA', 'tB'] })),
  );
  await check(
    'dono não mexe em outra competição do atleta',
    assertFails(updateDoc(doc(dono, 'jogadores2026/p1'), { 'inscricoes.c3.idTime': 'tB', 'inscricoes.c3.time': 'Mulekada' })),
  );
  await check(
    'dono edita os números da inscrição do próprio time',
    assertSucceeds(updateDoc(doc(dono, 'jogadores2026/p1'), { 'inscricoes.c5.nGols': 1, nGols: 3 })),
  );
  await check(
    'dono não tira o atleta da competição de outro time',
    assertFails(updateDoc(doc(dono, 'jogadores2026/p1'), { 'inscricoes.c3.nGols': 0 })),
  );
  await check(
    'dono não troca o time de inscrição de outro time',
    assertFails(updateDoc(doc(dono, 'jogadores2026/p2'), { 'inscricoes.c5': mulekada, idsTimes: ['tA', 'tB'] })),
  );

  // O atleta vinculado (idUsuario) troca só a própria foto.
  await seed('jogadores2026/p3', { nome: 'Sem conta', time: 'Açaí', idTime: 'tA', urlImagem: '' });
  const u1 = env.authenticatedContext('u1').firestore();
  const foto = 'https://example.com/nova.jpg';
  await check('atleta troca a própria foto', assertSucceeds(updateDoc(doc(u1, 'jogadores2026/p1'), { urlImagem: foto })));
  await check('atleta não troca a foto de outro atleta', assertFails(updateDoc(doc(u1, 'jogadores2026/p2'), { urlImagem: foto })));
  await check('atleta não troca a foto de atleta sem conta', assertFails(updateDoc(doc(u1, 'jogadores2026/p3'), { urlImagem: foto })));
  await check(
    'atleta não muda outro campo junto com a foto',
    assertFails(updateDoc(doc(u1, 'jogadores2026/p1'), { urlImagem: 'https://example.com/2.jpg', nome: 'Paulão' })),
  );
  await check('atleta não muda os próprios gols', assertFails(updateDoc(doc(u1, 'jogadores2026/p1'), { nGols: 99 })));
  await check(
    'atleta não mexe nas próprias inscrições',
    assertFails(updateDoc(doc(u1, 'jogadores2026/p1'), { 'inscricoes.c3.nGols': 50 })),
  );
  await check('atleta não se desvincula', assertFails(updateDoc(doc(u1, 'jogadores2026/p1'), { idUsuario: 'outro' })));
  await check(
    'foto precisa ser texto',
    assertFails(updateDoc(doc(u1, 'jogadores2026/p1'), { urlImagem: 123 })),
  );

  // Recorte da foto (urlImagemRecorte + recorteDe = a foto atual): o atleta
  // vinculado, o admin, o dono do time e o organizador da competição dele.
  const fotoAtual = 'https://example.com/atual.jpg';
  const recorte = (de = fotoAtual) => ({ urlImagemRecorte: 'https://example.com/recorte.png', recorteDe: de });
  await seed('jogadores2026/r1', { ...paulo, urlImagem: fotoAtual });
  await seed('jogadores2026/r2', { ...paulo, idUsuario: 'u2', urlImagem: fotoAtual });
  await seed('jogadores2026/r3', {
    nome: 'Sem conta', time: 'Açaí', idTime: 'tA', urlImagem: fotoAtual,
    inscricoes: { c3: { idTime: 'tA', time: 'Açaí', nGols: 0, nAssistencias: 0 } }, idsTimes: ['tA'],
  });
  await seed('usuarios/admin', { idUsuario: 'admin', admin: true });
  await seed('campeonatos_org/c3', { idOrganizador: 'org1', idCampeonatoDoc: 'k3' });
  await seed('campeonatos_org/c9', { idOrganizador: 'org2', idCampeonatoDoc: 'k9' });
  await check('atleta grava o recorte da própria foto', assertSucceeds(updateDoc(doc(u1, 'jogadores2026/r1'), recorte())));
  await check(
    'atleta troca a foto e o recorte juntos',
    assertSucceeds(updateDoc(doc(u1, 'jogadores2026/r1'), { urlImagem: 'https://example.com/n.jpg', ...recorte('https://example.com/n.jpg') })),
  );
  await check(
    'recorte de outra foto é negado',
    assertFails(updateDoc(doc(u1, 'jogadores2026/r1'), recorte('https://example.com/outra.jpg'))),
  );
  await check('atleta não grava o recorte de outro atleta', assertFails(updateDoc(doc(u1, 'jogadores2026/r2'), recorte())));
  await check(
    'atleta não muda outro campo junto com o recorte',
    assertFails(updateDoc(doc(u1, 'jogadores2026/r2'), { ...recorte(), nome: 'Outro' })),
  );
  const admin = env.authenticatedContext('admin').firestore();
  await check('admin grava o recorte', assertSucceeds(updateDoc(doc(admin, 'jogadores2026/r3'), recorte())));
  await seed('jogadores2026/r4', { ...paulo, idUsuario: '', time: 'Mulekada', idTime: 'tB', idsTimes: ['tB'], inscricoes: {}, urlImagem: fotoAtual });
  await check('dono do time grava o recorte do atleta dele', assertSucceeds(updateDoc(doc(dono, 'jogadores2026/r4'), recorte())));
  const org1 = env.authenticatedContext('org1').firestore();
  const org2 = env.authenticatedContext('org2').firestore();
  await check('organizador grava o recorte de atleta da competição dele', assertSucceeds(updateDoc(doc(org1, 'jogadores2026/r3'), recorte())));
  await check('organizador não grava o recorte de atleta de outra competição', assertFails(updateDoc(doc(org2, 'jogadores2026/r3'), recorte())));
  await check(
    'organizador não muda outro campo junto com o recorte',
    assertFails(updateDoc(doc(org1, 'jogadores2026/r3'), { ...recorte(), urlImagem: 'https://example.com/x.jpg' })),
  );
  const estranho = env.authenticatedContext('estranho').firestore();
  await check('conta qualquer não grava o recorte', assertFails(updateDoc(doc(estranho, 'jogadores2026/r3'), recorte())));
}
