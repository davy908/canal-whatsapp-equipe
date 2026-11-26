// O vaivém do canal: busca pedidos no serviço da VPS, entrega ao Claude e leva as aprovações ao WhatsApp.
// Recebe a rede e o MCP por fora (servico, notificar) para os testes rodarem sem nenhum dos dois.
//
// Um serviço atende a equipe toda e a chave diz de quem é o canal. No serviço, o dono tem o nome dele
// ("maria"); para o Claude ele é sempre "dono". Este arquivo faz a troca nos dois sentidos.
import { entender, entenderContato, mensagemDeAprovacao } from "./logica.mjs";

const VALIDADE_APROVACAO_MS = 30 * 60 * 1000; // aprovação velha não vale: o Claude já seguiu ou desistiu
const DONO = "dono";
const PESSOA_DO_SERVICO_ANTIGO = "davy"; // serviço de uma pessoa só, de antes de /api/status dizer `pessoa`
const NOME_DE_PESSOA = /^[a-z][a-z0-9_-]{0,29}$/;

export class Canal {
  constructor({ servico, notificar, relogio = () => Date.now(), registrar = () => {} }) {
    this.servico = servico; // { quemSou(), pegarPedidos(), enviar(para, texto), responderContato(para, texto) }
    this.notificar = notificar; // (method, params) => Promise
    this.relogio = relogio;
    this.registrar = registrar;
    this.aprovacoesAbertas = new Map(); // código -> quando foi pedida
    this.pessoa = null;
  }

  // O nome do dono no serviço. Perguntado uma vez; nome inválido para tudo em vez de chutar.
  async dono() {
    if (this.pessoa === null) {
      const status = await this.servico.quemSou();
      if (!status || !("pessoa" in status)) {
        this.pessoa = PESSOA_DO_SERVICO_ANTIGO;
      } else if (typeof status.pessoa === "string" && NOME_DE_PESSOA.test(status.pessoa)) {
        this.pessoa = status.pessoa;
      } else {
        throw new Error("o serviço não disse de quem é esta chave");
      }
    }
    return this.pessoa;
  }

  async rodada() {
    const pedidos = await this.servico.pegarPedidos();
    for (const pedido of pedidos) {
      await this.#tratar(pedido);
    }
    return pedidos.length;
  }

  async #tratar(pedido) {
    const eu = await this.dono();
    const de = pedido.de ?? eu; // serviço antigo não manda `de`: tudo era do dono
    const meta = { pedido_id: String(pedido.id), hora: String(pedido.recebida_em ?? "") };
    if (de !== eu) {
      // Contato liberado: entrega tudo, marcando o que é pedido. Aprovação nunca vem de contato.
      // Um contato chamado "dono" não pode se passar pelo dono para o Claude.
      const { tipo, texto } = entenderContato(pedido.texto);
      const formato = String(pedido.tipo ?? "texto");
      this.registrar(`mensagem ${pedido.id} de contato entregue`);
      await this.notificar("notifications/claude/channel", {
        content: texto || `[${formato} sem texto]`,
        meta: { ...meta, de: de === DONO ? "contato_dono" : de, tipo, formato },
      });
      return;
    }
    const entendido = entender(pedido.texto);
    if (entendido.tipo === "aprovacao") {
      await this.#responderAprovacao(entendido);
    } else if (entendido.tipo === "pedido") {
      this.registrar(`pedido ${pedido.id} entregue`);
      await this.notificar("notifications/claude/channel", { content: entendido.texto, meta: { ...meta, de: DONO, tipo: "pedido" } });
    }
  }

  async #responderAprovacao({ codigo, comportamento }) {
    const pedidaEm = this.aprovacoesAbertas.get(codigo);
    if (pedidaEm === undefined || this.relogio() - pedidaEm > VALIDADE_APROVACAO_MS) {
      this.aprovacoesAbertas.delete(codigo);
      await this.servico.enviar(await this.dono(), `🤖 Não tem aprovação aberta com o código ${codigo}.`);
      return;
    }
    this.aprovacoesAbertas.delete(codigo);
    this.registrar(`aprovacao ${codigo} ${comportamento}`);
    await this.notificar("notifications/claude/channel/permission", { request_id: codigo, behavior: comportamento });
  }

  async pedidoDeAprovacao(params) {
    const codigo = String(params.request_id ?? "").toLowerCase();
    if (!/^[a-km-z]{5}$/.test(codigo)) return;
    this.aprovacoesAbertas.set(codigo, this.relogio());
    await this.servico.enviar(await this.dono(), mensagemDeAprovacao({ ...params, request_id: codigo }));
  }
}
