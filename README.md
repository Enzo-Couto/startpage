# startpage

Startpage pessoal para o Firefox, inspirada nas threads de startpage do /wg/.

Quatro temas: **home** (escuro minimalista), **retro** (janela anos 90), **portal** (portal anos 2000, escuro) e **chan** (estilo página inicial do 4chan, escuro).

## Engrenagem (opções)
Botão ⚙ no canto inferior direito (ou tecla `O`):
- tema, título, seu nome (saudação), abrir links em nova aba
- imagem do tema chan (as do repositório ou qualquer caminho/URL)
- informações do tema chan: hora, outro fuso, data, contagens regressivas, clima (Open-Meteo) e notas
- colunas laterais do tema chan: notícias tech com imagens (feed RSS via rss2json, padrão Tecnoblog) e previsão de 7 dias (Open-Meteo)
- links de todos os temas, editados em JSON
- exportar / importar as configurações

Tudo fica salvo no `localStorage` do navegador.

## Atalhos
`T` próximo tema · `O` opções · `N` notas (tema chan) · `/` busca · `Esc` fecha / limpa

Bangs na busca: `!g !d !yt !w !gh !r !aw !mal !wb`

## Uso
Firefox → Configurações → Início → Página inicial → endereço personalizado `file:///caminho/para/index.html`.
Para a nova aba, use um `autoconfig.cfg` com `AboutNewTab.newTabURL`.
