# theme-rotator

[English](README.md) · **Português (Brasil)**

Troca o tema do Omarchy de tempos em tempos e/ou a cada boot, usando temas instalados
ou baixando temas de https://themes.omarchy.org filtrados pelo seu gosto.

Requer Omarchy e Python 3.11+ (só biblioteca padrão).

```bash
git clone https://github.com/LoganMerazzi/theme-rotator.git
cd theme-rotator
./install.sh                 # comando em ~/.local/bin, hook de boot, timer e widget na barra
theme-rotator config         # caminho do config (~/.config/theme-rotator/config.toml)
theme-rotator enable         # reaplica o intervalo depois de editar o config
```

| Comando | O que faz |
|---|---|
| `theme-rotator next` | troca agora (`--local` / `--online` forçam a origem) |
| `theme-rotator pin [tema]` | mantém um tema baixado (padrão: o atual) |
| `theme-rotator unpin [tema]` | volta a ser temporário |
| `theme-rotator list` | temas baixados: fixos, temporários, removidos |
| `theme-rotator search` | mostra temas online que passam nos filtros, sem instalar |
| `theme-rotator set <tema>` / `set --repo URL` | aplica um tema específico |
| `theme-rotator status` | tema atual, próxima troca, histórico (`--json` para scripts) |
| `theme-rotator disable` | desliga o timer |

## Widget da barra

A pasta `plugin/` é um plugin do shell do Omarchy (`logan.theme-rotator`), ligado em
`~/.config/omarchy/plugins/` pelo `install.sh`.

- **Clique esquerdo**: card com o tema atual, a origem (instalado, temporário ou fixado),
  a próxima troca e os botões **Próximo**, **Baixar novo** e **Fixar/Desafixar**.
- **Clique direito**: troca de tema na hora.
- Acompanha trocas feitas por qualquer caminho (timer, boot, seletor de temas, notificação).

## Como funciona

- **Origem**: a cada troca, `download_chance` decide entre um tema instalado e um baixado.
  Se uma origem não tiver candidatos, usa a outra.
- **Filtros online** (`[online]`): os mesmos do site: modo, matiz, cor próxima, busca e ordem.
- **Filtros de paleta** (`[filters]`): lidos do `colors.toml` de cada tema: modo, luminosidade
  máxima do texto (evita branco forte), do fundo e paleta quente.
- **Temporários**: um tema baixado é removido quando o próximo tema entra, a menos que
  você o fixe (`pin`, ou o botão "Manter fixo" da notificação, "Keep" em inglês). Temas que você instalou
  por conta própria nunca são removidos.
- **Reuso**: um tema só fica de fora enquanto está entre os últimos `avoid_recent`.
  Um tema baixado e removido pode ser baixado de novo; um fixado entra no rodízio local.

## Configuração

`~/.config/theme-rotator/config.toml` é criado na primeira execução, com cada opção
comentada: intervalo, troca no boot, chance de download, filtros do site
(`[online]`) e filtros de paleta (`[filters]`). Depois de mudar `interval`, rode
`theme-rotator enable`.

## Idioma

Tudo (mensagens do comando, notificações, comentários do config padrão e o widget da
barra) existe em inglês e em português do Brasil. O comando escolhe, nesta ordem: a
variável de ambiente `THEME_ROTATOR_LANG`, `language` no config, o idioma do Omarchy
(Setup > Region > Language) e, por fim, `LANG`. O widget segue o idioma do Omarchy.

Para usar o comando em português com o Omarchy em inglês, ponha `language = "pt-BR"`
no config.

## Desinstalar

```bash
./uninstall.sh   # remove comando, timer, hook e widget; mantém config, estado e temas fixados
```

## Licença

MIT
