# Tabux

**Tabux** é uma startpage (página inicial / nova aba) para o navegador, inspirada nas threads de startpage do /wg/ e no jeito Linux de fazer as coisas: um arquivo, do seu jeito. É **um único `index.html`**: sem instalar nada, sem servidor, sem conta. Tem 4 temas, busca com atalhos, clima, notícias e uma engrenagem para configurar tudo pelo próprio navegador.

| home | retro |
|---|---|
| ![tema home](docs/home.png) | ![tema retro](docs/retro.png) |
| **portal** | **imageboard** |
| ![tema portal](docs/portal.png) | ![tema imageboard](docs/imageboard.png) |

## Instalação rápida

Um comando baixa o Tabux, coloca numa pasta fixa e, se você quiser, configura o **Firefox** para abrir o Tabux na página inicial e em **toda nova aba**. Rodar o mesmo comando de novo **atualiza** para a versão mais nova.

**Windows** (abra o **PowerShell** e cole):
```powershell
irm https://raw.githubusercontent.com/Enzo-Couto/tabux/main/install.ps1 | iex
```

**Linux e macOS** (abra o **terminal** e cole):
```sh
curl -fsSL https://raw.githubusercontent.com/Enzo-Couto/tabux/main/install.sh | bash
```

O instalador:
- instala em `Documentos\tabux` (Windows) ou `~/tabux` (Linux e macOS);
- pergunta antes de mexer no Firefox, e pede a senha de administrador só para gravar na pasta do Firefox;
- guarda uma cópia (`.bak`) de qualquer autoconfig que já existia;
- no fim, mostra o endereço do Tabux e já copia para a área de transferência, para usar em outro navegador.

Depois é só **fechar o Firefox por completo e abrir de novo**. Quer ver o que o script faz antes? Abra o [`install.ps1`](install.ps1) ou o [`install.sh`](install.sh): são curtos e comentados.

Prefere não rodar comandos? Veja [Instalação manual](#instalação-manual).

## Recursos

- **4 temas:** `home` (escuro minimalista com fundo topográfico), `retro` (janela anos 90 com filtro VHS nas janelas, no fundo, nos dois ou desligado, e notícias e previsão embaixo ou nas laterais), `portal` (portal anos 2000, escuro) e `imageboard` (estilo página inicial de imageboard, escuro). O ícone da aba muda junto com o tema.
- **Busca com atalhos (bangs) personalizáveis:** `!g lofi` ou `lofi !g`. Vêm prontos `!d` DuckDuckGo, `!g` Google, `!yt` YouTube, `!w` Wikipedia, `!gh` GitHub, `!r` Reddit, `!mal` MyAnimeList e `!wb` Wayback Machine, e **você cria os seus** pela engrenagem. Todos os temas mostram uma faixa com os atalhos: clique num para usar, ou em **+ atalho** para criar um. Digitar um endereço (`github.com`) abre o site direto.
- **Engrenagem de opções** (botão ⚙ no canto ou tecla `O`):
  - tema, título, seu nome (saudação) e abrir links em nova aba;
  - **imagens e fundos** de cada tema: imagens incluídas, **imagem do seu computador**, endereço/caminho, **cor sólida** ou **gradiente** (com botão para sortear um);
  - informações do tema imageboard: hora, hora em outra cidade, data, contagens regressivas, clima e notas;
  - **notícias tech com imagens** (qualquer feed RSS) e **previsão do tempo de 7 dias**, em todos os temas;
  - **atalhos de busca**: criar, editar e remover, e escolher a busca padrão;
  - links de todos os temas, editados em JSON;
  - exportar e importar as configurações (backup).
- **Aviso de versão nova:** quando sai uma versão, aparece um aviso com o botão **Baixar**, que baixa o ZIP num clique, e **O que mudou**. Veja [Como atualizar](#como-atualizar).
- **Novidades:** o botão ao lado da engrenagem (ou tecla `C`) mostra o que mudou em cada versão, com uma bolinha laranja quando há versão nova. A lista completa está no [CHANGELOG.md](CHANGELOG.md).
- **Fonte embutida** (Space Mono), então funciona sem internet. Só o clima e as notícias precisam de conexão.

## Instalação manual

Se você usou a [instalação rápida](#instalação-rápida), pode pular esta parte.

### Como baixar

Escolha **um** dos jeitos abaixo e guarde a pasta num lugar fixo (por exemplo, `Documentos/tabux`). Se mover a pasta depois, é preciso atualizar o endereço no navegador.

**Opção 1: baixar o ZIP (mais fácil)**
1. Nesta página do GitHub, clique no botão verde **Code** e depois em **Download ZIP**.
2. Extraia o ZIP. Vai sair uma pasta `tabux-main`; renomeie para `tabux` se quiser.

**Opção 2: com git**
```sh
git clone https://github.com/Enzo-Couto/tabux.git
```
Para atualizar depois: entre na pasta e rode `git pull`. As suas configurações não se perdem, porque ficam salvas no navegador, não nos arquivos.

**Opção 3: com o GitHub CLI**
```sh
gh repo clone Enzo-Couto/tabux
```

Para testar, é só abrir o `index.html` com dois cliques.

### Como usar no navegador

O endereço da página é o caminho do `index.html` com `file:///` na frente, usando barras normais:

| Sistema | Exemplo de endereço |
|---|---|
| Windows | `file:///C:/Users/SEU_USUARIO/Documents/tabux/index.html` |
| Linux | `file:///home/SEU_USUARIO/tabux/index.html` |
| macOS | `file:///Users/SEU_USUARIO/tabux/index.html` |

Dica: abra o `index.html` no navegador e copie o endereço da barra.

#### Firefox: página inicial
**Configurações → Início → Página inicial e novas janelas → Endereços personalizados…** e cole o endereço.

#### Firefox: nova aba
O instalador da [instalação rápida](#instalação-rápida) faz isto sozinho. Para fazer à mão: o Firefox não deixa escolher a página de nova aba pelo menu, e o jeito que funciona é o **autoconfig**: dois arquivos na pasta de instalação do Firefox. Os modelos estão na pasta [`firefox/`](firefox/) deste repositório.

1. Abra o [`firefox/autoconfig.cfg`](firefox/autoconfig.cfg) e troque o endereço em `STARTPAGE` pelo seu.
2. Copie os arquivos para a pasta do Firefox (precisa de permissão de administrador):

| Sistema | `autoconfig.js` vai em | `autoconfig.cfg` vai em |
|---|---|---|
| Windows | `C:\Program Files\Mozilla Firefox\defaults\pref\` | `C:\Program Files\Mozilla Firefox\` |
| Linux (pacote .deb ou tarball) | `/usr/lib/firefox/defaults/pref/` | `/usr/lib/firefox/` |
| macOS | `/Applications/Firefox.app/Contents/Resources/defaults/pref/` | `/Applications/Firefox.app/Contents/Resources/` |

3. Feche o Firefox por completo e abra de novo. A página inicial e as novas abas vão abrir o Tabux.

Observações:
- **Ubuntu com Firefox snap** (o padrão do Ubuntu): a pasta do snap é somente leitura, então o autoconfig não funciona. O instalador detecta isso e oferece configurar só a página inicial. Também dá ou trocar o snap pelo Firefox `.deb` do [repositório APT oficial da Mozilla](https://support.mozilla.org/kb/install-firefox-linux). Faça backup do perfil antes de trocar. Coloque a startpage numa pasta sem ponto no nome (por exemplo `~/tabux`), porque o snap não lê pastas ocultas.
- **Firefox da Microsoft Store** (Windows): a pasta também é protegida. Configure só a página inicial, ou instale o Firefox pelo site da Mozilla.
- Para desfazer, apague os dois arquivos.
- Como o `autoconfig.cfg` também define a página inicial, trocar a página inicial pelas Configurações só dura até fechar o Firefox.

#### Chrome, Edge e Brave
- **Página inicial:** Configurações → Ao iniciar → Abrir uma página específica → cole o endereço.
- **Nova aba:** esses navegadores não aceitam um arquivo local como nova aba. Extensões como a *New Tab Override* até ajudam, mas, no modo de arquivo local, elas carregam só o HTML e as imagens não aparecem. Uma alternativa é publicar a pasta num site estático (por exemplo, GitHub Pages) e usar o endereço `https://` na extensão.

## Como atualizar

O jeito mais fácil é rodar de novo o comando da [instalação rápida](#instalação-rápida): ele baixa a versão nova e substitui os arquivos, sem mexer nas suas configurações. O próprio aviso de versão nova mostra o comando, com um botão para copiar.

O Tabux avisa sozinho quando sai uma versão nova (dá para desligar em *Opções → Atualizações e backup*). Também dá para procurar na mão, no botão de novidades → **Procurar atualização**.

1. Clique em **Baixar** no aviso. O ZIP da versão nova é baixado.
2. Ou, à mão: abra o ZIP e copie os arquivos de dentro da pasta `tabux-main` para a pasta do Tabux, substituindo os antigos. O aviso mostra qual é a sua pasta.
3. Recarregue a página.

Suas configurações, notas e imagens não se perdem, porque ficam salvas no navegador, não nos arquivos. Se você baixou com git, basta rodar `git pull` na pasta.

Uma página aberta direto do disco não pode trocar os próprios arquivos sozinha, por isso a atualização passa pelo comando ou pela cópia manual.

## Personalizando

Quase tudo se ajusta pela **engrenagem**, sem editar arquivos:

- **Links:** em *Opções → Links*, no formato
  ```json
  {
    "general": [["YouTube", "https://www.youtube.com"], ["Reddit", "https://www.reddit.com"]],
    "dev": [["GitHub", "https://github.com"]]
  }
  ```
  Cada chave é uma categoria. O tema retro mostra as 4 primeiras.
- **Atalhos de busca:** em *Opções → Atalhos de busca* (ou no **+ atalho** de qualquer tema). Cada atalho tem um código (`tb`), um nome (`Tecnoblog`) e o endereço de busca com `%s` no lugar do termo (`https://tecnoblog.net/?s=%s`). Para descobrir o endereço, pesquise algo no site, copie o endereço da página de resultados e troque o termo por `%s`. Use `%r` se o site precisar do termo sem codificar (como o Wayback Machine).
- **Imagens e fundos:** em *Opções → Imagens e fundos*, para cada lugar (imagem lateral do home, fundo e janela do retro, fundo do portal, imagem do imageboard). Imagens enviadas do computador ficam salvas no navegador, reduzidas para no máximo 1600 px. Você também pode colocar arquivos na pasta e usar o nome no campo *endereço ou caminho* (por exemplo, `meu-wallpaper.jpg`).
- **Notícias:** aparecem em todos os temas. Troque o feed RSS ou desligue em *Opções → Notícias e previsão*. O padrão é o do Tecnoblog.
- **Clima:** a cidade vem em branco; escolha a sua em *Opções → Informações → Cidade do clima*. A previsão de 7 dias, que aparece em todos os temas, usa a mesma cidade.
- **Abrir num tema específico:** use `index.html#home`, `#retro`, `#portal` ou `#imageboard` no endereço. Isso não muda o tema salvo.

Para mudar os **padrões** (para quem baixar a sua versão), edite `DEFAULT_LINKS` e `DEFAULTS` no começo do `<script>` do `index.html`.

### Atalhos de teclado

| Tecla | Ação |
|---|---|
| `/` | vai para a busca |
| `T` | próximo tema |
| `O` | abre as opções |
| `C` | abre as novidades |
| `N` | notas (tema imageboard) |
| `Esc` | fecha a janela aberta / limpa a busca |

## Seus dados e privacidade

- As configurações, as notas e as imagens enviadas ficam no `localStorage` do navegador, só na sua máquina. Limpar os dados do navegador apaga tudo, então use **Exportar** de vez em quando.
- A página só acessa a internet para:
  - **clima:** [Open-Meteo](https://open-meteo.com) (gratuita, sem conta); a cidade é enviada para buscar a previsão;
  - **notícias:** [rss2json.com](https://rss2json.com), que converte o feed RSS (os sites não deixam uma página local ler o feed direto); só o endereço do feed é enviado;
  - **atualizações:** o arquivo [`version.json`](version.json) deste repositório, em `raw.githubusercontent.com`, no máximo a cada 6 horas; nada seu é enviado;
  - as imagens das notícias e os links que você clicar.
- Desligar o clima, as notícias e o aviso de atualização na engrenagem deixa a página 100% offline.

## Estrutura

```
index.html        a página inteira (HTML, CSS e JS, com a fonte embutida)
*.jpg             imagens padrão dos temas
fonts/OFL.txt     licença da fonte Space Mono
firefox/          modelos de autoconfig para a nova aba do Firefox
install.ps1       instalador e atualizador para Windows (PowerShell)
install.sh        instalador e atualizador para Linux e macOS
docs/             capturas de tela deste README
CHANGELOG.md      o que mudou em cada versão
version.json      versão atual, lida pelo aviso de atualização
scripts/          release.py: gera version.json e CHANGELOG.md a partir do index.html
```

## Lançando uma versão (para quem mantém)

1. Acrescente a versão nova no topo de `const CHANGELOG = [...]` no `index.html`.
2. Rode `python scripts/release.py`, que atualiza o `version.json` e o `CHANGELOG.md`.
3. Faça o commit e o push. Quem usa o Tabux vê o aviso na próxima vez que ela consultar o GitHub.

Num fork, troque `REPO` (perto de `UPDATE_URL`, no `index.html`) pelo seu `usuário/repositório`.

## Créditos

- Visual do tema **imageboard** inspirado em [olbaplegal/startpage](https://github.com/olbaplegal/startpage) e na página inicial do 4chan.
- Fonte [Space Mono](https://github.com/googlefonts/spacemono), SIL Open Font License 1.1 ([`fonts/OFL.txt`](fonts/OFL.txt)).
- `retro-side.jpg`: recorte de *Belshazzar's Feast* (1820), de John Martin, obra em domínio público.
- `home-side.jpg`, `retro-bg.jpg` e `portal-bg.jpg`: geradas por código para este projeto, sob a mesma licença MIT.
- Clima: [Open-Meteo](https://open-meteo.com). Notícias: [rss2json](https://rss2json.com).

## Licença

[MIT](LICENSE). Pode usar, modificar e distribuir à vontade, mantendo o aviso de autoria.
