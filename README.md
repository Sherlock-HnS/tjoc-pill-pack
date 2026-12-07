# [PILL PACK] THE JOY OF CREATION (Sherlock HnS)

Adaptação para o servidor Sherlock HnS. **Este pack não foi criado pela equipe Sherlock HnS.**

- Original: [THE JOY OF CREATION Pill Pack](https://steamcommunity.com/sharedfiles/filedetails/?id=3827897104)
- Créditos: Akaname (model port, animation, movement, Lua), Galt (ideas, artwork, icons, testing), Nikson (TJOC author, original models and sounds), Captain Allen (Springtrap and Creation models)

## Autorização

A página original proíbe reenvio, edição e repack sem permissão das contas do autor.
**Não publicar antes de guardar a prova da autorização em `source/autorizacao/`.**

## O que mudou

- Mortes pela Kill API (sem atravessar parede, sem ferir NPCs); a mordida do cupcake tira 20 de vida e só o golpe final mata.
- Teclas, recargas e HUD pela Abilities API.
- Cegueira por lanterna removida: nada no animatronic depende de o sobrevivente olhar.
- HUD própria em primeira pessoa removida (o servidor usa a HUD do gamemode).
- Lentidões pela API de efeitos; a lentidão de cooldown do killer vale também para quem acelera aos poucos.

Requer o gamemode `sherlockhns_gamemode` e a base `sherlock_parakeets_pill_base` (a base Enhanced não é necessária).

## Publicação

Secrets `STEAM_USER`, `STEAM_PASS`, `STEAM_SHARED_SECRET`. Primeira vez: rodar o workflow manualmente na main com
`dry_run=false` e `create_new=true`, e salvar o ID no resumo como variável `WORKSHOP_ID`. Sem essa variável, push não publica.

`addon/` é a raiz do addon. `source/files.json` registra os arquivos do pack original (caminho, tamanho e SHA-256).

Teste com motor simulado: `tests/tjoc_test.lua` (usa o `sv_pillaudit.lua` do gamemode e o `bindHNSButtons` da base).

## Branches

| Branch | Uso |
| --- | --- |
| `main` | Importação do pack original (3827897104) + conversão para a Kill API e a Abilities API (PR `conversao-sherlock-api`); é a única branch que publica no Workshop |
| `conversao-sherlock-api` | Já mesclada na `main`; pode ser apagada |
| `claude/happy-gates-0tglz8`, `claude/inspect-deps`, `claude/pills-import` | Trabalho anterior de importação e adaptação que **não** entrou na `main`; mantidas só para consulta até alguém decidir descartá-las |
| `claude/kind-hypatia-hq9bn7` | `.gitignore` e organização; sem mudança de pills |
