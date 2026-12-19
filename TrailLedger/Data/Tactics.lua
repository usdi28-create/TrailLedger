-- Local data from DungeonMaster/Tactics.lua
local _, ns = ...
local L = ns.L
local ui = ns.ui

ns.tactics = {
  [249] = {
    { boss = "Onyxia",
      summary = "Three phases. The tank keeps her head turned away from the raid: her breath hits in front and her tail hits behind. Everyone else attacks from her sides.",
      phases = {
        { title = "Phase 1: 100% to 65%",
          text = "On the ground. Tank her against the back wall, with the raid on her flanks.",
          spells = {
            { 18435, "A cone of fire in front of her. Only the tank should be there.", name = "Flame Breath" },
            { 19983, "Hits the tank and anyone next to them.", name = "Cleave" },
            { 15847, "Damages and knocks back everyone behind her.", name = "Tail Sweep" },
            { 18500, "Damages and knocks back everyone in front of her.", name = "Wing Buffet" },
            { 19633, "Knocks the tank back and lowers their threat. Watch your own threat.", name = "Knock Away" },
          } },
        { title = "Phase 2: 65% to 40%",
          text = "She takes off and circles the room. Spread out and attack from range; melee deal with the whelps.",
          spells = {
            { 18392, "Hits a random player and everyone near them. Keep some distance from each other.", name = "Fireball" },
            { 17086, "She warns before it: a stream of fire across the whole room. Get out of her path, to the sides.", name = "Deep Breath" },
            { 20171, "Waves of whelps pour out of the side caves (about 20 at first, then a few at a time). Kill them quickly; area damage helps.",
              name = "Onyxian Whelps", icon = "Interface\\Icons\\INV_Misc_Head_Dragon_Black" },
          } },
        { title = "Phase 3: 40% to 0%",
          text = "She lands and uses her phase 1 abilities again. The tank picks her up and turns her away from the raid.",
          spells = {
            { 18431, "Fears the whole raid every so often. Tremor Totem, Fear Ward and Berserker Rage counter it.", name = "Bellowing Roar" },
          } },
      } },
  },
  [3052] = {
    note = "Barrow Deeps opened on December 9: these tactics gather the first guides and kills. Points marked “to confirm” come from a single source. Ravus and Darlissa, Del'lynar Songwood and Sonya Darkhallow are behind the Wardens' door (five Corrupted Shards and reputation with the Watchers) and have no tactics yet.",
    { boss = "Chillhowl",
      summary = "A frost yeti. Spread out, swap tanks on Bitter Cold and run out of Frigid Squall.",
      phases = {
        { spells = {
            { 0, "Burst under random players and hit anyone next to them. Stand at least 5 yards apart.", name = "Ice Spikes", icon = "Interface\\Icons\\Spell_Frost_IceShards" },
            { 0, "Thrown at a marked player for about half a cloth wearer's health. Watch the target of target and step aside.", name = "Snowball", icon = "Interface\\Icons\\Spell_Frost_FrostBolt02" },
            { 0, "Every hit adds 2% damage taken to the tank and never falls off. Swap tanks around 10 stacks; save big defensives for later.", name = "Bitter Cold", icon = "Interface\\Icons\\Spell_Frost_ChillingBlast" },
            { 0, "Drags the raid toward him under a blizzard. Run against the pull and be 20 yards away when it ends.", name = "Frigid Squall", icon = "Interface\\Icons\\Spell_Frost_IceStorm" },
            { 0, "He leaves ice where he stood: the tank moves him to clean ground. Kill him before the room fills.", name = "Ice Patch", icon = "Interface\\Icons\\Spell_Frost_Glacier" },
        } },
      } },
    { boss = "Amethrax",
      summary = "A crystal giant. Two tanks: the tank's back to a wall, everyone else behind him.",
      phases = {
        { spells = {
            { 0, "A frontal punch that throws the tank across the room and wipes their threat. Taunt after every hit; use a defensive on the second one.", name = "Crystal Breaker", icon = "Interface\\Icons\\INV_Misc_Gem_Amethyst_02" },
            { 0, "Raid-wide damage twice per cycle; the crystals in the room burst too. Top everyone up in between.", name = "Geode Pulse", icon = "Interface\\Icons\\Spell_Nature_Earthquake" },
            { 0, "Grows where he stands and hurts anyone near: move him one spot along the wall (agree on the direction before the pull). One more each cycle: kill him before they fill the room.", name = "Giant Crystal", icon = "Interface\\Icons\\INV_Misc_Gem_Crystal_02" },
            { 0, "Clear the frost giants near him before the pull.", label = "Frost giants", icon = "Interface\\Icons\\Spell_Frost_FrostArmor02", doubt = true },
        } },
      } },
    { boss = "Elder Tangleclaw",
      summary = "A furbolg shaman. One tank is enough: bring one more damage dealer. His totems are the fight.",
      phases = {
        { spells = {
            { 0, "Jumps to anyone close: ranged stand 5 to 8 yards apart.", name = "Chain Lightning", icon = "Interface\\Icons\\Spell_Nature_ChainLightning" },
            { 0, "Two at a time; single-target damage only. Fire first (raid damage, stronger each pulse), then Wind (faster hits on the tank), Water (traps a player in a bubble: break it, healers first), Earth last (its elementals vanish with it).", label = "Totems", icon = "Interface\\Icons\\Spell_Nature_StoneClawTotem" },
            { 0, "At 30% all four come out together, same order: cooldowns, potions and healthstones here.", label = "All four totems", icon = "Interface\\Icons\\Spell_Fire_TotemOfWrath" },
        } },
      } },
    { boss = "Khalith the Dreadspinner",
      summary = "Two spiders: Khalith and Broodweaver Araxx. Tank Araxx in the middle; Khalith can't be tanked. Kill them close together: when one dies, the other enrages.",
      phases = {
        { spells = {
            { 0, "Khalith chases a player and cocoons them if she catches up. Keep her slowed all fight (Hamstring, Crippling Poison, Frost Shock); free anyone cocooned first.", name = "Fixate", icon = "Interface\\Icons\\Ability_Hunter_SniperShot" },
            { 0, "Nature damage to the whole raid plus a poison: cleanse it. Poison Cleansing Totem and nature protection potions help.", name = "Ruinous Blight", icon = "Interface\\Icons\\Spell_Nature_CorrosiveBreath" },
            { 0, "Hits Araxx's tank about every 15 seconds: a defensive or shield for every one. With Blight at the same time it's the deadliest moment.", name = "Dreadful Pierce", icon = "Interface\\Icons\\Ability_Warrior_Riposte" },
            { 0, "Kill them first: their spores heal the spiders.", label = "Fungal abominations", icon = "Interface\\Icons\\INV_Mushroom_11", doubt = true },
            { 0, "Stay off the white webs on the floor: they slow you by 30%.", label = "White webs", icon = "Interface\\Icons\\Spell_Nature_Web", doubt = true },
        } },
      } },
    { boss = "Well of Sorrow",
      summary = "The hardest of the first five: a damage race with an enrage at about 4 minutes. One tank, more damage. Ranged 8 yards apart; frost resistance helps the tank.",
      phases = {
        { spells = {
            { 0, "Free resources and haste for a few players, but every stack pulses damage around them: don't stand on others. Hold it as long as the healers can keep you up; healers can hold it too.", name = "Power Overwhelming", icon = "Interface\\Icons\\Spell_Shadow_UnholyStrength" },
            { 0, "Adds that run at the healers: the tank grabs them. Each leaves a green puddle that clears your stacks; keep puddles apart, two overlapping vanish together.", name = "Corrupted Tears", icon = "Interface\\Icons\\Spell_Shadow_AbominationExplosion" },
            { 0, "Stop clearing stacks and burn him with every cooldown.", label = "Below 30%", icon = "Interface\\Icons\\Spell_Shadow_DeathPact" },
            { 0, "A two-second cast that hits the whole raid with frost: top everyone up before it lands. Always keep someone in melee range.", name = "Merciless Flood", icon = "Interface\\Icons\\Spell_Frost_SummonWaterElemental", doubt = true },
            { 0, "Clear at about 15 stacks; a puddle can't clear you again for 30 seconds.", label = "Clearing", icon = "Interface\\Icons\\Spell_Holy_Purify", doubt = true },
        } },
      } },
  },
  [2981] = {
    note = "Hyjal Summit opened on December 9: these tactics come from the first guides and one guild's first clear, and may change. Points marked “to confirm” are still uncertain.",
    { boss = "Bandalar",
      summary = "Treants join the fight: an off-tank brings them to the boss and the raid cleaves them. Dispel the roots.",
      phases = {
        { spells = {
            { 0, "A lightning debuff on three players: leave the raid or it hits everyone near you.", name = "Heaven's Wrath", icon = "Interface\\Icons\\Spell_Nature_Lightning" },
        } },
      } },
    { boss = "Old Gloomlurker", doubt = true,
      summary = "Darkness shortens how far you see. Split into two groups, each with its own healers: one on the boss, one with the off-tank on the adds.",
      phases = {
        { spells = {
        } },
      } },
    { boss = "Gharalis the Abyssal",
      summary = "To summon him, carry the three pearls from the lake to the empty stands (about a minute each: send several people). Don't fight the fish: hunter pets can pull them away.",
      phases = {
        { spells = {
            { 0, "Purple pools in front of him: drag him around the room.", label = "Acid pools", icon = "Interface\\Icons\\Spell_Nature_Acid_01" },
            { 0, "A green debuff no dispel removes: run into the water to wash it off.", name = "Reeking Miasma", icon = "Interface\\Icons\\Spell_Nature_NullifyDisease" },
            { 0, "At 0% Kathris' spirit comes out: bring her to 40% before Gharalis revives at full health, then repeat.", name = "Kathris", icon = "Interface\\Icons\\Spell_Shadow_Haunting", doubt = true },
        } },
      } },
    { boss = "Kathris the Haunted",
      summary = "A damage race. Undead: Holy Wrath and area damage are strong here.",
      phases = {
        { spells = {
            { 0, "Interrupt every cast: if one goes off, the raid is silenced and cursed.", name = "Shriek", icon = "Interface\\Icons\\Spell_Shadow_PsychicScream" },
            { 0, "A 30-second channel: she fears anyone right next to her (melee at max range are safe), and marked players leave ghost copies that walk to her. Kill them all before they reach her or the channel ends. More each time (5, then 8...): kill her before the third wave if you lack area damage.", name = "Soul Tether", icon = "Interface\\Icons\\Spell_Shadow_SoulLeech_3" },
            { 0, "Tank swap on it.", name = "Shrouding Bolt", icon = "Interface\\Icons\\Spell_Shadow_ShadowBolt", doubt = true },
        } },
      } },
    { boss = "Anara Chillwind",
      summary = "Boss in the inner ring, ranged on the edge, everyone moving together counterclockwise.",
      phases = {
        { spells = {
            { 0, "Marked players reach the edge before the dispel: it leaves a star on the ground that burns anyone in it.", name = "Lunar Mark", icon = "Interface\\Icons\\Spell_Arcane_StarFire" },
            { 0, "Stars land where players stood: everyone steps a little to the side together.", name = "Starfall", icon = "Interface\\Icons\\Spell_Arcane_Starfire" },
            { 0, "Second phase: three marks that also pull nearby players in. Drop them apart.", name = "Umbral Mark", icon = "Interface\\Icons\\Spell_Shadow_Twilight" },
        } },
      } },
    { boss = "Elder Minderel",
      summary = "Healers first heal the friendly bear to full to break the boss's shield. Meanwhile, tank the two huntresses apart and kill them one at a time.",
      phases = {
        { spells = {
            { 0, "Melee step out of a huntress's beam. At 50% she channels Lunar Rage: leave her and hit the other one.", name = "Lunar Beam", icon = "Interface\\Icons\\Spell_Nature_MoonGlow" },
            { 0, "Hits too hard to tank: stun-lock it (Kidney Shot, Hammer of Justice) and burn it with the whole raid.", name = "Druid of the Claw", icon = "Interface\\Icons\\Ability_Racial_BearForm" },
            { 0, "He turns before casting it: get out of that direction.", name = "Cyclone", icon = "Interface\\Icons\\Spell_Nature_Cyclone" },
        } },
      } },
    { boss = "Tracker Stillwind",
      summary = "Falling off the platform, or being pushed out of the room (even through the entrance), kills you. Stay close to him so you can dodge.",
      phases = {
        { spells = {
            { 0, "He faces a random player and channels a cone: get out of it.", name = "Multi-Shot", icon = "Interface\\Icons\\Ability_UpgradeMoonGlaive" },
            { 0, "His bird pushes the raid, lightly then hard: walk against the wind while you can.", name = "Howling Wind", icon = "Interface\\Icons\\Spell_Nature_EarthBind" },
            { 0, "Frost traps that stay all fight and freeze whoever walks in.", name = "Freezing Arrow", icon = "Interface\\Icons\\Spell_Frost_ChainsOfIce" },
        } },
      } },
    { boss = "Ancient of Decay",
      summary = "A fight about space. Clear the trash pack to the left before the pull.",
      phases = {
        { spells = {
            { 0, "Dispel the debuff once the player is away from the raid: it leaves mushrooms, and anyone who walks on them gets it too.", label = "Mushrooms", icon = "Interface\\Icons\\INV_Mushroom_02" },
            { 0, "Mushrooms grow under everyone: the raid moves together to a clean spot.", name = "Putrefaction", icon = "Interface\\Icons\\Spell_Nature_NatureTouchDecay" },
        } },
      } },
    { boss = "Time-Lost Battalion",
      summary = "Three bosses, one at a time, each with adds for an off-tank. At about 45% the next one wakes up: finish the previous one (it goes immune at 35%). Then they return from 35% to 0, one at a time.",
      phases = {
        { spells = {
            { 0, "Leaves fire under himself: the tank keeps him moving. Spread out for Metamorphosis.", label = "Demon hunter", icon = "Interface\\Icons\\Spell_Shadow_Metamorphosis" },
            { 0, "Boulder Toss at whoever he faces: never stand in front. Avalanche throws the raid up.", name = "Basaltus", icon = "Interface\\Icons\\Ability_ThunderClap" },
            { 0, "A bomb on a player: drop it away from the raid. Then a shield that pulses raid damage and sends slow orbs: dodge them and break the shield.", label = "Dragon", icon = "Interface\\Icons\\INV_Misc_Head_Dragon_Bronze" },
        } },
      } },
    { boss = "Sylvestris Dusksong",
      summary = "She shares her health with her griffin. While it flies, hit her; then she mounts it and you cleave both.",
      phases = {
        { spells = {
            { 0, "A heavy hit on the tank.", name = "Charged Shot", icon = "Interface\\Icons\\Ability_Hunter_AimedShot" },
            { 0, "Charges random players and leaves a debuff: dispel or decurse it.", label = "Griffin", icon = "Interface\\Icons\\Ability_Mount_Gryphon_01", doubt = true },
        } },
      } },
    { boss = "Council of Thorns",
      summary = "Four druids sharing one health pool, too dangerous to stack: one tank each, and the tanks take heavy damage.",
      phases = {
        { spells = {
            { 0, "The storm druid casts it on a random player in 40 yards: pull him far away with his tank and a few healers; the rest stay out of range.", name = "Hurricane", icon = "Interface\\Icons\\Spell_Nature_Cyclone" },
            { 0, "The healer druid: interrupt every cast before the channel goes off.", name = "Tranquility", icon = "Interface\\Icons\\Spell_Nature_Tranquility" },
            { 0, "The feral druid enrages: Tranquilizing Shot removes it.", label = "Enrage", icon = "Interface\\Icons\\Ability_Druid_Ravage" },
            { 0, "More and more spawn: kite, slow and root them.", label = "Treants", icon = "Interface\\Icons\\Ability_Druid_ForceofNature", doubt = true },
        } },
      } },
    { boss = "Nythus the Dreambound",
      summary = "Talk to him to start. Breath of Decay is a frontal that marks the tank: swap every two stacks. The raid spreads out.",
      phases = {
        { spells = {
            { 0, "Bounces and grows with each jump: pairs or trios at most, about 15 yards apart.", name = "Emerald Lightning", icon = "Interface\\Icons\\Spell_Nature_Lightning" },
            { 0, "They trap a player and kill them if the channel ends: break them fast; stuns stop them.", name = "Crushing Brambles", icon = "Interface\\Icons\\Spell_Nature_Thorns" },
            { 0, "At full energy: heavy raid damage but unlimited mana for healers. Then he's stunned and takes double damage: burn him.", name = "Unstable Dream", icon = "Interface\\Icons\\Spell_Nature_Sleep" },
        } },
      } },
    { boss = "The Wild King",
      summary = "Three phases; most of the damage is nature, so nature resistance helps.",
      phases = {
        { title = "Phase 1: animal forms",
          spells = {
            { 0, "Fears a few players (Tremor Totem helps); tanks swap on the bleed.", label = "Raven", icon = "Interface\\Icons\\Ability_Hunter_Pet_Owl" },
            { 0, "Savage Slam: charges a player and hits around them. Stay out of melee.", label = "Rhino", icon = "Interface\\Icons\\Ability_Hunter_Pet_Rhino", doubt = true },
            { 0, "Webs players: stack and break them with area damage.", label = "Spider", icon = "Interface\\Icons\\Ability_Hunter_Pet_Spider" },
          } },
        { title = "Phase 2: from 60%",
          spells = {
            { 0, "Wisps chase players and explode when they reach them (about 20 yards, a wipe). Kite them through the boss and kill them; keep far away when the raven fears.", name = "Wild Spirits", icon = "Interface\\Icons\\Spell_Nature_WispSplode" },
          } },
        { title = "Phase 3: from 45%",
          spells = {
            { 0, "Fears go on, green pools appear, and a chain lightning hits the main tank: the tank stays away from the raid. Grounding Totem can take it.", name = "Wild Form", icon = "Interface\\Icons\\Ability_Druid_TigersRoar" },
          } },
      } },
  },
}

-- "to confirm": what only one guide says, or what its author wasn't sure of
