// Serviço falso, só para testar o instalar.ps1 e o convidar.ps1 sem tocar no canal de verdade.
//
//   node tests/servidor_de_convite_falso.mjs 8765
//   powershell -ExecutionPolicy Bypass -File instalar.ps1 -Convite http://127.0.0.1:8765/convite/<código impresso> -Kit . -SemNavegador -MinutosParaEscanear 1
//
// Imprime o código do convite ao subir. O convite vale uma vez; o status passa a "conectado" depois de
// três consultas, como se a pessoa tivesse escaneado o QR.
import { createHash, randomBytes } from "node:crypto";
import { createServer } from "node:http";

const porta = Number(process.argv[2] ?? 8765);
const resumo = (texto) => createHash("sha256").update(texto, "utf8").digest("hex");
const codigo = randomBytes(32).toString("base64url");
const convites = new Map([[resumo(codigo), { pessoa: "maria", usado: false }]]);
const chaves = new Map(); // resumo da chave -> pessoa
let consultas = 0;
const QR = "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==";

function responder(res, status, dados) {
  res.writeHead(status, { "Content-Type": "application/json; charset=utf-8", "Cache-Control": "no-store" });
  res.end(JSON.stringify(dados));
}

async function lerCorpo(req) {
  let corpo = "";
  for await (const pedaco of req) corpo += pedaco;
  return corpo ? JSON.parse(corpo) : {};
}

function pessoaDaChave(req) {
  const [tipo, chave] = (req.headers.authorization ?? "").split(" ");
  return tipo === "Bearer" && chave ? chaves.get(resumo(chave)) : undefined;
}

createServer(async (req, res) => {
  const { pathname } = new URL(req.url, "http://x");
  console.log(req.method, pathname.replace(/convite\/.+/, "convite/<código>"));
  if (req.method === "POST" && pathname === "/api/convites/resgatar") {
    const { convite } = await lerCorpo(req);
    const achado = convites.get(resumo(String(convite ?? "")));
    if (!achado) return responder(res, 404, { erro: "convite_desconhecido" });
    if (achado.usado) return responder(res, 410, { erro: "convite_usado" });
    achado.usado = true;
    const chave = randomBytes(32).toString("hex");
    chaves.set(resumo(chave), achado.pessoa);
    return responder(res, 200, { pessoa: achado.pessoa, chave, url: `http://127.0.0.1:${porta}` });
  }
  if (req.method === "POST" && pathname === "/api/convites") {
    if (req.headers.authorization !== "Bearer " + "a".repeat(64)) return responder(res, 401, { erro: "nao_autorizado" });
    const { pessoa } = await lerCorpo(req);
    const novo = randomBytes(32).toString("base64url");
    convites.set(resumo(novo), { pessoa, usado: false });
    return responder(res, 201, { pessoa, link: `https://canal.exemplo/convite/${novo}`, expira_em: "2026-12-06T12:00:00Z" });
  }
  const pessoa = pessoaDaChave(req);
  if (pathname === "/api/status" || pathname === "/api/qr") {
    if (!pessoa) return responder(res, 401, { erro: "nao_autorizado" });
    if (pathname === "/api/qr") return responder(res, 200, { estado: "aguardando_qr", qr: QR });
    consultas += 1;
    return responder(res, 200, { pessoa, estado: consultas > 3 ? "conectado" : "aguardando_qr" });
  }
  responder(res, 404, { erro: "nao_encontrado" });
}).listen(porta, "127.0.0.1", () => {
  console.log(`convite: http://127.0.0.1:${porta}/convite/${codigo}`);
});
