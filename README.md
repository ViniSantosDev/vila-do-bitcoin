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

## RPG • A Feira Livre

Entre por **Explorar a vila** ou abra `/vila.html` no servidor estático indicado acima. O mapa em Canvas 2D usa módulos JavaScript locais. Clique ou toque em personagens e recursos para seguir o caminho e interagir. No teclado, use WASD ou setas e E sobre o alvo. M abre a mochila. “Ir até lá” segue a missão principal.

A aventura e o Modo Rei têm salvamentos independentes. A chave local `vila-feira-1` guarda a jornada atual. A opção Nova jornada apaga apenas esse progresso após confirmação. Moedas e sats são fictícios.

Execute `node src/test/aventura.test.mjs` com Node 24 para validar caminhos, bloqueio do rio e objetivos. Para verificar os finais, recarregue após assar o pão e experimente estas rotas em partidas separadas.

- Reúna madeira com Bento, aceite sats e funde a guilda.
- Contrate Bento, aceite moedas e compre a licença.
- Escolha a caravana na conversa final. Depois encontre os três selos para liberar a capa azul.

## Minha fazenda • Vida na vila

Abra `/vila.html?fazenda` ou use o botão na aventura. O mapa é compartilhado, mas o progresso da fazenda fica na chave local `vila-safra-1`, separado das outras campanhas. Limpar dados do navegador apaga a partida. O tempo avança apenas quando você dorme em casa.

1. Escolha um canteiro marrom ao sul da cabana. Plante e regue. Trigo precisa de uma noite regada e abóbora de duas.
2. Trabalhe com Bento e volte para dormir. Leia o boletim ao acordar. O duque pode exigir alimentos, imposto ou pedágio. Também há chuva, festa com emissão de moeda e feira especial.
3. Colha e visite Nina. Venda, reponha sementes ou guarde sats. A taxa de troca é simulada e varia a cada dia. Não há dinheiro real.
4. Melhore a casa três vezes e acumule 1.000 sats. A rotina continua após a meta. O painel Patrimônio registra os últimos sete fechamentos antes da cobrança noturna.

Para testar, use `node src/test/safra.test.mjs` com Node 24. A simulação cobre 120 dias e usa sorteios controlados, sem relógio externo.

## Cliente nativo em Godot

Abra `godot-client/project.godot` no Godot 4.7.2 padrão e pressione F5. O primeiro capítulo para desktop roda offline. Veja [controles e roteiro](godot-client/LEIA-ME.txt). Use **R** para ver os destinos de Bento, Nina e Duque. Os turnos começam às 6h, 10h, 14h e 18h. Na última etapa eles voltam a pé para a carpintaria, a feira e o salão da Coroa. Use **E** junto à porta. A poltrona avança o relógio até o próximo turno, a mesa abre o livro local e a ponta do tapete leva de volta à rua. Gastar energia também avança o tempo. Dormir sorteia o próximo evento. A economia e o salvamento são independentes da versão web.

Com o Godot no PATH, execute dentro de `godot-client`:

```sh
godot --headless --editor --quit
godot --headless --script tests/jornada.gd -- --test
godot --headless --script tests/bairros.gd -- --test
mkdir -p build/windows build/linux
godot --headless --export-release Windows
godot --headless --export-release Linux
```

A exportação precisa dos modelos oficiais da mesma versão. Distribua o executável com o PCK e os avisos de licença do Godot. O teste usa coordenadas para interagir com os locais e verifica colisões na ponte. Por padrão não lê nem grava o save. Para testar persistência no Linux use um diretório descartável com `XDG_DATA_HOME=$(mktemp -d) VILA_TEST_SAVE=1` antes do comando de teste.

### Correio da vila

Pressione C ao ar livre para disputar uma prova de charrete. O correio empresta a primeira viagem paga. Novas entregas pagas exigem veículo e licença. O treino é gratuito. Cada dia de jogo permite um prêmio. Ouro, prata e bronze concedem 3, 2 e 1 pontos de reputação. As próximas rotas abrem com 3 e 6 pontos. Os recordes e a sombra ficam no save local. Corridas em andamento não são retomadas ao fechar o jogo.

Teste em godot-client com `godot --headless --script tests/correio.gd -- --test`. O teste conduz o corpo físico pelas três rotas e verifica tempo, pausa, reputação, prêmios, vencimento e renovação.

### Fronteiras • Alianças da vila

No cliente Godot, V abre viagens e objetivos. A campanha conecta pecuária, pesca de precisão, extração de minério e comércio regional. A escolha no conselho altera os decretos pelos dias seguintes. A construção usa peças decorativas posicionadas livremente, com limite de 12 por área. O banco simula indisponibilidade de custódia a cada quinto dia. Não há chaves ou fundos reais.

Execute `godot --headless --script tests/fronteiras.gd -- --test` em godot-client. O teste cobre as áreas interativas, produção, pesca, estações, banco e ambos os pactos. O save é compartilhado com o cliente anterior, sem garantia de leitura dos campos novos por versões antigas.

### Atelier • Arte e som

O cliente usa atlas de retratos, expressões, passos, construções e objetos, com créditos e organização em [art/CREDITOS.md](godot-client/art/CREDITOS.md). Os diálogos quebram linhas e paginam conforme o número de opções. Espaço revela ou avança texto, PgUp volta e Enter confirma a opção. F9 ajusta volumes e texto instantâneo, e F8 silencia a reprodução. As preferências ficam nos arquivos locais audio.cfg e texto.cfg.

A trilha tem seis temas e quatro ambientes sintetizados, descritos em [audio/CREDITOS.md](godot-client/audio/CREDITOS.md). Os OGG já estão prontos para rodar. O gerador opcional exige numpy e FFmpeg.

Além dos testes anteriores, execute em godot-client:

```sh
godot --headless --script tests/apresentacao.gd -- --test
```

Para gravar uma demonstração encenada usando a engine, execute com saída gráfica:

```sh
godot --script tools/visita.gd --write-movie visita.avi --fixed-fps 30 -- --test
```
