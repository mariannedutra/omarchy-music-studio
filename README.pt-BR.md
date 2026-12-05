# Omarchy Music Studio

![Omarchy Music Studio](docs/images/banner.png)

Transforme um [Omarchy](https://omarchy.org) numa estação de produção musical: DAWs, sintetizadores, efeitos,
live coding, uma biblioteca de sons gratuita que pode ser usada em vídeos monetizados, perfis de áudio de baixa
latência e um menu no teclado. Tudo roda no PipeWire que já vem no Omarchy, sem outro servidor de áudio e sem
reescrever arquivos de configuração.

🇺🇸 [Read in English](README.md) · A documentação detalhada (`docs/`) está em inglês.

<p align="center"><img src="docs/images/menu.png" alt="O menu music-studio (Super+Ctrl+M)" width="640"></p>

## O que vem

| | |
|---|---|
| **DAWs** | Ardour 9, LMMS, Zrythm (Flatpak), Audacity |
| **Instrumentos** | Surge XT, Vitalium, Dexed, Cardinal, Hydrogen, Guitarix, sfizz, FluidSynth |
| **Efeitos** | LSP, Calf, Dragonfly Reverb, x42, Airwindows Consolidated |
| **Live coding** | Sonic Pi, Strudel (web ou local), SuperCollider, Pure Data, com exemplos iniciais |
| **Roteamento** | Carla, qpwgraph. Todo app JACK aparece no PipeWire junto com OBS, navegador e microfone |
| **Sons** | ~4 GB de instrumentos e samples CC0 ou de licença permissiva, mais kits de bateria, texturas e loops originais sintetizados na hora. [Licenças](docs/SOUND-LIBRARY-LICENSES.md) |
| **Integração** | Menu `music-studio`, launcher, atalhos, permissões de tempo real, `studio-mode` e `studio-diag` |

## Como tudo se conecta

![Roteamento de áudio: apps → PipeWire → saídas](docs/images/routing.png)

Todo app fala com o PipeWire que já roda no Omarchy, pela API JACK ou Pulse. O `studio-mode` só muda o tamanho do buffer em tempo de execução, então dá sempre para voltar.

## Instalação

```bash
git clone https://github.com/mariannedutra/omarchy-music-studio.git ~/Projects/omarchy-music-studio
cd ~/Projects/omarchy-music-studio
./install.sh
```

Depois **reinicie**, ou faça logout e login, para o grupo `realtime` valer. Rode `studio-diag`: todas as linhas
devem aparecer com ✔.

<details><summary>Como fica o <code>studio-diag</code></summary>

![Saída do studio-diag](docs/images/studio-diag.png)

</details>

O `install.sh` roda estas etapas em ordem, e cada uma pode ser rodada sozinha:

| Etapa | O que faz | sudo |
|---|---|---|
| `update` | `omarchy-update` completo antes, porque instalar com o banco de pacotes defasado é atualização parcial | sim |
| `packages` | Pacotes dos repositórios oficiais ([por que cada um](docs/PACKAGES.md)) | sim |
| `realtime` | Coloca seu usuário no grupo `realtime` | sim |
| `aur` | `airwindows-consolidated-git`, `sonic-pi` (revise os PKGBUILDs que o yay mostrar) | sim |
| `flatpak` | Zrythm (instalação de usuário) | não |
| `integrate` | Pastas em `~/Music/Studio`, comandos, launcher, atalhos, configuração do LMMS | não |
| `library` | Baixa a biblioteca de sons das fontes originais | não |
| `samples` | Sintetiza os kits de bateria, texturas e loops CC0 | não |
| `verify` | Confere tudo | não |

```bash
./install.sh integrate samples   # só a integração com o Omarchy e os samples gerados, sem pacotes
```

Seus arquivos ficam em `~/Music/Studio`. Para usar outra pasta, defina `STUDIO_DIR`.

## No dia a dia

| Teclas | Comando | |
|---|---|---|
| `Super+Ctrl+M` | `music-studio` | Menu com tudo |
| `Super+Ctrl+Alt+M` | `studio-mode toggle` | Alterna entre os perfis de áudio Studio e Desktop |
| `Super+Shift+Ctrl+M` | `qpwgraph` | Roteamento de áudio e MIDI |
| | `studio-diag` | Diagnóstico do áudio |

Se uma dessas combinações de teclas já estiver em uso na sua máquina, o instalador pula essa e avisa.

**Perfis de áudio.** O *Desktop* é o padrão: buffer dinâmico, bom para chamadas, OBS e edição de vídeo. O *Studio*
fixa o buffer em 256 samples a 48 kHz (≈ 5,3 ms), para tocar instrumentos virtuais e monitorar enquanto grava. Nada
é gravado em disco: reiniciar o PipeWire volta ao Desktop. Para achar o menor buffer estável da sua máquina, rode
`studio-mode test 20` com um projeto de verdade tocando.

## Primeiros passos

- **Ardour:** no assistente, escolha o backend **JACK/PipeWire**, não "ALSA" (o ALSA toma o dispositivo e derruba o
  áudio do resto do sistema). Use 48 kHz e buffer 256. Para Surge XT, Dexed e Airwindows aparecerem, que são VST3, vá
  em *Window → Plugin Manager → Scan for Plugins*.
- **Seu primeiro beat no LMMS:** siga [docs/FIRST-BEAT-LMMS.md](docs/FIRST-BEAT-LMMS.md). A dica de ouro é programar
  a bateria no **Beat/Bassline Editor**. No Song Editor, cada quadradinho é um compasso inteiro, e os padrões criados
  ali começam vazios.

  ![O loop do tutorial no LMMS](docs/images/lmms-first-beat.png)

## Desinstalar

```bash
./uninstall.sh
```

Remove os comandos, o launcher e os atalhos, e mostra o comando para remover os pacotes. `~/Music/Studio` nunca é
tocado.

## Licença

O código e os docs estão sob [MIT](LICENSE). Os samples `Studio-CC0-*` gerados são CC0. Cada biblioteca baixada
mantém a própria licença; veja [SOUND-LIBRARY-LICENSES.md](docs/SOUND-LIBRARY-LICENSES.md).
