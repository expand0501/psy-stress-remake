# Psy Stress Remake

A mod for **S.T.A.L.K.E.R. Anomaly G.A.M.M.A.** by Expand, based on
[Psy Stress / Stressfull Zone 1.06.04](https://www.moddb.com/mods/stalker-anomaly/addons/psy-stress) by **livvan**.
(Earlier names: Psy Stress Overhaul, PsyStressOverhaulByExpand.)

**[Download the latest version](https://github.com/expand0501/psy-stress-remake/releases/latest)** · [Русский](#русский)

The Zone wears on your mind. Psy health slowly drains from stress, and you have to rest in safe places to recover.

## Features

- Stress grows in combat, from hits and wounds, near anomalies, during surges and psi storms, underground, at night,
  and from hunger, thirst and lack of sleep.
- Stress falls in emission cover, in friendly camps and at lit campfires. Psy health recovers while calm, during
  sleep, with psy boosters (Psy-Block etc.), psy-protecting artefacts, and fully with anabiotic.
- Low psy health brings blur, double vision (optional), voices and phantoms; at zero you die or become zombified.
- Psy emitter zones (Yantar, X16, Radar, Pripyat, CNPP) are dangerous without psy protection; the damage has its own slider.
- Phantoms: realistic mutants (with "Phantoms at low psy health" + "Maybelline's Restore XCV phantoms", both in
  G.A.M.M.A.) or classic phantoms.
- Campfires in MCM: either reduce stress or regenerate psy health, both configurable. D.O.G.M.A.'s campfire psy
  healing is turned off so it doesn't interfere (its body and limb healing still work).
- Presets in MCM for psy damage (Uneasy 3x … Nightmare 15x) and psy regeneration (Steady 1x … Broken 0.1x).
- Separate sliders for every source: recovery from sleep, artefacts and psy drugs, night stress in camps, psi-storm
  damage, and the psy health at which stress and wounds stop draining.
- Stress effects (MCM > Stress effects): nightmares that cut sleep short, fake sounds behind you, slower stamina
  recovery and uneven breathing, shaking hands and camera shake, reading counts as rest, coping habits (guitar,
  hideout cat, hideout TV, campfire with companions), NPCs who notice your stress in dialogs and companions who comment.
- G.A.M.M.A. fix: being shot or bitten causes psy stress again (GAMMA's damage balancer used to hide those hits).
  Radiation fields don't count as wounds; controller, psi-storm and psy emitter attacks follow the GAMMA difficulty.
- Perk-Based Artefacts: the Signet's and Chain's extra psy ticks only add recovery.
- Changes no item stats.

## Installation (Mod Organizer 2)

1. Install the zip from [Releases](https://github.com/expand0501/psy-stress-remake/releases) as a new mod.
2. Place it **below** "G.A.M.M.A. Psy rework" (both replace `arszi_psy.script`).
3. Disable any older Psy Stress install (including Psy Stress GAMMA edition) and the separate GAMMA hit patch.
4. In game: MCM > Psy Stress Remake. No new game needed.

Requires MCM 1.7.1 or newer for the presets (included in G.A.M.M.A.).
The full manual and version history are in [`src/readme.md`](src/readme.md) (also inside the zip).
Changes per version: [`CHANGELOG.md`](CHANGELOG.md).

## Bug reports

Open an [issue](https://github.com/expand0501/psy-stress-remake/issues) with the relevant lines from
`Anomaly\appdata\logs\xray_*.log` and describe what you saw.

## Credits

- **livvan**: the original Psy Stress / Stressfull Zone mod.
- **Expand**: this remake for G.A.M.M.A.

## License

[CC BY-NC-SA 4.0](LICENSE): you may share and change this mod, including in modpacks, if you credit Expand,
do not use it commercially and keep the same license. The parts from livvan's original mod remain his work.

---

## Русский

Мод для **S.T.A.L.K.E.R. Anomaly G.A.M.M.A.**, автор Expand. Основан на моде
[Psy Stress / Stressfull Zone 1.06.04](https://www.moddb.com/mods/stalker-anomaly/addons/psy-stress) от **livvan**.
(Прежние названия: Psy Stress Overhaul, PsyStressOverhaulByExpand.)

**[Скачать последнюю версию](https://github.com/expand0501/psy-stress-remake/releases/latest)**

Зона давит на психику. Пси-здоровье постепенно падает от стресса, и чтобы восстановиться, нужно отдыхать в
безопасных местах.

### Возможности

- Стресс растёт в бою, от попаданий и ранений, рядом с аномалиями, во время выбросов и пси-штормов, под землёй,
  ночью, а также от голода, жажды и недосыпа.
- Стресс снижается в укрытии от выброса, в дружественных лагерях и у горящих костров. Пси-здоровье восстанавливается
  в спокойной обстановке, во сне, от пси-блокаторов, защищающих от пси артефактов и полностью — от анабиотика.
- При низком пси-здоровье появляются размытие, двоение в глазах (по желанию), голоса и фантомы; при нуле — смерть или зомбирование.
- Зоны пси-излучателей (Янтарь, X16, Радар, Припять, ЧАЭС) опасны без пси-защиты; их урон задаёт отдельный ползунок.
- Фантомы: реалистичные мутанты (с модами "Phantoms at low psy health" и "Maybelline's Restore XCV phantoms",
  оба есть в G.A.M.M.A.) или классические фантомы.
- Пресеты в MCM: пси-урон (Uneasy 3x … Nightmare 15x) и пси-регенерация (Steady 1x … Broken 0.1x).
- Отдельные ползунки для каждого источника: восстановление от сна, артефактов и пси-препаратов, ночной стресс в
  лагерях, урон пси-штормов, а также уровень пси-здоровья, ниже которого стресс и ранения его не опускают.
- Эффекты стресса (MCM > Stress effects): кошмары, обрывающие сон, ложные звуки за спиной, медленное восстановление
  выносливости и сбитое дыхание, дрожь в руках и тряска камеры, чтение как отдых, способы успокоиться (гитара, кот
  и телевизор в убежище, костёр с напарниками), NPC замечают стресс в диалогах, напарники его комментируют.
- Исправление для G.A.M.M.A.: попадания пуль и укусы снова вызывают пси-стресс (балансер урона GAMMA их скрывал).
  Радиационные поля не считаются ранениями; атаки контролёров, пси-штормов и пси-излучателей зависят от сложности GAMMA.
- Perk-Based Artefacts: дополнительные пси-тики артефактов Signet и Chain только восстанавливают.
- Характеристики предметов не меняются.

### Установка (Mod Organizer 2)

1. Установите zip из [Releases](https://github.com/expand0501/psy-stress-remake/releases) как новый мод.
2. Поставьте его **ниже** "G.A.M.M.A. Psy rework" (оба заменяют `arszi_psy.script`).
3. Отключите старые версии Psy Stress (включая Psy Stress GAMMA edition) и отдельный GAMMA hit patch.
4. В игре: MCM > Пси-стресс ремейк. Новая игра не нужна.

Для пресетов нужен MCM 1.7.1 или новее (входит в G.A.M.M.A.).
Полное описание и история версий (на английском) — в [`src/readme.md`](src/readme.md), он же лежит в архиве.

### Сообщить об ошибке

Создайте [issue](https://github.com/expand0501/psy-stress-remake/issues), приложите нужные строки из
`Anomaly\appdata\logs\xray_*.log` и опишите, что произошло.

### Авторы

- **livvan** — оригинальный мод Psy Stress / Stressfull Zone.
- **Expand** — этот ремейк для G.A.M.M.A.

### Лицензия

[CC BY-NC-SA 4.0](LICENSE): мод можно распространять и изменять, в том числе включать в сборки, если указать
автора (Expand), не использовать его в коммерческих целях и сохранить ту же лицензию. Части оригинального мода
livvan остаются его работой.