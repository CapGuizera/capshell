<div align="center">

# capshell

**Uma barra moderna para Hyprland + HyDE, feita em [Quickshell](https://quickshell.org).**
Pílulas flutuantes, painel com abas, popups de rede, VPN, Bluetooth, som e Discord,
seguindo as cores do tema do HyDE ou as cores que você escolher.

![capshell](docs/screenshots/hero.webp)

[English](README.md)

</div>

---

## Sumário

- [O que vem nela](#o-que-vem-nela)
- [Antes de começar (Arch + HyDE do zero)](#antes-de-começar-arch--hyde-do-zero)
- [Instalação](#instalação)
- [Como usar](#como-usar)
- [Cores e temas](#cores-e-temas)
- [VPN (NetworkManager e arquivos OpenVPN)](#vpn-networkmanager-e-arquivos-openvpn)
- [Configuração](#configuração)
- [Comandos](#comandos)
- [Voltar para a Waybar / desinstalar](#voltar-para-a-waybar--desinstalar)
- [Problemas comuns](#problemas-comuns)
- [Como funciona por dentro](#como-funciona-por-dentro)
- [Créditos e licença](#créditos-e-licença)

---

## O que vem nela

![barra](docs/screenshots/bar.webp)

Da esquerda para a direita:

| Pílula | O que mostra | Clique |
|---|---|---|
| Logo do Arch + workspaces | workspaces 1 a 5 sempre visíveis, mais as ocupadas | logo: menu do HyDE · botão direito: abrir apps · número: troca de workspace · rolar: próxima/anterior |
| Janela em foco | app em negrito + título (`kitty ~/.config/hypr`) | |
| Data e hora | dia, data e relógio | abre o painel na aba **Visão geral** |
| Música | o que está tocando (YouTube Music no navegador, Spotify, mpv...) com linha de progresso | abre a aba **Mídia** · botão de pause · rolar: próxima/anterior |
| `‹` | bandeja do sistema (nm-applet, Discord, udiskie...) recolhida | expande os ícones |
| Discord / Telegram | bolinha quando chega mensagem nova | popup de mensagens · botão direito: abre o app |
| Clima e CPU | temperatura lá fora e uso da CPU | abas **Clima** e **Desempenho** |
| Rede, VPN, Bluetooth, som | estado de cada um | popup de cada um · som: rolar muda o volume, botão do meio muta |
| Engrenagem, menu e energia | | aba **Ajustes** · menu do HyDE · menu de desligar do HyDE (o mesmo de sempre) |

### Painel (5 abas)

| Visão geral | Mídia |
|---|---|
| ![](docs/screenshots/dash-overview.webp) | ![](docs/screenshots/dash-media.webp) |
| **Desempenho** | **Clima** |
| ![](docs/screenshots/dash-performance.webp) | ![](docs/screenshots/dash-weather.webp) |
| **Ajustes** | |
| ![](docs/screenshots/dash-settings.webp) | |

- **Visão geral:** clima, usuário e uptime, relógio grande, calendário, CPU/memória/disco e a música com a capa girando. Passe o mouse no avatar e clique no lápis para escolher sua foto.
- **Mídia:** capa do álbum (em HD no YouTube / YouTube Music, mesmo o navegador entregando só uma miniatura de 60 px), visualizador de áudio (cava), progresso, controles, volume do player e as outras fontes de áudio abertas.
- **Desempenho:** temperatura da CPU e da GPU (NVIDIA ou AMD), memória, rede e disco.
- **Clima:** agora, próximas horas e próximos 5 dias ([Open-Meteo](https://open-meteo.com), grátis e sem cadastro).
- **Ajustes:** Wi-Fi, Bluetooth, Foco (não perturbe), Luz noturna, Modo avião e Cafeína (não deixa a tela apagar), mais volume, brilho, microfone e as cores da barra.

### Popups

| Rede | VPN | Bluetooth | Som |
|---|---|---|---|
| ![](docs/screenshots/pop-network.webp) | ![](docs/screenshots/pop-vpn.webp) | ![](docs/screenshots/pop-bluetooth.webp) | ![](docs/screenshots/pop-sound.webp) |

| Discord | Menu do HyDE |
|---|---|
| ![](docs/screenshots/pop-messages.webp) | ![](docs/screenshots/pop-hyde.webp) |

- **Rede:** redes Wi-Fi com senha digitada ali mesmo; sem placa Wi-Fi, mostra o cabo (IP, velocidade, tráfego).
- **VPN:** perfis do NetworkManager (WireGuard, OpenVPN...) e seus próprios arquivos `.ovpn`, um clique para conectar ou desconectar. Veja [VPN](#vpn-networkmanager-e-arquivos-openvpn).
- **Discord:** as últimas mensagens que chegaram como notificação e, se você estiver numa chamada de voz, botões de mudo e surdo. Esses botões valem só neste PC: o Discord não fica sabendo.
- **Menu do HyDE:** as mesmas opções do menu da Waybar (animações, wallpaper, tema, modo do wallbash, fluxos, tela de bloqueio, hyprsunset, shaders, atalhos) e mais as cores da barra. Abre pelo botão `≡` e pelo logo do Arch.

---

## Antes de começar (Arch + HyDE do zero)

Se você **já usa o HyDE**, pule para a [Instalação](#instalação).

Se acabou de instalar o Arch:

1. **Instale o Arch** com o `archinstall` (perfil *minimal* serve). Escolha **NetworkManager** como rede e crie um usuário com **sudo**.
2. **Entre com seu usuário** (não como root) e instale o git:
   ```bash
   sudo pacman -S --needed git base-devel
   ```
3. **Instale o HyDE** (ele já traz o Hyprland, a Waybar, os temas e tudo mais):
   ```bash
   git clone --depth 1 https://github.com/HyDE-Project/HyDE ~/HyDE
   cd ~/HyDE/Scripts
   ./install.sh
   ```
   Siga as perguntas e reinicie no final.
4. Faça login. Você deve ver o Hyprland com a Waybar do HyDE em cima. Pronto para a capshell.

> **Dica:** no HyDE o terminal abre com `SUPER + T` e `SUPER + /` mostra todos os atalhos.

---

## Instalação

Abra um terminal e rode:

```bash
git clone https://github.com/CapGuizera/capshell ~/capshell
cd ~/capshell
./install.sh
```

O instalador:

1. instala o que faltar com o `pacman`, pedindo sua senha só nessa hora: `quickshell`, `python`, `networkmanager`, `cava`, as fontes `inter-font` e `ttf-jetbrains-mono`, `qt6-svg` e `qt6-5compat`;
2. copia a barra para `~/.config/quickshell/capshell/` e o comando `capshell` para `~/.local/bin/`;
3. cria `~/.config/capshell/config.json` com as opções padrão;
4. coloca o template de cores `capshell.dcol` no wallbash do HyDE, para a barra seguir o tema;
5. acrescenta **uma linha** no fim do `~/.config/hypr/hyprland.lua` (antes faz um backup `.bak-capshell-*`):
   ```lua
   pcall(require, "capshell")
   ```
6. pergunta se já pode trocar a Waybar pela capshell.

Respondeu "sim"? A barra nova já aparece. Se não, rode `capshell use-capshell` quando quiser, ou faça logout e login.

Opcionais, para Bluetooth, para as telas de ajuste do botão direito e para escolher o avatar:

```bash
sudo pacman -S bluez bluez-utils blueman pavucontrol zenity imagemagick
sudo systemctl enable --now bluetooth
```

> Nada do HyDE é apagado. A Waybar continua instalada e volta com `capshell use-waybar`.

---

## Como usar

- **Clique esquerdo** abre o popup ou a aba correspondente; clicar de novo, clicar fora ou apertar `Esc` fecha.
- **Botão direito** faz o atalho mais útil: no logo abre o lançador de apps, no Discord abre o Discord, na rede/Bluetooth/som abre a tela de configuração completa, na CPU abre o monitor do sistema, no botão de desligar abre o outro estilo do menu do HyDE.
- **Rolar o mouse:** nas workspaces troca de workspace, no som muda o volume, na música pula de faixa.
- **Música:** qualquer player que fale MPRIS aparece: YouTube Music ou YouTube no Firefox/Chrome, Spotify, mpv, VLC... Com vários abertos, escolha qual controlar em **Mídia > Fontes**.
- **Discord/Telegram:** a barra guarda as últimas mensagens que chegaram como notificação. Se as notificações do Discord estiverem desligadas, a lista fica vazia.
- **Avatar:** passe o mouse nele na **Visão geral** e clique no lápis. A foto é recortada em quadrado e salva em `~/.config/capshell/avatar.png` (o `~/.face` e a tela de login não são tocados).

---

## Cores e temas

Por padrão a barra usa as cores do **wallbash** do HyDE. Os atalhos de sempre continuam valendo e a barra muda junto, sem reiniciar:

| Atalho | O que faz |
|---|---|
| `SUPER + SHIFT + T` | escolher tema |
| `SUPER + SHIFT + W` | escolher wallpaper |
| `SUPER + ALT + →` / `←` | próximo / anterior wallpaper |
| `SUPER + SHIFT + R` | modo do wallbash (cores do wallpaper, do tema, claro/escuro) |

| Agency | Catppuccin Macchiato |
|---|---|
| ![](docs/screenshots/theme-Agency.webp) | ![](docs/screenshots/theme-Catppuccin-Macchiato.webp) |
| **Obsidian Purple** | **DEVGRU** |
| ![](docs/screenshots/theme-Obsidian-Purple.webp) | ![](docs/screenshots/theme-DEVGRU.webp) |

**Escolhendo as cores você mesmo:** abra **menu do HyDE > Cores da barra** (ou a aba **Ajustes**):

- **Destaque:** a primeira bolinha segue o wallpaper; as outras são cores fixas; ou digite qualquer hex (`ff79c6`) e clique em **Aplicar**.
- **Fundo:** *Wallpaper* (do wallbash), *Tingido* (escuro, puxado para a sua cor de destaque) ou *Preto*.
- **Cor personalizada:** clique na bolinha ao lado do campo hex para abrir um seletor visual (quadrado de saturação/brilho e barra de matiz), ou no conta-gotas para pegar qualquer cor da tela (precisa do `hyprpicker`).
- **Terminal:** *Automático* segue o fundo da barra: com *Wallpaper* o terminal fica com as cores do HyDE e translúcido, com *Tingido* ou *Preto* ganha a cor da barra e fica opaco. *Escuro* deixa o terminal sempre escuro e opaco, seja qual for o fundo da barra. Escreve `~/.config/kitty/capshell.conf`, e a regra de opacidade fica no `hypr/capshell.lua`.
- **Sistema todo** (ligado por padrão): terminal, apps GTK e Qt, rofi e bordas das janelas usam as mesmas cores, mesmo com um wallpaper de outras cores. A capshell reescreve a paleta do HyDE do wallpaper atual com a sua cor e pede para o HyDE repintar (`scripts/syscolors.py`), e repete isso a cada troca de wallpaper. Desligue, ou escolha a bolinha do wallpaper e o fundo *Wallpaper*, para voltar às cores do HyDE (a paleta original fica guardada em `~/.cache/capshell/syscolors/`).

| Destaque rosa, fundo tingido | Destaque verde, fundo preto |
|---|---|
| ![](docs/screenshots/custom-pink.webp) | ![](docs/screenshots/custom-green.webp) |

A escolha fica em `~/.config/capshell/colors.json`. Para voltar a seguir o tema, escolha a bolinha do wallpaper e o fundo *Wallpaper*.

Os atalhos de **layout da Waybar** (`SUPER + ALT + ↑/↓`) não fazem nada enquanto a capshell estiver ligada, porque a Waybar está desligada.

---

## VPN (NetworkManager e arquivos OpenVPN)

O popup de VPN mostra:

1. **Perfis do NetworkManager** (WireGuard, OpenVPN...): um clique conecta ou desconecta, sem senha.
2. **Arquivos OpenVPN** (`.ovpn`), como os de lab do Hack The Box / TryHackMe. Eles vêm de:
   - um arquivo de lista, uma linha `nome|/caminho/arquivo.ovpn` por perfil, por padrão `~/.capvpn_list` (o mesmo formato do script CapVPN), e/ou
   - `"vpn": { "openvpn": [...] }` no `config.json`.

   Ao clicar num perfil, a senha é pedida no próprio popup (vai direto para o `sudo`, como no script CapVPN, e não é guardada; se o sudo já estiver liberado, conecta sem pedir), derruba o outro perfil OpenVPN se houver um rodando e sobe o novo em segundo plano. O popup mostra *Conectando…* até o túnel pegar IP, e depois o IP e um cronômetro. O log fica em `$XDG_RUNTIME_DIR/capshell-openvpn.log`. Só os processos OpenVPN dos perfis da sua lista são derrubados, nunca os do NetworkManager.
3. **Outros túneis** (ZeroTier, Tailscale, um WireGuard que você subiu na mão) aparecem como **só leitura**: a barra nunca mexe neles.

Exemplo de `~/.capvpn_list`:

```
HTB Academy|/home/voce/vpn/academy.ovpn
HTB Labs|/home/voce/vpn/lab_voce.ovpn
```

Precisa do `openvpn` (`sudo pacman -S openvpn`). Prefere a janela de senha do sistema? Use `"vpn": { "auth": "polkit" }` (usa o `pkexec` e um agente do polkit, como o `hyprpolkitagent` do HyDE).

---

## Configuração

Tudo é opcional. Edite com `capshell config` (ou abra `~/.config/capshell/config.json`). Ao salvar, a barra relê sozinha.

```jsonc
{
    "language": "auto",          // "auto" (segue o $LANG), "pt" ou "en"
    "workspaces": 5,             // quantas workspaces ficam sempre visíveis
    "clock24h": true,
    "showSeconds": false,
    "avatar": "",                // foto do usuário; vazio = ~/.config/capshell/avatar.png, depois ~/.face
    "tray": true,                // bandeja do sistema atrás da setinha
    "excludeScreens": [],        // monitores que nunca recebem barra, ex.: ["HEADLESS-2"]
    "weather": {
        "city": "",              // ex.: "Curitiba". Vazio = cidade aproximada pelo IP
        "latitude": null,        // ou coordenadas exatas
        "longitude": null,
        "units": "metric"        // "metric" (°C, km/h) ou "imperial" (°F, mph)
    },
    "messengers": {
        "capture": true,         // false = não guarda as mensagens do Discord/Telegram
        "discord": "discord",    // comando para abrir o Discord (ex.: "vesktop")
        "telegram": "Telegram"
    },
    "vpn": {
        "openvpnList": "~/.capvpn_list",
        "openvpn": [],           // ex.: [{ "name": "Lab", "config": "~/vpn/lab.ovpn" }]
        "auth": "sudo"           // "sudo" (senha digitada no popup) ou "polkit" (janela do sistema)
    },
    "media": {
        "hdCovers": true,        // capas em HD no YouTube / YouTube Music (de i.ytimg.com)
        "ignore": ["web.whatsapp.com", "web.telegram.org", "discord.com"]
                                 // sites cujo áudio (mensagem de voz) nunca substitui a música na barra
    },
    "commands": {                // o que cada botão roda
        "launcher": "hyde-shell rofilaunch",
        "power": "hyde-shell logoutlaunch 2",
        "powerAlt": "hyde-shell logoutlaunch 1",
        "networkSettings": "nm-connection-editor",
        "bluetoothSettings": "blueman-manager",
        "soundSettings": "pavucontrol",
        "systemMonitor": "hyde-shell system.monitor"
    }
}
```

O arquivo de verdade é JSON puro: os comentários acima são só explicação, não os copie.

---

## Comandos

| Comando | O que faz |
|---|---|
| `capshell use-capshell` | liga a capshell (e ela fica nos próximos logins) |
| `capshell use-waybar` | volta para a Waybar do HyDE (e ela fica nos próximos logins) |
| `capshell restart` | reinicia a barra |
| `capshell status` | mostra o que está rodando |
| `capshell config` | abre o arquivo de configuração |
| `capshell logs` | mostra o log, para quando algo der errado |
| `capshell ipc dashboard media` | abre uma aba do painel (`overview`, `media`, `performance`, `weather`, `settings`) |
| `capshell ipc toggle network` | abre/fecha um popup (`network`, `vpn`, `bluetooth`, `sound`, `messages`, `hyde`) |

Quer um atalho de teclado para o painel? Acrescente no `~/.config/hypr/hyprland.lua`:

```lua
hl.bind("SUPER + D", hl.dsp.exec_cmd("capshell ipc dashboard overview"), {
    description = "[capshell] painel",
})
```

Confira antes em `SUPER + /` se a combinação já não está em uso.

---

## Voltar para a Waybar / desinstalar

- **Só trocar de volta:** `capshell use-waybar`. Para voltar à capshell: `capshell use-capshell`.
- **Remover tudo:**
  ```bash
  cd ~/capshell
  ./uninstall.sh            # mantém ~/.config/capshell (config, cores, avatar)
  ./uninstall.sh --purge    # apaga também config e cache
  ```
  O desinstalador volta a Waybar, tira a linha do `hyprland.lua` e apaga os arquivos que o instalador criou.

---

## Problemas comuns

**Fiz login e não apareceu barra nenhuma.**
Rode `capshell logs`. Se aparecer `qs: command not found`, instale o Quickshell: `sudo pacman -S quickshell`. Para ter alguma barra enquanto isso: `capshell use-waybar`.

**Apareceram duas barras.**
Rode `capshell restart`. A capshell desliga a Waybar e trava o serviço dela até o próximo boot, porque o HyDE tenta religá-la a cada troca de tema.

**A música do YouTube Music aparece, mas sem tempo nem barra de progresso.**
O Firefox não informa a duração das músicas para o sistema. A barra mostra `--:--` e uma linha animada no lugar. No Chrome/Chromium, no Spotify e no mpv o progresso aparece normalmente.

**Os ícones da bandeja (Discord, nm-applet) sumiram ao trocar de barra.**
Alguns apps só registram o ícone quando abrem. Feche e abra o app de novo.

**O clima mostra a cidade errada.**
Por padrão a cidade vem do seu IP. Defina `"city"` (ou latitude/longitude) no `config.json`.

**Cliquei num perfil OpenVPN e nada aconteceu.**
Confira se o `openvpn` está instalado e se o seu usuário pode usar `sudo`. Com `"auth": "polkit"`, precisa de um agente do polkit rodando (o HyDE sobe o `hyprpolkitagent`). Depois e veja `$XDG_RUNTIME_DIR/capshell-openvpn.log`.

**Minha config do Hyprland ainda é a antiga (`hyprland.conf`, sem `hyprland.lua`).**
O instalador percebe isso e acrescenta um bloco no `~/.config/hypr/userprefs.conf` no lugar da linha Lua.

**O que a barra guarda sobre minhas mensagens?**
Só o que já chegou como notificação na sua tela (remetente, trecho e hora), em `~/.cache/capshell/messages.json`, no seu PC: as 40 mais recentes. Nada é enviado para lugar nenhum. Para não guardar, use `"capture": false`.

**Que dados saem do PC?**
A consulta do clima (suas coordenadas vão para o Open-Meteo e, se você não definiu cidade, o IP vai para o ipinfo.io uma vez por dia para achar a cidade) e, enquanto toca algo do YouTube, a capa em HD de `i.ytimg.com` (desligue com `"hdCovers": false`).

---

## Como funciona por dentro

```
~/.config/quickshell/capshell/
├── shell.qml              barra + camada dos popups em cada monitor, comandos IPC
├── bar/                   pílulas da barra
├── dashboard/             painel e suas 5 abas
├── popups/                rede, VPN, Bluetooth, som, Discord e menu do HyDE
├── components/            peças visuais (ícones, sliders, cards, seletor de cores...)
├── services/              dados: tema, mídia (MPRIS), áudio (PipeWire), Bluetooth (BlueZ),
│                          rede (NetworkManager + OpenVPN), clima, estatísticas, mensagens
└── scripts/               stats.py, net.py, weather.py, notifwatch.py, pick-avatar.sh
```

- **Cores:** `~/.config/hyde/wallbash/always/capshell.dcol` é um template do wallbash. A cada troca de tema ou wallpaper o HyDE gera `~/.cache/hyde/wallbash/capshell.json`, e a barra observa esse arquivo. As cores que você escolhe ficam em `~/.config/capshell/colors.json`.
- **Login:** `~/.config/hypr/capshell.lua` troca o comando que o HyDE usa para abrir a barra (`hyde.config.start.bar`) por `capshell autostart`, e cria as regras de desfoque para as camadas `capshell-bar` e `capshell-popup`.
- **Workspaces:** os comandos usam a sintaxe Lua do Hyprland novo (`hl.dsp.focus`) e caem para a sintaxe antiga se precisar.
- **Mensagens:** `notifwatch.py` só **observa** as notificações com o `dbus-monitor`. Seu daemon de notificações (swaync ou dunst) continua funcionando igual.
- **Desempenho:** a GPU só é consultada com o painel aberto, para não acordar a placa dedicada em notebooks, e o visualizador de áudio só roda na aba Mídia.

Para gerar os screenshots, rode a barra com dados de exemplo: `CAPSHELL_DEMO=1 qs -p ~/capshell/quickshell`.

---

## Créditos e licença

- Código sob licença [MIT](LICENSE).
- Ícones de interface: [Lucide](https://lucide.dev) (ISC). Logos (Arch, Discord, Telegram, YouTube Music, Spotify): [Simple Icons](https://simpleicons.org) (CC0). As marcas pertencem aos donos.
- Feito sobre o [Quickshell](https://quickshell.org) e o [HyDE](https://github.com/HyDE-Project/HyDE).
