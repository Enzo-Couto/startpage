# Changelog

Todas as mudanças do Tabux. A mesma lista aparece no botão de novidades, ao lado da engrenagem.

## v2.3.2 (2026-12-17)

- Instalação de um comando: install.ps1 (Windows) e install.sh (Linux e macOS) baixam o Tabux, configuram o Firefox (página inicial e nova aba) e, rodados de novo, atualizam.
- O instalador reconhece o Firefox snap do Ubuntu e o da Microsoft Store, e guarda cópia de um autoconfig que já existia.
- O aviso de versão nova e a engrenagem (Atualizações e backup) mostram o comando de instalação do seu sistema, com botão de copiar.
- README com seção de instalação rápida.

## v2.3.1 (2026-12-14)

- Quantidade de notícias proporcional ao layout de cada tema, e um limite por tema na engrenagem (Notícias e previsão).
- Reúne os ajustes da 2.3.0 publicados depois do lançamento: nome Tabux, previsão em todos os temas, laterais no retro e no portal e filtro VHS mais limpo.

## v2.3.0 (2026-12-14)

- O tema "chan" agora se chama "imageboard". O endereço index.html#chan continua funcionando.
- Notícias tech e previsão do tempo também nos temas home, retro e portal (liga e desliga na engrenagem).
- Tema portal reorganizado em 3 colunas alinhadas: buscas, links e relógio/clima/notícias.
- Tema retro: filtro VHS nas janelas e no fundo, só nas janelas, só no fundo ou desligado (na engrenagem).
- Temas portal e retro: notícias e previsão no centro ou nas laterais (na engrenagem).
- O projeto agora se chama Tabux: github.com/Enzo-Couto/tabux. O endereço antigo continua funcionando.
- Aviso quando sai uma versão nova, com botão para baixar o ZIP num clique e ver o que mudou.
- Botão "Procurar atualização" na janela de novidades, e opção para desligar o aviso.

## v2.2.0 (2026-12-14)

- Atalhos de busca próprios: crie, edite e remova na engrenagem (Opções → Atalhos de busca), com %s no lugar do termo.
- Faixa de atalhos em todos os temas: clique para usar, ou em "+ atalho" para criar um.
- Tema home ganhou uma caixa de busca (tecla /).
- Escolha qual busca é usada quando você não digita nenhum atalho.
- !aw (ArchWiki) saiu dos atalhos padrão; dá para adicionar de volta na engrenagem.

## v2.1.0 (2026-12-14)

- Botão de novidades ao lado da engrenagem, com um aviso quando há versão nova. Tecla C.
- A cidade do clima vem em branco por padrão: escolha a sua na engrenagem.

## v2.0.0 (2026-12-14)

- Projeto open source, sob licença MIT.
- Imagens dos temas trocadas por imagens livres, geradas por código.
- Imagens e fundos na engrenagem: imagem do computador, endereço, cor sólida ou gradiente para cada lugar.
- index.html#tema abre direto num tema (#home, #retro, #portal, #chan).
- README com instruções de download e instalação, e modelos de autoconfig do Firefox.

## v1.3.0 (2026-12-14)

- Tema chan: coluna de notícias tech com imagens e coluna com a previsão do tempo de 7 dias.
- Hora em outra cidade escolhida por uma lista, com a hora atual de cada cidade.
- ChatGPT em Dev; categoria Media removida; boards do 4chan abrem a board, não o catálogo.

## v1.2.0 (2026-12-11)

- Novo tema chan, no estilo da página inicial do 4chan, escuro.
- Engrenagem de opções: tema, nome, links em JSON, informações (hora, data, contagens, clima, notas) e backup.

## v1.1.0 (2026-12-11)

- Tema home redesenhado, com fundo topográfico.
- Fonte Space Mono embutida: funciona sem internet.
- Tema portal escuro e ícone da aba que muda com o tema.

## v1.0.0 (2026-12-10)

- Primeira versão: temas home, retro e portal, busca com atalhos (bangs).
