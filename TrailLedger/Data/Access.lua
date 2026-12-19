-- Local data from DungeonMaster/Access.lua
local _, ns = ...
local L = ns.L

local SCARLET = "Opens the Armory and the Cathedral, and the Scarlet Bastion doors in Stratholme."
local ACCESS = {
  -- bags: the bank doesn't count (Onyxia only lets you in with the amulet in your bags, per the Forever raid guide)
  [249] = { { item = 16309, kind = "attunement", bags = true, quest = { Alliance = 6502, Horde = 6602 },
    text = "Lets you into Onyxia's Lair. Keep it in your bags." } },
  [2959] = {
    { item = 277507, kind = "key", quest = { Alliance = 92458, Horde = 96984 },
      text = "Opens the sewer entrance to the City of Dalaran." },
    { item = 275989, kind = "special",
      text = "Needed for the secret boss: use it on the rune in the sewers. To get it, take the Black Tome from Archmage Arugal's table (Shadowfang Keep) and use it at the Ambermill Leyline Focus (Silverpine Forest)." },
  },
  [289] = {
    { item = 13704, kind = "key", quest = { Alliance = 5505, Horde = 5511 },
      text = "Opens the Scholomance gate. A rogue can also pick the lock." },
    { quest = 5384, kind = "special", text = "Needed to summon Kirtonos the Herald: place the Blood of Innocents from this quest in the brazier on the porch." },
  },
  [429] = {
    { item = 18249, kind = "key", drop = "Pusillin",
      text = "Opens Dire Maul West and North. Pusillin, in Dire Maul East, drops it." },
    { kind = "special", icon = "Interface\\Icons\\INV_Crown_01", title = "Tribute run", text = "Kill King Gordok while his guards are still alive (sneak past them) and the ogres crown your group: the Gordok Tribute chest appears, with more loot for each guard left alive." },
  },
  [230] = {
    { item = 11000, kind = "key", quest = { Alliance = 3802, Horde = 3802 },
      text = "Opens the Shadowforge gates and doors: shortcuts through Blackrock Depths." },
    { item = 11140, kind = "key", drop = "High Interrogator Gerstahn",
      text = "Opens the prison cells in the Detention Block." },
  },
  [189] = { { item = 7146, kind = "key", drop = "Doan's Strongbox", text = SCARLET } },
  [329] = {
    { item = 12382, kind = "key", drop = "Magistrate Barthilas",
      text = "Opens Stratholme's locked gates, including the service entrance, and the three postboxes: open all three to summon Postmaster Malown." },
    { item = 7146, kind = "key", drop = "Doan's Strongbox", text = SCARLET },
    { quest = 8945, kind = "special", text = "Timed: once Baron Rivendare announces his prisoner, you have 45 minutes to kill him before Ysida Harmon is executed. Kill him in time and talk to Ysida." },
  },
  [90] = { { item = 6893, kind = "key", drop = "Electrocutioner 6000",
    text = "Opens the back door to the Engineering Labs." } },
  [349] = { { item = 17191, kind = "special", quest = { Alliance = 7046, Horde = 7046 },
    text = "Needed for the portal straight to Maraudon's inner halls." } },
  [3039] = { { item = 267089, kind = "key", quest = { Alliance = 94981, Horde = 94974 },
    text = "Opens shortcuts to the final boss. Loot the mould from Tunk, then complete Key Ingredients with 4 Thick Leather and 12 Iron Bars." } },
  [109] = { { quest = 3528, kind = "special", text = "Optional boss: someone in the group needs the Egg of Hakkar (quest The God Hakkar, from Yeh'kinya in Tanaris) or Yeh'kinya's Scroll. Use it in the Sanctum of the Fallen God, kill the Hakkari Bloodkeepers and use their Hakkari Blood on the four braziers to summon the Avatar." } },
  [2994] = { { quest = 96335, kind = "special",
    text = "Don't kill The Questioner before Blazeroar, or the prisoner won't offer this quest. The chain that follows rewards a Fractured Insignia: collect 6 to make the Alcaz Operative Insignia toy (a Defias disguise)." } },
  [229] = { { item = 12344, kind = "special", wing = 2, quest = 4743,
    text = "Opens the door to Upper Blackrock Spire. Vaelan, at the entrance of Lower Blackrock Spire, gives the quest: the gemstones of Highlord Omokk, War Master Voone and Overlord Wyrmthalak, then Emberstrife forges the seal in the Wyrmbog (Dustwallow Marsh)." } },
  [209] = { { item = 9240, kind = "special",
    text = "Needed to summon Gahz'rilla. Make it at the Altar of Zul (Jintha'Alor) with the Sacred Mallet, from Qiaga the Keeper." } },
  [3001] = {
    { item = 11186, kind = "special", count = 15, text = "Summons Cinder: deposit 15 Red Power Crystals at his Titan Control Panel, up the hill south of the waterfall in the Path of the Shaper. Power crystals are found in Un'Goro Crater and inside the dungeon." },
    { item = 11184, kind = "special", count = 15, text = "Summons Snowtalon: deposit 15 Blue Power Crystals at his Titan Control Panel, in the cave behind the waterfall in the Path of the Shaper. Power crystals are found in Un'Goro Crater and inside the dungeon." },
    { item = 11188, kind = "special", count = 15, text = "Summons Bolt: deposit 15 Yellow Power Crystals at his Titan Control Panel, along the wall near Venomridge's patrol. Power crystals are found in Un'Goro Crater and inside the dungeon." },
    { item = 11185, kind = "special", count = 15, text = "Summons Vitrix: deposit 15 Green Power Crystals at his Titan Control Panel, in the Regrowth Vestibule. Power crystals are found in Un'Goro Crater and inside the dungeon." },
  },
}

ns.access = ACCESS

