# [Sherlock HnS] Pill Pack

Pills adaptadas para o servidor Sherlock HnS (substitui o antigo "THE JOY OF CREATION Pill Pack", retirado por não funcionar). **Este pack não foi criado pela equipe Sherlock HnS.**

| Pill | Original | Autor |
|---|---|---|
| Stalker (LCRANDOM STALKER) | [3816634011](https://steamcommunity.com/sharedfiles/filedetails/?id=3816634011) | Blastnit |
| Tormentor | [3801755684](https://steamcommunity.com/sharedfiles/filedetails/?id=3801755684) | Blastnit |
| Captain Clark | [3782745618](https://steamcommunity.com/sharedfiles/filedetails/?id=3782745618) | Blastnit |
| Re-Ignited Memories 2.0 | [3821384569](https://steamcommunity.com/sharedfiles/filedetails/?id=3821384569) | ver página original |
| Pillar Chase Pills v0.4 | [3832021451](https://steamcommunity.com/sharedfiles/filedetails/?id=3832021451) | Nickpills |

## Autorização

As páginas originais podem restringir reenvio/edição. A autorização dos autores deve ser guardada em `source/autorizacao/`.

## O que mudou

- Mortes pela Kill API (`SherlockHNS.Kill` / `CanTarget` / `FindVictim`); fora do gamemode o comportamento original é mantido.
- Teclas pela Abilities API (`hnsAbilities`), `hnsKillAPI = true`.
- Velocidade pela API do servidor (`pk_pills.setCostumeMoveSpeed` / `ApplyMoveSpeed`), respeitando normalização e overrides.
- **Tormentor**: a velocidade nunca passa do teto do servidor (inclusive o impulso do pulso).
- **Re-Ignited Memories**: o Foxy fica sempre ativo para matar (sem esperar a luz do olho; sem stun de lanterna, sem Reload); o Bonnie usa a investida nativa da base.
- **Pillar Chase**: todo golpe letal em jogador passa pela Kill API (`a_sherlockhns_pillarchase.lua` encapsula `Gentoi_dynamic_attacking`); animações de jumpscare/execução foram mantidas e terminam pela Kill API.

## Dependências (Workshop)

Pillar Chase: Pill Base Modification `3808384740`, Pillar Chase Nextbots `3832024829`. Re-Ignited Memories / Stalker: wOS animation extensions (757604550, 2916561591, 2917050373) e a base `sherlock_parakeets_pill_base` (a Enhanced `1560118657` não é usada no servidor).

Depois de reiniciar o servidor rode `hns_pill_audit rescan`.

## Publicação

`addon/` é a raiz do addon; o workflow `publish-workshop.yml` publica a cada push na `main` (variável `WORKSHOP_ID`), a menos que o commit tenha `[skip workshop]`.

Não houve teste dentro do jogo: só verificação estática de sintaxe.
