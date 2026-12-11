# Vila do Bitcoin 🏘️₿

Jogo educativo web para ensinar Bitcoin para crianças, construído com Spring Boot + Thymeleaf + HTMX.

## Stack

| Camada | Tecnologia |
|---|---|
| Backend | Spring Boot 3.2 + Kotlin |
| Templates | Thymeleaf  |
| Interatividade | HTMX  |
| Banco de dados | H2  |

---


Acesse: https://vila-do-bitcoin.onrender.com/

## Modo Rei · Sete dias no trono

Abra `/rei.html` ou entre pela página inicial. O modo funciona com arquivos estáticos, sem login. Para testar isoladamente, execute `python3 -m http.server 8000 --directory src/main/resources/static` e abra http://localhost:8000/rei.html.

- Execute `node src/test/rei.test.mjs` com Node 24 para percorrer todas as decisões.
- O navegador guarda as escolhas, o recorde e os finais na chave `vila-rei-v1`. Ao alterar a ordem das decisões, migre os índices ou versione a chave.
- A pontuação é local e editável. Um ranking competitivo precisaria recalcular partidas no servidor.
- Os efeitos econômicos são regras de ficção. Nenhum saldo ou segredo real é usado.

### Próximo teste com jogadores

Observe se o jogador inicia outra partida espontaneamente. Pergunte qual decisão ele mudaria e por quê. Se as respostas citarem apenas números, reforce a história dos personagens. Se citarem Lia ou Bento, teste uma campanha do ponto de vista deles.

Para avaliar receita, apresente a responsáveis ou educadores uma expansão de compra única com novas histórias e material para discussão. Valide interesse antes de integrar pagamentos. Mantenha a primeira campanha completa gratuita e sem vantagens pagas.
