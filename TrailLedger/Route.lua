local _, addon = ...
local starts = {
    Human="Northshire > Goldshire > Westfall. Learn the Sentinel Hill flight path.",
    Dwarf="Coldridge > Kharanos > Thelsamar. Take the Loch Modan flight path.",
    Gnome="Coldridge > Kharanos > Thelsamar. Take the Loch Modan flight path.",
    NightElf="Shadowglen > Dolanaar > Darkshore. Bind at Auberdine.",
    Orc="Valley of Trials > Sen'jin > Razor Hill. Head west into the Barrens.",
    Troll="Valley of Trials > Sen'jin > Razor Hill. Head west into the Barrens.",
    Tauren="Camp Narache > Bloodhoof > Thunder Bluff. Take the road east toward Camp Taurajo.",
    Scourge="Deathknell > Brill > The Sepulcher. Work Silverpine or take the zeppelin to Durotar."
}
local classes = {
    HUNTER={{10,"Complete Taming the Beast and Training the Beast at your local Hunter trainer."},
        {12,"Send your pet in first. Carry food and matching ammunition. Turn Growl off when a player tanks. Compare ranged DPS first, then Agility, crit and Stamina."},
        {20,"Train Aspect of the Cheetah for travel. Switch it off before taking hits."},
        {30,"Train Feign Death. Check weapon proficiency before swapping guns and bows."},
        {40,"Train mail and compare stats with your leather. Keep the better pieces."}},
    WARRIOR={{10,"Complete your Defensive Stance chain. Keep a shield and one-hander for tanking."},{20,"Check your armor quests. Weapon damage is your biggest solo upgrade."},{30,"Do The Islander for Berserker Stance. Follow The Windwatcher for a Whirlwind weapon. Bring help."},{50,"Start the class chain ending in Voodoo Feathers. Look for Diamond Flask."}},
    MAGE={{10,"Check your starter staff or wand quests. Favor Intellect and useful spell bonuses."},{20,"Complete Research Access to unlock Study."},{30,"Journey to the Marsh offers a wand. Return at 35 for the next equipment quest."},{42,"Look for A Lesson in Literacy and your Personal Spellbook."},{50,"Start Magecraft before Sunken Temple."},{60,"Visit Dire Maul for Arcane Refreshment."}},
    PRIEST={{5,"Do your Garments quest and look for a wand. Save healing gear for groups."},{10,"Check the trainer for your first racial ability quest."},{20,"Check your second racial spell quest."},{50,"Pick up Cenarion Aid before Sunken Temple."}},
    ROGUE={{10,"Compare main-hand damage and Agility. Check starter weapon quests."},{16,"Follow your lockpicking quest and practice on lockboxes."},{20,"Finish the poison chain. Bring supplies to refresh coatings."},{25,"Look for The Eye of Bhossca weapon chain. Its harder steps can wait."},{50,"Check the trainer for the Sunken Temple chain ending in The Azure Key."}},
    SHAMAN={{4,"Call of Earth unlocks the Earth Totem."},{10,"Complete Call of Fire. Favor weapon damage for Enhancement and keep a caster set for healing."},{20,"Complete Call of Water before leaving the region."},{30,"Get Call of Air and check Elemental Aid for weapon rewards."},{50,"Ask your trainer about the faction-specific elemental chain."}},
    DRUID={{10,"Complete Bear Form training. Carry healing gear if grouping."},{14,"Check your Cure Poison quest."},{16,"Start Aquatic Form before coastal quests."},{20,"Train Cat Form. Compare Agility and Strength for feral gear."},{50,"Follow the trainer lead to Torwa Pathfinder in Un'Goro."}},
    PALADIN={{12,"Learn Redemption through The Tome of Divinity or A Lesson in Divinity."},{20,"Check your weapon chain for Verigan's Fist or Wolfsbane. Carry a shield to tank."},{50,"Check your faction chain for the Mightstone or The Reliquary of Tyr."},{60,"Begin your Charger quest and plan materials with your group."}},
    WARLOCK={{1,"Finish the Imp quest. Keep space for soul shards as you level."},{10,"Complete the Voidwalker chain. Upgrade your wand when affordable."},{20,"Do Devourer of Souls for your demon and soul pouch."},{30,"Seek Strahad for the Felhunter."},{50,"Start An Imp's Request and check What Niby Commands in Felwood."},{60,"Start the Dreadsteed chain and plan a Dire Maul trip."}}
}
function addon.route(horde, race, sky, class)
    local steps = {}
    local hunter = class == "HUNTER"
    local function add(level,title,body,id,zone,x,y)
        steps[#steps+1]={level=level,title=title,body=body,id=id,zone=zone,x=x,y=y,order=#steps+1}
    end
    add(1,"First circuit",sky and "Zephras Isle • Follow the village quests from Thendal to Shen'dar, then Valanaar. Use Walk on Air on descents." or starts[race] or "Finish your starter village and follow the road to the next inn.")
    if sky then
        add(4,"The Problem With Prideclaws","Find Indari Sunseam in Shen'dar. Turn in for the 6-slot Simple Leather Satchel.",92515,"Zephras Isle",44.7,44.5)
    end
    add(5,"Start your travel fund","Train Skinning plus Mining or Herbalism. Carry the needed tools. Sell spare materials on the auction house after comparing vendor prices. Train Cooking and First Aid. Check camping recipes at profession skill 20.")
    if sky and hunter then
        add(10,"Taming the Beast • Crawler","Start with Quel'ana Quickgale in Valanaar (59.6, 72.6). Use the rod on a Windsong Crawler near water. Return after each tame.",94978,"Zephras Isle",51.5,60.6)
        add(10,"Taming the Beast • Galestrider","Take the next rod. Tame an Ornery Galestrider, then return to Quel'ana.",94979,"Zephras Isle",55.9,71)
        add(10,"Taming the Beast • Vuldren","Tame a Vuldren Alpha in the lowlands. Return to Quel'ana for Tame Beast, Call Pet and Dismiss Pet.",94013,"Zephras Isle",49.1,82)
        add(10,"Training the Beast","Speak with the nearby pet trainer in Valanaar. Check Feed Pet, Revive Pet and Beast Training. Tame a permanent pet before departure.",94050,"Zephras Isle",59.6,72.6)
    end
    for _,entry in ipairs(classes[class] or {}) do
        if not (sky and hunter and entry[1]==10) then add(entry[1],"Class training",entry[2]) end
    end
    if sky then add(11,"Valanaar docks",horde and "Take the Horde skyboat to Orgrimmar. Train and restock before heading to the Crossroads." or "Take the Alliance skyboat to Stormwind. Travel through Elwynn to Sentinel Hill.") end
    if horde then
        add(12,"The Crossroads","Bind here and learn the flight path. Take the nearby hunting and oasis quests together. Head east to Ratchet after the first loop.")
        add(12,"Plainstrider Menace","Talk to Sergra Darkthorn. Hunt plainstriders near the road.",844,"The Barrens",52,31)
        add(12,"Raptor Thieves","See Gazrog. Collect heads while working the surrounding plains.",869,"The Barrens",52,30)
        add(13,"Parts and Pieces","Visit Wrenix the Wretched in Ratchet. Collect parts for an 8-slot Scuffed Shipping Crate.",97253,"The Barrens",63.1,36.3)
        add(15,"Optional • Ragefire Chasm","Collect Orgrimmar dungeon quests. Hunters can watch for Oggleflint's Barbaric Crossbow. If in Tirisfal instead, run Ruins of Lordaeron and loot the Baron's head.")
        add(18,"Deviate Hides","Find Nalpak in the cave above Wailing Caverns before entering. Collect hides for a 10-slot pack. Pick up Leaders of the Fang if available.",1486,"The Barrens",46,35.7)
        add(19,"Wailing Caverns","Finish the Fanglords and the escort. Check Lord Serpentis for Venomstrike and the dungeon for Leggings of the Fang. Return the hides above the entrance.")
        add(21,"Stonetalon and Ashenvale","Quest from Sun Rock Retreat. Continue to Splintertree Post and Zoram'gar. For an eastern route use Silverpine, Shadowfang Keep and Tarren Mill.")
        add(23,"Stronger than Steel","Optional Mulgore trip for the 12-slot Spidersilk Pouch. See Yorn Grimtotem. Return later if the targets are too high.",96260,"Mulgore",32.4,20)
        add(27,"Tarren Mill","Pick up The Grave Knight and Prison Break In for City of Dalaran. For Gnomeregan, take Rig Wars then Chief Engineer Scooty in Orgrimmar and visit Booty Bay.")
        add(28,"Thousand Needles","Fly to Camp Taurajo, go south by the Great Lift and bind at Freewind Post. Work toward the Shimmering Flats.")
    else
        add(12,"Westfall, Darkshore or Loch Modan","Use Sentinel Hill, Auberdine or Thelsamar. Take the Deadmines lead-ins from the People's Militia and Defias Brotherhood hubs if in Westfall.")
        add(16,"Optional • Hall of Thanes","Collect quests at Gol'Bolar Quarry and the entrance below Ironforge. Hunters can check Old Ironforge Incursion for a gun.")
        add(19,"Deadmines or Redridge","Finish the Defias chain in Westfall with a group or take the Lakeshire quests. Check Vyrin's Revenge in Loch Modan for bag space.")
        add(22,"Duskwood or Ashenvale","Bind in Darkshire for the Night Watch quests or head to Ashenvale for Blackfathom Deeps. Pick up Stockade quests in Stormwind.")
        add(26,"Wetlands","Work from Menethil Harbor. Do Young Crocolisk Skins and The Greenwarden before Excavation Site. Collect Gnomeregan quests in Ironforge.")
        add(28,"Southshore","Start An Alarming Request for City of Dalaran. Start Brother Anton for the Scarlet Monastery chain.")
    end
    add(24,"Optional • Blackfathom Deeps","Group on the Ashenvale coast. Hunters can look for Naga Heartpiercer from Lady Sarevess or Fallenroot Longbow from Lorgus Jett.")
    add(25,"Legacy and supplies","Check Legacy at 25, 45 and 60. Replace small bags with crafted bags if affordable. Bank spare materials. Keep a reserve for training.")
    add(30,"Cozy Sleeping Bag","Optional travel chain from level 14. Start at "..(horde and "the burned tower south of Camp Taurajo, then visit Westfall." or "Westfall, then visit the southern Barrens.").." Follow the clues into Stonetalon and beyond for the Old Toolbox (12 slots) and sleeping bag.")
    add(31,horde and "A Vengeful Fate" or "The Crone of the Kraul",(horde and "Start at Auld Stonespire in Thunder Bluff." or "Follow Lonebrow's Journal to Falfindel in Feralas.").." Defeat Charlga Razorflank in Razorfen Kraul. Hunters gain Quilboar Blaster. Check gun training and bullets.",horde and 1102 or 1101)
    add(32,"Northern Stranglethorn","Learn the Booty Bay flight path. Start all three hunting series at Nesingwary's Expedition. Work on tigers, panthers and raptors between other trips.")
    add(34,"Scarlet Monastery", (horde and "Pick up Into the Scarlet Monastery from Varimathras in Undercity." or "Finish Brother Anton's chain and get In the Name of the Light from Southshore.").." Clear Library for the Scarlet Key. Check Doan for Spellsever Crossbow. Return for Armory and Cathedral.")
    add(36,"Dustwallow or Stranglethorn",(horde and "Use Brackenwall Village." or "Use Theramore.").." Finish local outdoor quests. Run Razorfen Downs for Vanquisher's Sword quests or The Drowned City west of Grom'gol.")
    add(38,"Riverglades","Enter from the Swamp of Sorrows or sail from Steamwheedle Port. Get the flight path at "..(horde and "Rog'mar." or "Farholde Keep.").." Finish yellow quests near the hub. Sell leather and cloth for riding.")
    add(40,"First mount",(class=="PALADIN" or class=="WARLOCK") and "Complete your class mount quest for Apprentice Riding. Check your spellbook before paying a trainer." or (sky and "Return to Genn Fairweather on Zephras Isle." or "Visit your racial riding trainer.").." Budget 100g or 90g with Honored discount. Claim the first free mount.")
    add(41,"Big Game Hunter","Finish the three mastery lines, then group for King Bangalash. Compare the reward with your weapon before choosing.",208,"Stranglethorn Vale",35.6,10.5)
    add(42,"Krol'dok and Badlands","Run Krol'dok Stronghold in Riverglades or continue to Badlands for Uldaman. If staying west, visit Shen'dralas through southern Desolace.")
    add(44,"Gadgetzan and Feralas","Pick up Tanaris pirate and desert quests. Stack Zul'Farrak quests before a full run. In Feralas work from "..(horde and "Camp Mojache." or "Feathermoon Stronghold."))
    if horde then add(46,"Job Opening: Guard Captain of Revantusk Village","Read the notice in Revantusk. Group for Jintha'Alor and return for Rune of the Guard Captain.",7862,"The Hinterlands",79.1,79) end
    add(48,"Corruption of Earth and Seed",(horde and "See Selendra south of Shadowprey Village." or "See Keeper Marandis at Nijel's Point.").." Run Maraudon through Princess Theradras. Hunters can take Verdant Keeper's Aim. Check for Blackstone Ring.",horde and 7064 or 7065,"Desolace",horde and 26 or 63,horde and 77 or 10)
    add(49,"Finish high-level quest hubs","Quest in Searing Gorge or the Hinterlands. Many level 48+ quests pay extra gold. Sell cloth, herbs or ore and set aside funds for level 60.")
    if hunter then
        add(50,"The Hunter's Charm","Take the trainer quest in a capital, then visit Ogtinc in Azshara.",8151,"Azshara",42.4,42.6)
        add(50,"Courser Antlers","Collect two Perfect Courser Antlers and return to Ogtinc.",8153,"Azshara",42.4,42.6)
        add(50,"Wavethrashing","Collect six Wavethrasher Scales on the coast and return to Ogtinc.",8231,"Azshara",42.4,42.6)
        add(52,"The Green Drake","Kill Morphaz in Sunken Temple, Swamp of Sorrows. Return his tooth to Ogtinc. Check Devilsaur Eye for ranged damage.",8232,"Azshara",42.4,42.6)
    end
    add(51,"Un'Goro Crater","Bind near Marshal's Refuge. Combine dinosaur and pylon trips. Save colored Power Crystals for the consoles in Shaper's Terrace.")
    add(53,"Sunken Temple or Alcaz Prison","Complete class prerequisites before Temple. Check the Alcaz lead-in with "..(horde and "Eitrigg in Orgrimmar." or "Mathias Shaw in Stormwind.").." Solo alternative: Felwood or Burning Steppes.")
    add(54,"Blackrock Depths","Speak to Franclorn Forgewright while a ghost for Dark Iron Legacy. Get the Shadowforge Key for return trips.")
    add(55,"Western Plaguelands","Start at "..(horde and "The Bulwark." or "Chillwind Camp.").." Clear the cauldron chain. Check the Scholomance Skeleton Key quests. Visit Light's Hope Chapel for the next flight path.")
    add(56,"Onyxia preparation",horde and "Visit Warlord Goretooth in Kargath before Lower Blackrock Spire. Follow the chain through Upper Spire and Rexxar for the Drakefire Amulet." or "Start Dragonkin Menace at Morgan's Vigil. Follow the Marshal Windsor chain through Blackrock Depths for the Drakefire Amulet.")
    add(57,"Eastern Plaguelands","Work from Light's Hope Chapel. Group for Stratholme or Scholomance. Alternative: Blackmaw Hold in Azshara. Hunters can also look for Blackcrow in Lower Blackrock Spire.")
    add(58,"Mapping the Way Forward","Check the Un'Goro survey quest and prepare colored crystals with your group. Run Shaper's Terrace for gear including Thunderhoof's Deep Jungle Rifle.",95925)
    add(59,"Last stretch","Finish quests around Everlook in Winterspring or Cenarion Hold in Silithus. In Dire Maul, collect the Crescent Key and check your class book for Royal Seal of Eldre'Thalas.")
    add(60,"Level 60 checklist","Check Legacy, final trainer ranks and Journeyman Riding. Finish missing dungeon keys, class quests and Onyxia attunement. Explore Mount Hyjal or plan Barrow Deeps with your group.")
    local hubs={
        ["The Crossroads"]={"The Barrens",52,31},
        ["Tarren Mill"]={"Hillsbrad Foothills",62,21},
        ["A Vengeful Fate"]={"Thunder Bluff",36,59.9},
        ["The Crone of the Kraul"]={"Feralas",89.6,46.4},
        ["Northern Stranglethorn"]={"Stranglethorn Vale",35.6,10.5},
        ["Scarlet Monastery"]=horde and {"Undercity",56,92} or {"Hillsbrad Foothills",51,58},
        ["Gadgetzan and Feralas"]={"Tanaris",52,28},
        ["Un'Goro Crater"]={"Un'Goro Crater",43,9},
        ["Eastern Plaguelands"]={"Eastern Plaguelands",81,59},
        ["Last stretch"]={"Winterspring",61,38}
    }
    if sky then
        hubs["First circuit"]={"Zephras Isle",45.3,44.3}
        hubs["First mount"]={"Zephras Isle",53.8,81.2}
    end
    for _,step in ipairs(steps) do
        local hub=hubs[step.title]
        if hub then step.zone,step.x,step.y=hub[1],hub[2],hub[3] end
    end
    table.sort(steps,function(a,b)
        if a.level == b.level then return a.order < b.order end
        return a.level < b.level
    end)
    return steps
end
