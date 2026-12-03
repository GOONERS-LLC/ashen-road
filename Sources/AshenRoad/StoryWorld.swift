import Foundation

// The open road: the Waymark Stone and seven regions you can travel between freely.
// Every region hub links back to the Waymark Stone.

extension Story {

    static let openRoad: [StoryScene] = [
        StoryScene(
            id: "waymark", chapter: "THE OPEN ROAD · THE WAYMARK STONE", title: "Every road at once",
            body: "The Waymark Stone is older than the empire that fell here. Someone carved every road in the country into it, and the rain has worn them into channels, so that when it pours the whole map runs with water.\n\nFrom the top you can see all of it: smoke from the Thornwood, the glitter of the Saltglass, the grey walls of Greywater, the red marsh, the hills where the barrows sleep, the black smoke of Iron Hollow, the drowned abbey on its rock. And at the end of the coast, the dead lighthouse, waiting.",
            ambience: "Rain running through carved roads", choices: [
                Choice(title: "The lighthouse cliffs", hint: "The main road · relight the beacon when you are ready", destination: "lighthouse", requirement: Need.notFlag("act2", "The beam is lit · the council waits in the lamp room"), journalEntry: "You turned toward the lighthouse.") { _ in },
                Choice(title: "Cape Sorrow, before the spring tide", hint: "Act II · the council in the lamp room", destination: "a2Council", requirement: Need.all(Need.flag("act2", "Light the beacon first"), Need.notFlag("act2_done", "It is over"))) { _ in },
                Choice(title: "Greywater, the walled port", hint: "Factions, the pit, Hollin’s forge, Corwin Hale", destination: "greywater") { _ in },
                Choice(title: "The Lantern Market", hint: "Weapons, armour, salves, and supplies", destination: "market") { _ in },
                Choice(title: "Mirefen, the drowned parish", hint: "Red marsh stilt-town · a missing daughter and a thing in the pool", destination: "mirefen", journalEntry: "You took the causeway into Mirefen.") { _ in },
                Choice(title: "The Saltglass", hint: "Desert of fused sand · caravans, reavers, a buried temple", destination: "dunes", journalEntry: "You walked out onto the Saltglass.") { _ in },
                Choice(title: "The Thornwood", hint: "Hunters, charcoal-burners, the white hart, the Briar Mother", destination: "thornwood", journalEntry: "You entered the Thornwood.") { _ in },
                Choice(title: "The Highmoor barrows", hint: "Burial hills of a dead king · the hardest road", destination: "barrows", requirement: Need.flag("knows_barrows", "You do not know the way · ask in Greywater or Thornwood"), journalEntry: "You climbed onto the Highmoor.") { _ in },
                Choice(title: "Iron Hollow", hint: "Mining town in debt to one man · a strike is coming", destination: "ironHollow", journalEntry: "You came down into Iron Hollow.") { _ in },
                Choice(title: "The Abbey of the Undertow", hint: "A half-drowned abbey on the coast rocks", destination: "abbey", journalEntry: "You crossed the causeway to the Abbey of the Undertow.") { _ in },
                Choice(title: "Make camp under the stone", hint: "Spend 1 supply · restore all health and 1 resolve", destination: "waymark", requirement: { s in
                    if s.health >= s.maxHealth { return "You are already rested" }
                    return s.supplies >= 1 ? nil : "Need 1 supply"
                }) { s in s.spendSupplies(1); s.health = s.maxHealth; s.resolve += 1 }
            ])
    ]

    // MARK: Mirefen

    static let mirefen: [StoryScene] = [
        StoryScene(
            id: "mirefen", chapter: "MIREFEN · THE DROWNED PARISH", title: "A town on stilts and promises",
            body: "Mirefen was a parish before the marsh came up and took the church. Now it is forty houses on stilts above red water, joined by rope bridges, and the bell tower sticks out of the pool at the centre like a drowned man’s arm.\n\nThe fishing here is too good. The nets come up full every morning. Nobody will tell you why, and every mother in town watches you like you might be the reason.",
            ambience: "Eels turning in red water", choices: [
                Choice(title: "Headman Osk’s house", hint: "The headman has been asking every stranger for help", destination: "mfHeadman") { _ in },
                Choice(title: "Old Pell’s herb boat", hint: "Salves, charms, and reed armour", destination: "mfHerbalist") { _ in },
                Choice(title: "The sunken shrine", hint: "The old church, under the water · something guards it", destination: "mfShrine") { _ in },
                Choice(title: "The deep pool", hint: "Where the bell tower stands", destination: "mfPool", requirement: Need.flag("q_eelwife", "Talk to Headman Osk first")) { _ in },
                Choice(title: "Return to the Waymark Stone", hint: "Leave Mirefen", destination: "waymark") { _ in }
            ]),
        StoryScene(
            id: "mfHeadman", chapter: "MIREFEN · THE DROWNED PARISH", title: "Headman Osk",
            body: "Osk is a big man gone soft, with a fisherman’s hands and a merchant’s rings. His daughter Wenna went into the deep pool four nights ago. “The Eel-Wife took her,” he says. “It is not her turn. It was never going to be her turn. I paid for that.”\n\nHe does not explain what he means by paid. His wife, at the window, does not turn around.",
            ambience: "Rain on a reed roof", choices: [
                Choice(title: "Promise to bring Wenna back", hint: "Begin The Eel-Wife’s Due · Osk pays 5 silver now", destination: "mirefen", requirement: Need.notFlag("q_eelwife", "You already took the job"), journalEntry: "You promised Osk you would bring Wenna back from the pool.") { s in s.silver += 5; s.mark("q_eelwife") },
                Choice(title: "Ask what he paid, and to whom", hint: "Learn the truth of Mirefen’s bargain", destination: "mfHeadman", requirement: Need.notFlag("knows_bargain", "You already know"), check: StatCheck(.presence, 4), journalEntry: "Osk admitted Mirefen gives the Eel-Wife a child every seven years, and he paid to keep Wenna off the list.") { s in s.mark("knows_bargain"); s.mark("q_eelwife") },
                Choice(title: "Ask his wife instead", hint: "She has not said a word", destination: "mfHeadman", requirement: Need.notFlag("wenna_letter", "You already spoke to her"), check: StatCheck(.wits, 5), journalEntry: "Osk’s wife gave you Wenna’s letter. Wenna was not taken. She went.") { s in s.mark("wenna_letter"); s.mark("q_eelwife"); s.inventory.append("Wenna’s letter") },
                Choice(title: "Back to the rope bridges", hint: "Leave Osk’s house", destination: "mirefen") { _ in }
            ]),
        StoryScene(
            id: "mfHerbalist", chapter: "MIREFEN · THE DROWNED PARISH", title: "Old Pell’s herb boat",
            body: "Pell lives in a flat-bottomed boat roofed with drying herbs. She is blind, cheerful, and knows exactly how much silver you are carrying by the sound of your walk.\n\n“Reed-weave,” she says, patting a cuirass. “Turns a knife. Floats, too, which iron will not.”",
            ambience: "Herbs rustling overhead", choices: [
                Choice(title: "Offer to read Pell’s recipe book", hint: "She cannot read it any more", destination: "scholarPell", requirement: Need.all(Need.origin("scholar", "Hedge-scholar"), Need.notFlag("pell_recipe", "You read her the page"))) { _ in },
                Shop.buy("Reed-weave cuirass", returnTo: "mfHerbalist"),
                Shop.buy("Pell’s bitterroot charm", returnTo: "mfHerbalist"),
                Shop.salves(2, price: 3, returnTo: "mfHerbalist"),
                Shop.supplies(2, price: 3, returnTo: "mfHerbalist"),
                Choice(title: "Ask Pell about the Eel-Wife", hint: "Learn what the creature wants", destination: "mfHerbalist", requirement: Need.notFlag("pell_lore", "Pell has told you all she knows"), journalEntry: "Pell said the Eel-Wife was a woman once, the first child Mirefen ever gave away.") { s in s.mark("pell_lore"); s.resolve += 1 },
                Choice(title: "Back to the rope bridges", hint: "Leave the herb boat", destination: "mirefen") { _ in }
            ]),
        StoryScene(
            id: "mfShrine", chapter: "MIREFEN · THE DROWNED PARISH", title: "The sunken shrine",
            body: "At low water you can wade into the old church nave up to your chest. The pews are still there, furred with weed. At the altar, something in a rotted priest’s cassock stands very still, holding a mace of black bog-iron, as if waiting for a service that will never start.",
            ambience: "Water lapping at stone pews", choices: [
                Choice(title: "Challenge the drowned priest", hint: "Fight the bog revenant for its mace", destination: "revenantBattle", requirement: Need.notFlag("revenant_slain", "The shrine is quiet now"), journalEntry: "You fought the drowned priest of Mirefen.") { _ in },
                Choice(title: "Finish the service it is waiting for", hint: "Say the old words · it lays down the mace and sinks", destination: "mirefen", requirement: Need.notFlag("revenant_slain", "The shrine is quiet now"), check: StatCheck(.wits, 6), journalEntry: "You finished the drowned priest’s last service. It gave you its mace and slept.") { s in s.mark("revenant_slain"); s.acquire("Bog-iron mace"); s.resolve += 2; s.gainXP(8) },
                Choice(title: "Wade back out", hint: "Leave it waiting", destination: "mirefen") { _ in }
            ]),
        StoryScene(id: "revenantBattle", chapter: "ENCOUNTER · THE SUNKEN SHRINE", title: "The drowned priest", body: "It turns. There is nothing behind its eyes but marsh water. The mace comes up slow and certain.", ambience: "Bog water churning", choices: []),
        StoryScene(
            id: "mfPool", chapter: "MIREFEN · THE DROWNED PARISH", title: "The Eel-Wife",
            body: "The pool around the bell tower is black and perfectly still. When you call, the water bulges, and she rises: a long body of eel muscle as thick as a boat, and at the front of it, the face of a grey old woman, calm and tired.\n\nWenna sits on the bell tower ledge above her, dry, unharmed, swinging her legs. “Go away,” Wenna says. “I’m not coming back.”\n\n“Every seven years they give me a child,” the Eel-Wife says, “and every seven years the nets are full. I did not ask for this one. She came on her own. Her father bought another family’s child in her place.”",
            ambience: "A bell tower creaking in still water", choices: [
                Choice(title: "Kill the Eel-Wife", hint: "End the bargain by force · Mirefen loses its fish forever", destination: "eelwifeBattle", journalEntry: "You attacked the Eel-Wife.") { _ in },
                Choice(title: "Remake the bargain: oil and songs, not children", hint: "Mirefen keeps its fish and its children · Wenna goes home", destination: "mfAfter", check: StatCheck(.presence, 5), journalEntry: "You remade Mirefen’s bargain with the Eel-Wife. No more children.") { s in s.mark("eelwife_bargain"); s.renown += 4; s.gainXP(10) },
                Choice(title: "Tell the Eel-Wife you know who she was", hint: "Needs Pell’s story · she lets every child go, and you", destination: "mfAfter", requirement: Need.flag("pell_lore", "Learn the Eel-Wife’s story from Pell"), journalEntry: "You named the Eel-Wife for the girl she was. She wept, and remade the bargain.") { s in s.mark("eelwife_bargain"); s.renown += 3; s.resolve += 2; s.gainXP(10) },
                Choice(title: "Take Wenna away from Mirefen entirely", hint: "Not home, not the pool · somewhere of her own choosing", destination: "mfAfter", journalEntry: "You took Wenna out of Mirefen. She chose Greywater.") { s in s.mark("wenna_freed"); s.acquire("Wenna’s fish-knife"); s.resolve += 1; s.gainXP(8) }
            ]),
        StoryScene(id: "eelwifeBattle", chapter: "ENCOUNTER · THE DEEP POOL", title: "The Eel-Wife", body: "The calm face does not change, even as the body behind it coils to strike. The water around the bell tower begins to turn.", ambience: "The pool churning red", choices: []),
        StoryScene(
            id: "mfAfter", chapter: "MIREFEN · THE DROWNED PARISH", title: "What Mirefen owes",
            body: "Word goes around the rope bridges faster than you can walk them. By the time you reach the headman’s house, the whole town is out on the walkways, silent, looking at you.\n\nOsk opens his mouth. His wife speaks first. “Thank you,” she says, and closes the door in his face.",
            ambience: "A whole town holding its breath", choices: [
                Choice(title: "Collect what Osk promised", hint: "Gain 10 silver", destination: "mirefen", requirement: Need.notFlag("osk_paid", "Osk has nothing left to give"), journalEntry: "Osk paid you, and would not meet your eye.") { s in s.silver += 10; s.mark("osk_paid") },
                Choice(title: "Refuse his silver", hint: "Gain 2 renown · Mirefen remembers", destination: "mirefen", requirement: Need.notFlag("osk_paid", "Osk has nothing left to give")) { s in s.renown += 2; s.mark("osk_paid") }
            ])
    ]

    // MARK: The Saltglass

    static let dunes: [StoryScene] = [
        StoryScene(
            id: "dunes", chapter: "THE SALTGLASS · DESERT OF FUSED SAND", title: "The glass caravanserai",
            body: "The last war of the old empire ended here, with fire. The sand melted and set into glass, and three hundred years of wind have scoured it into ridges that sing when the sun comes up.\n\nThe caravanserai is a ring of mud walls around a well. Camels, salt sledges, a fire-mage’s ruined watchtower on the horizon, and a nomad trader who has seen you before, he says, in a dream.",
            ambience: "Glass ridges humming in the heat", choices: [
                Choice(title: "Watch the shell game by the well", hint: "The drovers are losing their wages", destination: "cutShells", requirement: Need.all(Need.origin("cutpurse", "Cutpurse"), Need.notFlag("shells_done", "The shell man has gone"))) { _ in },
                Choice(title: "Caravan master Sefa Imrah", hint: "She is hiring guards", destination: "dnCaravan") { _ in },
                Choice(title: "The nomad trader’s tent", hint: "Desert steel, glassweave, wraps", destination: "dnNomads") { _ in },
                Choice(title: "The Temple of the Hours", hint: "A sun-dial temple half buried in glass", destination: "dnTemple") { _ in },
                Choice(title: "The hermit in the ruined watchtower", hint: "The last fire-mage of the empire, people say", destination: "dnHermit") { _ in },
                Choice(title: "Return to the Waymark Stone", hint: "Leave the Saltglass", destination: "waymark") { _ in }
            ]),
        StoryScene(
            id: "dnCaravan", chapter: "THE SALTGLASS · DESERT OF FUSED SAND", title: "Sefa Imrah",
            body: "Sefa is sixty, sun-black, and runs the only salt caravan that still crosses the Saltglass. Reavers took her last two. “Fifteen sledges of salt to the coast wells,” she says. “Three days across. They will come on the second night. I need someone who will still be standing on the third morning.”",
            ambience: "Camels complaining", choices: [
                Choice(title: "Take the job", hint: "Begin Across the Glass · escort the caravan", destination: "dnCrossing", requirement: Need.noneOf(["q_caravan", "caravan_done"], "You already took the job"), journalEntry: "You signed on to guard Sefa Imrah’s salt caravan.") { s in s.mark("q_caravan") },
                Choice(title: "Continue the crossing", hint: "Back out onto the glass with the caravan", destination: "dnCrossing", requirement: { s in
                    if s.has("caravan_done") { return "The caravan has arrived" }
                    return s.has("q_caravan") ? nil : "Take the job first"
                }) { _ in },
                Choice(title: "Back to the caravanserai", hint: "Leave Sefa", destination: "dunes") { _ in }
            ]),
        StoryScene(
            id: "dnCrossing", chapter: "THE SALTGLASS · DESERT OF FUSED SAND", title: "The second night",
            body: "On the second night the glass goes cold and loud, and you see them: torches on the ridge, a dozen of them, moving parallel to the caravan. Reavers. Sefa does not stop the sledges. She just looks at you.\n\nTo the north there is a gully the sledges could take, if someone scouted it. To the south, the reavers’ own camp, nearly empty now that they are all on the ridge.",
            ambience: "Torches on a singing ridge", choices: [
                Choice(title: "Hold the line and fight", hint: "Meet the reavers head on", destination: "reaverBattle", journalEntry: "You held the line against the Saltglass reavers.") { _ in },
                Choice(title: "Scout the north gully", hint: "Lead the sledges around them in the dark", destination: "dnWells", check: StatCheck(.finesse, 5), journalEntry: "You led the salt caravan through the north gully unseen.") { s in s.mark("caravan_done"); s.gainXP(10) },
                Choice(title: "Burn the reavers’ empty camp", hint: "They will turn back to save their water", destination: "dnWells", check: StatCheck(.wits, 5), journalEntry: "You burned the reaver camp and they turned back to save their water.") { s in s.mark("caravan_done"); s.mark("reavers_burned"); s.gainXP(10) },
                Choice(title: "Walk out and talk to their chief", hint: "Offer them a share of salt for safe passage", destination: "dnWells", check: StatCheck(.presence, 6), journalEntry: "You bought the caravan’s passage from the reaver chief with a sledge of salt.") { s in s.mark("caravan_done"); s.mark("reavers_paid"); s.renown += 2; s.gainXP(10) }
            ]),
        StoryScene(id: "reaverBattle", chapter: "ENCOUNTER · THE SALTGLASS", title: "Reavers on the ridge", body: "They come down off the glass ridge on foot, hooked swords low, shouting the names of the caravans they have already taken.", ambience: "Glass cracking under boots", choices: []),
        StoryScene(
            id: "dnWells", chapter: "THE SALTGLASS · DESERT OF FUSED SAND", title: "The coast wells",
            body: "On the third morning the sledges roll into the coast wells with every sack of salt still lashed down. Sefa pays you without counting, then counts twice more out of habit.\n\n“You’ll always have a place on my sledges,” she says, “and a blade from my own rack.”",
            ambience: "Water in a stone well", choices: [
                Choice(title: "Take the glass-edge scimitar and your pay", hint: "Gain 12 silver and her blade", destination: "dunes", requirement: Need.notFlag("sefa_paid", "Sefa has paid you"), journalEntry: "Sefa paid you and gave you her glass-edge scimitar.") { s in s.silver += 12; s.acquire("Glass-edge scimitar"); s.mark("sefa_paid"); s.mark("caravan_done") },
                Choice(title: "Take double pay instead of the blade", hint: "Gain 20 silver", destination: "dunes", requirement: Need.notFlag("sefa_paid", "Sefa has paid you")) { s in s.silver += 20; s.mark("sefa_paid"); s.mark("caravan_done") }
            ]),
        StoryScene(
            id: "dnNomads", chapter: "THE SALTGLASS · DESERT OF FUSED SAND", title: "The nomad trader",
            body: "The trader’s tent is lined with things the glass has given up: blades from the old war, cloth spun with glass thread, a dead fire-mage’s rod in a velvet box. He sets prices by looking at your boots.",
            ambience: "Wind flapping the tent", choices: [
                Shop.buy("Reaver’s khopesh", returnTo: "dnNomads"),
                Shop.buy("Ember-glass rod", returnTo: "dnNomads"),
                Shop.buy("Glassweave robe", returnTo: "dnNomads"),
                Shop.buy("Sand-wind wraps", returnTo: "dnNomads"),
                Shop.supplies(3, price: 4, returnTo: "dnNomads"),
                Choice(title: "Back to the caravanserai", hint: "Leave the tent", destination: "dunes") { _ in }
            ]),
        StoryScene(
            id: "dnTemple", chapter: "THE SALTGLASS · DESERT OF FUSED SAND", title: "The Temple of the Hours",
            body: "Only the top of the temple shows above the glass: a great stone sun-dial, its gnomon snapped. Below it, a sealed door with twelve bronze hour-marks, and on the threshold, the dried bodies of people who guessed the wrong hour.\n\nThe empire’s fire fell at a particular hour. The door wants that hour.",
            ambience: "Hot stone ticking", choices: [
                Choice(title: "Read the inscription around the dial", hint: "Old imperial script", destination: "scholarHours", requirement: Need.all(Need.origin("scholar", "Hedge-scholar"), Need.notFlag("temple_opened", "The temple is already open"))) { _ in },
                Choice(title: "Set the dial to the hour the fire fell", hint: "Work it out from the shadows burned into the glass", destination: "dnSanctum", requirement: Need.notFlag("temple_opened", "The temple is already open"), check: StatCheck(.wits, 5), journalEntry: "You set the Temple of the Hours to the hour of the fire, and it opened.") { s in s.mark("temple_opened"); s.gainXP(8) },
                Choice(title: "Force the door with a sledge beam", hint: "It gives, but the threshold trap catches you (lose 3 health)", destination: "dnSanctum", requirement: Need.notFlag("temple_opened", "The temple is already open"), check: StatCheck(.might, 6), journalEntry: "You smashed your way into the Temple of the Hours.") { s in s.mark("temple_opened"); s.hurt(3); s.gainXP(6) },
                Choice(title: "Ask the hermit about the hour", hint: "Needs the hermit’s trust", destination: "dnSanctum", requirement: { s in
                    if s.has("temple_opened") { return "The temple is already open" }
                    return s.has("hermit_trust") ? nil : "Earn the hermit’s trust first"
                }, journalEntry: "The hermit told you the hour, and the temple opened.") { s in s.mark("temple_opened"); s.gainXP(6) },
                Choice(title: "Back to the caravanserai", hint: "Leave the temple", destination: "dunes") { _ in }
            ]),
        StoryScene(
            id: "dnSanctum", chapter: "THE SALTGLASS · DESERT OF FUSED SAND", title: "The sanctum of noon",
            body: "Inside, a shaft cut through the glass lets in a single beam of sunlight, and it falls on two things. A glaive of pale steel lying across an altar, and beside it a heart-sized lump of glass that holds, somehow, a small and steady flame.\n\nThe altar is carved with one instruction: ONE.",
            ambience: "Sunlight humming on steel", choices: [
                Choice(title: "Take the Sunsteel glaive", hint: "Weapon · power 6", destination: "dunes", requirement: Need.noneOf(["sanctum_glaive", "sanctum_heart"], "The altar is empty"), journalEntry: "You took the Sunsteel glaive from the Temple of the Hours.") { s in s.acquire("Sunsteel glaive"); s.mark("sanctum_glaive") },
                Choice(title: "Take the dial-heart", hint: "A flame that never goes out · 3 resolve and +2 max health", destination: "dunes", requirement: Need.noneOf(["sanctum_glaive", "sanctum_heart"], "The altar is empty"), journalEntry: "You took the dial-heart from the Temple of the Hours.") { s in s.inventory.append("Dial-heart"); s.resolve += 3; s.maxHealth += 2; s.heal(2); s.mark("sanctum_heart") },
                Choice(title: "Leave both", hint: "Back to the caravanserai", destination: "dunes") { _ in }
            ]),
        StoryScene(
            id: "dnHermit", chapter: "THE SALTGLASS · DESERT OF FUSED SAND", title: "The last fire-mage",
            body: "The hermit is so old his skin has gone like paper. He was a fire-mage of the empire, he says, and he was here, at the end. “We did not lose the war,” he says. “We called something to win it. A bell, big as a city, under the sea. We rang it once. It is still ringing. Your people call it the Quiet.”",
            ambience: "Sand hissing through a broken window", choices: [
                Choice(title: "Listen to the whole story", hint: "Learn what the Quiet is · gain his trust and the ember-glass lens", destination: "dnHermit", requirement: Need.notFlag("hermit_trust", "He has told you everything"), journalEntry: "The hermit told you the Quiet is a war-bell the empire rang under the sea.") { s in s.mark("hermit_trust"); s.mark("knows_quiet"); s.acquire("Ember-glass lens"); s.resolve += 2; s.gainXP(6) },
                Choice(title: "Ask him to teach you the ember arts", hint: "Raise Wits by 1", destination: "dnHermit", requirement: { s in
                    if s.has("hermit_taught") { return "He has taught you what he can" }
                    return s.has("hermit_trust") ? nil : "Earn his trust first"
                }, journalEntry: "The hermit taught you to hold fire in your mind.") { s in s.raise(.wits); s.mark("hermit_taught") },
                Choice(title: "Leave him to the sand", hint: "Back to the caravanserai", destination: "dunes") { _ in }
            ])
    ]

    // MARK: Thornwood

    static let thornwood: [StoryScene] = [
        StoryScene(
            id: "thornwood", chapter: "THE THORNWOOD", title: "The hunter’s lodge",
            body: "The Thornwood is old forest gone wrong: oaks strangled by briar, paths that close behind you, thorns as long as fingers. The hunters’ lodge sits in the one clearing the briars have never taken, built of whole logs and antler.\n\nSmoke from the charcoal-burners’ village rises to the east. To the north, the briar is so thick it looks like a wall, and people say it talks.",
            ambience: "Briars creaking in the wind", choices: [
                Choice(title: "Kesh, the huntress", hint: "The lodge’s best tracker, and its leader", destination: "twLodge") { _ in },
                Choice(title: "The charcoal-burners’ village", hint: "Smoke, and trouble on the road", destination: "twBurners") { _ in },
                Choice(title: "The Briar Mother", hint: "The talking thicket to the north", destination: "twBriar") { _ in },
                Choice(title: "The white hart’s glade", hint: "Where the hart was last seen", destination: "twGlade", requirement: Need.flag("q_hart", "Kesh knows where the hart walks")) { _ in },
                Choice(title: "Kesh wants to track the hounds", hint: "Her personal quest · Where the Hounds Run", destination: "keshTrail", requirement: Need.all(Need.loyal("Kesh", 0), Need.noneOf(["kesh_den_burned", "kesh_followed"], "Kesh has her answer"))) { $0.mark("kesh_hunt") },
                Choice(title: "Return to the Waymark Stone", hint: "Leave the Thornwood", destination: "waymark") { _ in }
            ]),
        StoryScene(
            id: "twLodge", chapter: "THE THORNWOOD", title: "Kesh of the lodge",
            body: "Kesh is lean and scarred and missing two fingers from her bow hand, and she shoots better than anybody you have ever met. The lodge is hungry. Winter is coming. And there is a white hart in the deep wood, as big as a horse.\n\n“Hart meat would feed the lodge till spring,” she says. “Some of the old ones say it is holy. The old ones are not the ones who are hungry.”",
            ambience: "Antlers clicking on the lodge wall", choices: [
                Choice(title: "Take the hunt", hint: "Begin The White Hart", destination: "twLodge", requirement: Need.noneOf(["q_hart"], "You already took the hunt"), journalEntry: "You agreed to hunt the white hart for Kesh.") { s in s.mark("q_hart") },
                Choice(title: "Ask about the barrows on the Highmoor", hint: "Kesh hunts up there · learn the way", destination: "twLodge", requirement: Need.notFlag("knows_barrows", "You already know the way"), journalEntry: "Kesh showed you the hunter’s path up to the Highmoor barrows.") { s in s.mark("knows_barrows") },
                Choice(title: "Ask Kesh to travel with you", hint: "Needs the hart business settled · Kesh joins · +1 damage and +1 guard", destination: "twLodge", requirement: { s in
                    if s.travelsWith("Kesh") { return "Kesh already travels with you" }
                    return s.has("hart_slain") || s.has("hart_spared") ? nil : "Settle the white hart first"
                }, check: StatCheck(.presence, 5), journalEntry: "Kesh of the Thornwood joined you on the road.") { s in s.recruit("Kesh"); s.bond("Kesh", s.has("hart_slain") ? 2 : 0) },
                Choice(title: "Buy smoked venison", hint: "3 silver for 2 supplies", destination: "twLodge", requirement: Need.silver(3)) { s in s.silver -= 3; s.supplies += 2 },
                Choice(title: "Back to the clearing", hint: "Leave the lodge", destination: "thornwood") { _ in }
            ]),
        StoryScene(
            id: "twGlade", chapter: "THE THORNWOOD", title: "The white hart",
            body: "It is standing in a glade where the briars bend away from it, white as frost, antlers like a crown of bare branches. It sees you. It does not run. Up close it is not quite a deer; its eyes are too knowing and its breath smells of rain.\n\nKesh’s arrow is in your quiver. The lodge is hungry.",
            ambience: "Breath steaming in a silent glade", choices: [
                Choice(title: "Feel for the oath on the hart", hint: "Something bound it to this wood", destination: "oathHart", requirement: Need.all(Need.origin("oathspeaker", "Oathspeaker"), Need.noneOf(["hart_slain", "hart_spared"], "The hart is gone"))) { _ in },
                Choice(title: "Hunt the hart", hint: "Fight it · the lodge eats, the wood remembers", destination: "hartBattle", requirement: Need.noneOf(["hart_slain", "hart_spared"], "The hart is gone"), journalEntry: "You raised your weapon against the white hart.") { _ in },
                Choice(title: "Lower your weapon", hint: "Spare the hart · it leaves a blessing", destination: "twLodge", requirement: Need.noneOf(["hart_slain", "hart_spared"], "The hart is gone"), journalEntry: "You spared the white hart. It touched your brow with its nose and left a single white hair.") { s in s.mark("hart_spared"); s.bond("Kesh", -1); s.acquire("Hart’s blessing"); s.maxHealth += 3; s.heal(3); s.renown += 2; s.gainXP(8) },
                Choice(title: "Back to the clearing", hint: "Leave the glade", destination: "thornwood") { _ in }
            ]),
        StoryScene(id: "hartBattle", chapter: "ENCOUNTER · THE WHITE HART’S GLADE", title: "The white hart", body: "It lowers its crown of antlers. The briars around the glade lean in, as if to watch.", ambience: "Hooves on frozen ground", choices: []),
        StoryScene(
            id: "twBurners", chapter: "THE THORNWOOD", title: "The charcoal-burners",
            body: "The burners live in turf huts around a dozen smoking mounds. Their headwoman shows you the raided storehouse: grain gone, a man beaten half to death. The raiders came out of the wood in old Warden grey. Deserters, she says, starving ones. They will be back tonight.",
            ambience: "Charcoal mounds breathing smoke", choices: [
                Choice(title: "Stand with the burners tonight", hint: "Begin Smoke over the Burners · fight the deserters", destination: "banditBattle", requirement: Need.noneOf(["burners_saved", "burners_fought"], "The burners are safe now"), journalEntry: "You stood with the charcoal-burners against the deserters.") { s in s.mark("q_burners") },
                Choice(title: "Go into the wood and talk to the deserters", hint: "Offer them work instead of a fight", destination: "twDeserters", requirement: Need.noneOf(["burners_saved", "burners_fought"], "The burners are safe now"), journalEntry: "You went looking for the deserters’ camp.") { s in s.mark("q_burners") },
                Choice(title: "Back to the clearing", hint: "Leave the burners", destination: "thornwood") { _ in }
            ]),
        StoryScene(
            id: "twDeserters", chapter: "THE THORNWOOD", title: "The deserters’ camp",
            body: "Seven of them, in ragged grey, around a fire too small for seven. Their sergeant is a boy of twenty with a Warden’s sword he clearly does not know how to use. “We ran when they told us to burn the docks,” he says. “Now we steal bread. That is the whole story.”",
            ambience: "A small fire spitting in the damp", choices: [
                Choice(title: "Your old company’s knots", hint: "Four of them were Cinder Company", destination: "sellDeserters", requirement: Need.all(Need.origin("sellsword", "Sellsword"), Need.noneOf(["deserters_drilled", "deserters_sold"], "You have dealt with them"))) { _ in },
                Choice(title: "Persuade them to work the mounds for their bread", hint: "The burners get guards; the deserters get a home", destination: "twBurners", check: StatCheck(.presence, 5), journalEntry: "You talked the deserters into joining the charcoal-burners.") { s in s.mark("burners_saved"); s.renown += 3; s.gainXP(10) },
                Choice(title: "Send them to the Ash Union in Greywater", hint: "Needs the Union’s favour · they will be taken in", destination: "twBurners", requirement: Need.flag("sided_union", "Requires the Ash Union’s favour"), journalEntry: "You sent the deserters to Marrow Tuck’s Union.") { s in s.mark("burners_saved"); s.renown += 2; s.gainXP(8) },
                Choice(title: "Give them your supplies", hint: "Spend 2 supplies · they stop raiding, for now", destination: "twBurners", requirement: Need.supplies(2), journalEntry: "You fed the deserters and they left the burners alone.") { s in s.supplies -= 2; s.mark("burners_saved"); s.renown += 1; s.gainXP(6) },
                Choice(title: "Draw steel", hint: "End it here", destination: "banditBattle", journalEntry: "You attacked the deserters in their camp.") { _ in }
            ]),
        StoryScene(id: "banditBattle", chapter: "ENCOUNTER · THE THORNWOOD", title: "The deserters", body: "Seven hungry people with swords they were trained to use. Hunger makes them fast. Fear makes them vicious.", ambience: "Steel in the smoke", choices: []),
        StoryScene(
            id: "twBriar", chapter: "THE THORNWOOD", title: "The Briar Mother",
            body: "The briar wall parts into a cave of living thorn, and the voice comes from all of it at once, dry and patient and very old. “Little walker,” it says. “I grow back everything that is cut. Would you like to grow?”\n\nOn a bed of moss lie two gifts: a staff of living briarwood, and a circlet of thorns.",
            ambience: "Thorns whispering against each other", choices: [
                Choice(title: "Trade a memory for the briarwood staff", hint: "Lose 2 resolve · gain a weapon that scales with Wits", destination: "thornwood", requirement: { s in
                    if s.owns("Briarwood staff") { return "You already carry her staff" }
                    return s.resolve >= 2 ? nil : "Need 2 resolve"
                }, journalEntry: "You gave the Briar Mother a memory for her staff.") { s in s.resolve -= 2; s.acquire("Briarwood staff"); s.mark("briar_gift") },
                Choice(title: "Trade a memory for the thorn circlet", hint: "Lose 2 resolve · gain +1 Presence", destination: "thornwood", requirement: { s in
                    if s.owns("Thorn circlet") { return "You already wear her circlet" }
                    return s.resolve >= 2 ? nil : "Need 2 resolve"
                }, journalEntry: "You gave the Briar Mother a memory for her circlet.") { s in s.resolve -= 2; s.acquire("Thorn circlet"); s.mark("briar_gift") },
                Choice(title: "Ask what she knows of the Quiet", hint: "Her roots reach very deep", destination: "thornwood", requirement: Need.notFlag("briar_lore", "She has told you"), check: StatCheck(.wits, 4), journalEntry: "The Briar Mother said the Quiet is a sound that roots cannot hear, and it is getting closer.") { s in s.mark("briar_lore"); s.mark("knows_quiet"); s.gainXP(4) },
                Choice(title: "Back out through the briar", hint: "Leave her", destination: "thornwood") { _ in }
            ])
    ]

    // MARK: Highmoor barrows

    static let barrows: [StoryScene] = [
        StoryScene(
            id: "barrows", chapter: "THE HIGHMOOR BARROWS", title: "The hills that were dug",
            body: "The Highmoor is bare and wind-flattened, and the hills on it are not hills. They are graves, dozens of them, long green mounds with stone doors, older than the empire. The biggest has a door of black iron, and in the last month, people say, someone has been knocking on it from the inside.\n\nA single hut stands at the foot of the great barrow. Its lamp is lit.",
            ambience: "Wind flattening the heather", choices: [
                Choice(title: "The barrow-warden’s hut", hint: "Old Gethin has kept watch here for forty years", destination: "brWarden") { _ in },
                Choice(title: "The great barrow’s iron door", hint: "Go down into the dark", destination: "brEntrance", requirement: Need.flag("q_barrow", "Speak to the warden first")) { _ in },
                Choice(title: "Return to the Waymark Stone", hint: "Leave the Highmoor", destination: "waymark") { _ in }
            ]),
        StoryScene(
            id: "brWarden", chapter: "THE HIGHMOOR BARROWS", title: "Gethin the warden",
            body: "Gethin is very old and very tired and his hands shake around his pipe. “The King-Under-Turf,” he says. “Buried with his army and his crown, before anybody wrote anything down. He woke when the bells stopped. He knocks every night. Three nights ago, the door moved.”\n\nHe sells what the dead do not need: grave-salt, lamp oil, and a lantern that shows writing.",
            ambience: "A pipe crackling", choices: [
                Choice(title: "Promise to deal with the king", hint: "Begin The King-Under-Turf", destination: "brWarden", requirement: Need.notFlag("q_barrow", "You have already promised"), journalEntry: "You promised Gethin you would go down to the King-Under-Turf.") { s in s.mark("q_barrow") },
                Shop.buy("Barrow-warden’s lantern", returnTo: "brWarden"),
                Shop.salves(2, price: 4, returnTo: "brWarden"),
                Choice(title: "Ask about the funeral rites", hint: "Learn how the king was buried", destination: "brWarden", requirement: Need.notFlag("knows_rites", "Gethin has told you the rites"), check: StatCheck(.wits, 4), journalEntry: "Gethin taught you the barrow funeral rite.") { s in s.mark("knows_rites") },
                Choice(title: "Back out onto the moor", hint: "Leave the hut", destination: "barrows") { _ in }
            ]),
        StoryScene(
            id: "brEntrance", chapter: "THE HIGHMOOR BARROWS", title: "The iron door",
            body: "The iron door is warm. Runes run around its frame, worn almost smooth. It is not locked; it is held shut from the other side, and when you lean on it, it opens a hand’s width, and cold air comes out that smells of earth and old metal.",
            ambience: "Cold breath from under the hill", choices: [
                Choice(title: "Read the runes first", hint: "Learn what waits below · gain 2 resolve", destination: "brHall", check: StatCheck(.wits, 5), journalEntry: "The runes said: HERE SLEEPS THE KING. HIS ARMY SLEEPS WITH HIM. DO NOT WAKE THEM WITHOUT A SONG.") { s in s.resolve += 2; s.mark("knows_rites") },
                Choice(title: "Shoulder the door open and go down", hint: "Into the hall of shields", destination: "brHall") { _ in },
                Choice(title: "Back up onto the moor", hint: "Not yet", destination: "barrows") { _ in }
            ]),
        StoryScene(
            id: "brHall", chapter: "THE HIGHMOOR BARROWS", title: "The hall of shields",
            body: "A long hall lined with rotted shields, and at the far end, a dead man in good mail, slumped against the wall, a sack of grave-gold beside him. A grave-robber who got this far. The floor between you and him is laid in stones of two colours, and you can see the slits in the walls.\n\nBeyond the robber, a gate of bones.",
            ambience: "Dust sifting from the roof", choices: [
                Choice(title: "Look closer at the shields", hint: "One row carries a mark you know", destination: "sellShields", requirement: Need.origin("sellsword", "Sellsword")) { _ in },
                Choice(title: "Cross the stones without triggering the slits", hint: "Take the robber’s mail and gold (12 silver)", destination: "brBoneGate", requirement: Need.notFlag("hall_looted", "Nothing left to take"), check: StatCheck(.finesse, 5), journalEntry: "You crossed the hall of shields untouched and took the dead robber’s mail.") { s in s.acquire("Barrow-raider’s mail"); s.silver += 12; s.mark("hall_looted"); s.gainXP(6) },
                Choice(title: "Raise a shield and walk through the darts", hint: "Take the mail and gold · lose 3 health", destination: "brBoneGate", requirement: Need.notFlag("hall_looted", "Nothing left to take"), check: StatCheck(.might, 5), journalEntry: "You walked through the darts under a dead man’s shield.") { s in s.acquire("Barrow-raider’s mail"); s.silver += 12; s.mark("hall_looted"); s.hurt(3); s.gainXP(6) },
                Choice(title: "Edge along the wall to the bone gate", hint: "Leave the robber and his gold", destination: "brBoneGate") { _ in }
            ]),
        StoryScene(
            id: "brBoneGate", chapter: "THE HIGHMOOR BARROWS", title: "The bone gate",
            body: "The gate is built of the king’s honour guard, their bones wired together into a lattice. As you approach, the skulls turn to look at you. One speaks, in a voice like gravel in a bucket: “Who comes to the king?”",
            ambience: "Bones clicking in the dark", choices: [
                Choice(title: "Name yourself the king’s herald", hint: "Command them to open", destination: "brThrone", check: StatCheck(.presence, 6), journalEntry: "The bone gate opened at your command.") { $0.gainXP(6) },
                Choice(title: "Sing the funeral rite", hint: "Needs the rite · they open and sleep", destination: "brThrone", requirement: Need.flag("knows_rites", "Learn the barrow rite from Gethin or the door runes"), journalEntry: "You sang the bone gate to sleep.") { $0.gainXP(6) },
                Choice(title: "Break through the gate", hint: "Fight the honour guard", destination: "wightBattle", journalEntry: "You broke the bone gate and its guard rose.") { _ in },
                Choice(title: "Retreat to the surface", hint: "Back up into the wind", destination: "barrows") { _ in }
            ]),
        StoryScene(id: "wightBattle", chapter: "ENCOUNTER · THE BONE GATE", title: "The honour guard", body: "The gate comes apart and puts itself back together as soldiers. Wired bone, rusted swords, and a patience nothing living has.", ambience: "Bones grinding", choices: []),
        StoryScene(
            id: "brThrone", chapter: "THE HIGHMOOR BARROWS", title: "The King-Under-Turf",
            body: "He sits on a throne of turf and iron, enormous, armoured, crowned, and very much awake. Around him, in the dark, his army stands in rows, waiting for an order they have waited three thousand years to hear.\n\n“The bells are silent,” the king says. “So the dark has come again, as it came in my day. I will march out and drive it back, as I did then. Will you carry my crown before me, living one? Or will you stand in my way?”",
            ambience: "An army breathing that does not breathe", choices: [
                Choice(title: "Listen to the oath in the air", hint: "An oathspeaker can end it, or change it", destination: "oathKing", requirement: Need.origin("oathspeaker", "Oathspeaker")) { _ in },
                Choice(title: "Kneel and take up his crown", hint: "Become herald of the Turf · his dead will follow the beacon", destination: "brAfter", journalEntry: "You knelt to the King-Under-Turf and took his crown.") { s in s.mark("crown_herald"); s.acquire("Crown of the Turf"); s.gainXP(12) },
                Choice(title: "Sing him back to sleep", hint: "Needs the rite · he gives you his burial mail and rests", destination: "brAfter", requirement: Need.flag("knows_rites", "Learn the barrow rite"), check: StatCheck(.wits, 6), journalEntry: "You sang the King-Under-Turf back to sleep. He gave you his mail.") { s in s.mark("barrow_rested"); s.acquire("Barrow-king’s mail"); s.renown += 3; s.gainXP(15) },
                Choice(title: "Stand in his way", hint: "Fight the King-Under-Turf", destination: "barrowKingBattle", journalEntry: "You drew steel on the King-Under-Turf.") { _ in }
            ]),
        StoryScene(id: "barrowKingBattle", chapter: "ENCOUNTER · UNDER THE TURF", title: "The King-Under-Turf", body: "He rises, and keeps rising. His greatsword drags a furrow in the floor. His army does not move. This is between you and him.", ambience: "Iron on stone", choices: []),
        StoryScene(
            id: "brAfter", chapter: "THE HIGHMOOR BARROWS", title: "Back into the wind",
            body: "You climb out of the great barrow into grey daylight. Gethin is waiting at the door with his pipe gone out, and he looks at you for a long time before he says anything.\n\nThe knocking has stopped.",
            ambience: "Wind, and no knocking", choices: [
                Choice(title: "Tell Gethin what happened", hint: "Gain 8 silver from his savings", destination: "barrows", requirement: Need.notFlag("gethin_paid", "Gethin has paid you"), journalEntry: "Gethin paid you everything he had saved.") { s in s.silver += 8; s.mark("gethin_paid") }
            ])
    ]

    // MARK: Iron Hollow

    static let ironHollow: [StoryScene] = [
        StoryScene(
            id: "ironHollow", chapter: "IRON HOLLOW", title: "The town that owes",
            body: "Iron Hollow sits in a valley so deep the sun reaches the bottom for two hours a day. Every house belongs to Corvane Dask. So does every pit, every cart, every pick, and, by the terms of their debt papers, most of the people.\n\nThe pit-head bell has not rung since the Quiet. Dask replaced it with a steam whistle. It screams at shift-change, and the miners flinch every time.",
            ambience: "A steam whistle and falling slag", choices: [
                Choice(title: "The miners’ hall", hint: "Abel Rook is organising something", destination: "ihMiners") { _ in },
                Choice(title: "Dask’s house on the hill", hint: "The only house with glass windows", destination: "ihLord") { _ in },
                Choice(title: "The Dask foundry", hint: "Heavy steel, heavy prices", destination: "ihForge") { _ in },
                Choice(title: "The deep shaft", hint: "Where the Slag Engine works · twelve miners are trapped below", destination: "ihDeep", requirement: Need.flag("q_strike", "Talk to the miners or to Dask first")) { _ in },
                Choice(title: "Return to the Waymark Stone", hint: "Leave Iron Hollow", destination: "waymark") { _ in }
            ]),
        StoryScene(
            id: "ihMiners", chapter: "IRON HOLLOW", title: "Abel Rook",
            body: "Abel Rook is short and broad and coughs black. Twelve men are trapped in the deep shaft behind a fall, he says, and Dask will not dig them out, because the Slag Engine is down there, his iron automaton, and it is worth more than they are.\n\n“We down tools at dawn,” Rook says. “All of us. Unless someone gets those twelve out first, Dask will break us one at a time.”",
            ambience: "Coughing in a cold hall", choices: [
                Choice(title: "Offer to witness an oath", hint: "Rook’s men do not trust each other", destination: "oathCompact", requirement: Need.all(Need.origin("oathspeaker", "Oathspeaker"), Need.notFlag("miners_compact", "The compact is sworn"))) { _ in },
                Choice(title: "Promise to get the twelve out", hint: "Begin The Hollow Strike · go down the deep shaft", destination: "ironHollow", requirement: Need.noneOf(["q_strike"], "You have already promised"), journalEntry: "You promised Abel Rook you would bring up the twelve.") { s in s.mark("q_strike") },
                Choice(title: "Rally the whole town to strike tonight", hint: "Needs the twelve rescued · end Dask’s hold", destination: "ihUprising", requirement: { s in
                    if s.has("miners_free") || s.has("sided_dask") { return "The strike is settled" }
                    return s.has("twelve_saved") ? nil : "Rescue the trapped miners first"
                }, check: StatCheck(.presence, 5), journalEntry: "You stood on a cart in the square and called Iron Hollow out on strike.") { _ in },
                Choice(title: "Back to the square", hint: "Leave the hall", destination: "ironHollow") { _ in }
            ]),
        StoryScene(
            id: "ihLord", chapter: "IRON HOLLOW", title: "Corvane Dask",
            body: "Dask is thin and polite and serves you tea in a cup so fine you can see the light through it. “The miners are planning to strike,” he says. “I would like to know the names of the men organising it. I pay well. I also remember people who do not help me.”",
            ambience: "A clock ticking in a quiet room", choices: [
                Choice(title: "Read the contract he has drawn up", hint: "He has written your name in", destination: "sellDask", requirement: Need.all(Need.origin("sellsword", "Sellsword"), Need.noneOf(["dask_crossed", "dask_contract", "dask_refused"], "You have answered Dask"))) { _ in },
                Choice(title: "Sell him Abel Rook’s name", hint: "Gain 20 silver and Dask’s favour · the strike is broken", destination: "ironHollow", requirement: Need.noneOf(["miners_free", "sided_dask"], "The strike is settled"), journalEntry: "You sold Corvane Dask the name of Abel Rook.") { s in s.silver += 20; s.mark("sided_dask"); s.mark("q_strike"); s.renown = max(0, s.renown - 3); s.inventory.append("Dask’s writ") },
                Choice(title: "Tell him the strike is coming and he will lose", hint: "Gain 1 resolve", destination: "ironHollow", requirement: Need.notFlag("dask_warned", "He has heard you")) { s in s.resolve += 1; s.mark("dask_warned"); s.mark("q_strike") },
                Choice(title: "Leave his tea untouched", hint: "Back to the square", destination: "ironHollow") { _ in }
            ]),
        StoryScene(
            id: "ihForge", chapter: "IRON HOLLOW", title: "The Dask foundry",
            body: "The foundry makes the best heavy iron on the coast and sells it to anybody who can pay, Dask’s enemies included. The foreman does not look up from the pour.",
            ambience: "Molten iron hissing", choices: [
                Choice(title: "Look at the ledger chained to the desk", hint: "The padlock is a cheap one", destination: "cutDebtBook", requirement: Need.all(Need.origin("cutpurse", "Cutpurse"), Need.noneOf(["debts_burned", "debts_sold"], "The book is gone"))) { _ in },
                Shop.buy("Miner’s maul", returnTo: "ihForge"),
                Shop.buy("Deep-forged plate", returnTo: "ihForge"),
                Shop.supplies(2, price: 3, returnTo: "ihForge"),
                Choice(title: "Back to the square", hint: "Leave the foundry", destination: "ironHollow") { _ in }
            ]),
        StoryScene(
            id: "ihDeep", chapter: "IRON HOLLOW", title: "The deep shaft",
            body: "Four hundred feet down, past the fall, you hear the twelve tapping on the rock. Between you and them, the Slag Engine is still working, as it was told to: a hunched iron thing twice your height, fists like anvils, clearing rubble in the dark, and killing anything that gets in its way.",
            ambience: "Iron fists on rock", choices: [
                Choice(title: "Fight the Slag Engine", hint: "Break it and free the twelve", destination: "slagBattle", requirement: Need.notFlag("twelve_saved", "The twelve are safe"), journalEntry: "You fought the Slag Engine in the deep shaft.") { _ in },
                Choice(title: "Shut it down by the boiler valve", hint: "Find the valve in the dark · free the twelve", destination: "ironHollow", requirement: Need.notFlag("twelve_saved", "The twelve are safe"), check: StatCheck(.wits, 6), journalEntry: "You shut the Slag Engine down and dug out the twelve.") { s in s.mark("twelve_saved"); s.renown += 3; s.gainXP(12) },
                Choice(title: "Climb back up", hint: "Not yet", destination: "ironHollow") { _ in }
            ]),
        StoryScene(id: "slagBattle", chapter: "ENCOUNTER · THE DEEP SHAFT", title: "The Slag Engine", body: "It turns toward you with a sound like a mountain shrugging. Steam jets from its joints. Behind it, twelve men stop tapping.", ambience: "Steam and grinding gears", choices: []),
        StoryScene(
            id: "ihUprising", chapter: "IRON HOLLOW", title: "The whistle stops",
            body: "At dawn nobody goes down. The whole town stands in the square, the rescued twelve at the front, and when Dask’s whistle screams for shift-change, a hundred miners turn their backs on it at once.\n\nBy noon Dask has signed. By evening the debt papers are burning in the square, and Abel Rook is pressing his own pick into your hands.",
            ambience: "A hundred people cheering in a deep valley", choices: [
                Choice(title: "Take Rook’s pick", hint: "Weapon · power 5 · Iron Hollow is free", destination: "ironHollow", journalEntry: "Iron Hollow went free. Abel Rook gave you his pick.") { s in s.mark("miners_free"); s.acquire("Rook’s pick"); s.renown += 4; s.gainXP(12) }
            ])
    ]

    // MARK: Abbey of the Undertow

    static let abbey: [StoryScene] = [
        StoryScene(
            id: "abbey", chapter: "THE ABBEY OF THE UNDERTOW", title: "Half the abbey is under the sea",
            body: "The abbey stands on a rock off the coast, reached by a causeway that floods twice a day. The sea took its lower half in a single night during the Quiet: the crypts, the lower nave, the abbess, and her book.\n\nFour sisters remain. They ring no bells. Instead they sing, at every hour, very softly, and on still nights something under the water sings back.",
            ambience: "Waves on the causeway", choices: [
                Choice(title: "The cloister", hint: "Sister Maud and the surviving sisters", destination: "abCloister") { _ in },
                Choice(title: "The dry archive", hint: "Books in the old hand that the sisters cannot read", destination: "scholarArchive", requirement: Need.all(Need.origin("scholar", "Hedge-scholar"), Need.notFlag("archive_read", "You have read what is there"))) { $0.mark("archive_read") },
                Choice(title: "The flooded nave", hint: "The way down to the crypt · something sings there", destination: "abNave", requirement: Need.flag("q_psalter", "Speak to Sister Maud first")) { _ in },
                Choice(title: "Return to the Waymark Stone", hint: "Cross the causeway before the tide", destination: "waymark") { _ in }
            ]),
        StoryScene(
            id: "abCloister", chapter: "THE ABBEY OF THE UNDERTOW", title: "Sister Maud",
            body: "Maud is the youngest sister and the one in charge, because the others are too old to argue. The abbess kept a psalter, she tells you, a book with the name of every person born on this coast in three hundred years. It went down with her into the crypt.\n\n“It is the only record,” Maud says. “Without it, when we are gone, nobody will remember any of them.”",
            ambience: "Soft singing from the chapel", choices: [
                Choice(title: "Promise to bring up the psalter", hint: "Begin The Abbess’s Psalter", destination: "abCloister", requirement: Need.notFlag("q_psalter", "You have already promised"), journalEntry: "You promised Sister Maud the abbess’s psalter.") { s in s.mark("q_psalter") },
                Shop.buy("Undertow mail", returnTo: "abCloister"),
                Shop.salves(2, price: 3, returnTo: "abCloister"),
                Choice(title: "Hand Maud the psalter", hint: "Needs the psalter · gain the abbess’s rosary", destination: "abCloister", requirement: { s in
                    if s.has("psalter_kept") { return "You already gave it" }
                    return s.inventory.contains("Undertow psalter") ? nil : "Bring the psalter up from the crypt"
                }, journalEntry: "You gave the abbess’s psalter to Sister Maud.") { s in s.removeItem("Undertow psalter"); s.mark("psalter_kept"); s.acquire("Abbess’s rosary"); s.renown += 3; s.gainXP(10) },
                Choice(title: "Back to the abbey steps", hint: "Leave the cloister", destination: "abbey") { _ in }
            ]),
        StoryScene(
            id: "abNave", chapter: "THE ABBEY OF THE UNDERTOW", title: "The drowned choir",
            body: "The lower nave is flooded to the waist. In the green light from the windows, the drowned sisters stand in their choir stalls, robes floating, mouths open, singing a note so low you feel it in your knees. They turn as one when you wade in.",
            ambience: "A note held underwater", choices: [
                Choice(title: "Sing the choir’s note back to them", hint: "Needs the choir’s note from the chapel · they part and let you pass", destination: "abCrypt", requirement: Need.item("Choir’s note"), journalEntry: "You sang the drowned choir the note from the silent chapel. They let you pass.") { $0.gainXP(8) },
                Choice(title: "Join their antiphon", hint: "Answer the hymn in its proper place", destination: "abCrypt", check: StatCheck(.wits, 6), journalEntry: "You sang the drowned choir’s antiphon. They let you pass.") { $0.gainXP(8) },
                Choice(title: "Cut your way through", hint: "Fight the drowned choir", destination: "choirBattle", journalEntry: "You fought the drowned choir in the flooded nave.") { _ in },
                Choice(title: "Wade back out", hint: "Not yet", destination: "abbey") { _ in }
            ]),
        StoryScene(id: "choirBattle", chapter: "ENCOUNTER · THE FLOODED NAVE", title: "The drowned choir", body: "They come out of their stalls still singing. The note rises until the water shivers.", ambience: "A hymn turned into a scream", choices: []),
        StoryScene(
            id: "abCrypt", chapter: "THE ABBEY OF THE UNDERTOW", title: "The abbess",
            body: "In the crypt, under the sea, there is air, impossibly, and a light, and the abbess Ilse sitting at her desk with the psalter open in front of her. She is dead. She knows it. She holds a trident across her knees and looks at you with great kindness.\n\n“I took it down with me on purpose,” she says. “Every name in here is a name the Quiet can call. The night it came, I heard it reading. Burn it, and they are safe. Give it to Maud, and they are remembered. I could never decide.”",
            ambience: "A pen scratching, very slowly", choices: [
                Choice(title: "Burn the psalter", hint: "The names are safe forever · Maud will not forgive you", destination: "abbey", journalEntry: "You burned the abbess’s psalter in her own lamp.") { s in s.mark("psalter_burned"); s.resolve += 3; s.acquire("Undertow trident"); s.gainXP(12) },
                Choice(title: "Carry the psalter up for Maud", hint: "Take the book to the cloister", destination: "abbey", journalEntry: "You took the abbess’s psalter up into the light.") { s in s.inventory.append("Undertow psalter"); s.acquire("Undertow trident"); s.gainXP(8) },
                Choice(title: "Keep the psalter for yourself", hint: "Every name on the coast · it may matter at the beacon", destination: "abbey", journalEntry: "You kept the abbess’s psalter.") { s in s.inventory.append("Undertow psalter"); s.mark("psalter_taken"); s.acquire("Undertow trident"); s.gainXP(8) }
            ])
    ]

    // MARK: World encounters

    static let worldEncounters: [Encounter] = [
        Encounter(id: "revenantBattle", name: "The drowned priest", subtitle: "A bog revenant with a mace of black iron", health: 16, defense: 2, moves: [
            EnemyMove(name: "Mace swing", telegraph: "The mace comes up, slow and certain.", damage: 5, kind: .strike),
            EnemyMove(name: "Marsh breath", telegraph: "It opens its mouth and marsh water pours out.", damage: 4, kind: .drain),
            EnemyMove(name: "Altar blow", telegraph: "It raises the mace in both hands over its head.", damage: 9, kind: .heavy)
        ], rewardSilver: 5, rewardItem: "Bog-iron mace", rewardXP: 12, victoryDestination: "mirefen", escapeDestination: "mirefen", victoryFlag: "revenant_slain"),
        Encounter(id: "eelwifeBattle", name: "The Eel-Wife", subtitle: "An old woman’s face on a body as long as a boat", health: 24, defense: 2, moves: [
            EnemyMove(name: "Coil", telegraph: "Her body loops around the bell tower, tightening.", damage: 5, kind: .strike),
            EnemyMove(name: "Sink", telegraph: "She sinks out of sight. The water goes flat.", damage: 0, kind: .guarded),
            EnemyMove(name: "Drag under", telegraph: "The water bulges under your feet.", damage: 10, kind: .heavy),
            EnemyMove(name: "Lullaby", telegraph: "She starts to sing, very softly.", damage: 4, kind: .drain)
        ], rewardSilver: 0, rewardItem: "Eel-Wife’s pearl", rewardXP: 18, victoryDestination: "mfAfter", escapeDestination: "mirefen", victoryFlag: "eelwife_slain"),
        Encounter(id: "reaverBattle", name: "Saltglass reavers", subtitle: "A dozen raiders with hooked swords", health: 20, defense: 2, moves: [
            EnemyMove(name: "Hooked swords", telegraph: "They spread out, swords low, to pull you down.", damage: 5, kind: .strike),
            EnemyMove(name: "Glass dust", telegraph: "One of them scoops up a handful of glass dust.", damage: 3, kind: .drain),
            EnemyMove(name: "Rush", telegraph: "Their chief shouts, and all of them charge at once.", damage: 9, kind: .heavy)
        ], rewardSilver: 8, rewardItem: nil, rewardXP: 16, victoryDestination: "dnWells", escapeDestination: "dunes", victoryFlag: "caravan_done"),
        Encounter(id: "hartBattle", name: "The white hart", subtitle: "Something holy that does not want to die", health: 22, defense: 3, moves: [
            EnemyMove(name: "Antler sweep", telegraph: "It lowers its crown of antlers.", damage: 5, kind: .strike),
            EnemyMove(name: "Vanish", telegraph: "It steps behind a tree and is gone.", damage: 0, kind: .guarded),
            EnemyMove(name: "Trample", telegraph: "It rears up, hooves high.", damage: 9, kind: .heavy)
        ], rewardSilver: 10, rewardItem: "Hart-horn spear", rewardXP: 16, victoryDestination: "twLodge", escapeDestination: "thornwood", victoryFlag: "hart_slain"),
        Encounter(id: "banditBattle", name: "Starving deserters", subtitle: "Seven ex-Wardens with nothing left to lose", health: 18, defense: 2, moves: [
            EnemyMove(name: "Shield wall", telegraph: "They lock shields the way they were trained.", damage: 0, kind: .guarded),
            EnemyMove(name: "Spear thrust", telegraph: "The front rank sets spears.", damage: 5, kind: .strike),
            EnemyMove(name: "Desperate charge", telegraph: "The boy sergeant screams and they all come at you.", damage: 8, kind: .heavy)
        ], rewardSilver: 6, rewardItem: nil, rewardXP: 14, victoryDestination: "twBurners", escapeDestination: "thornwood", victoryFlag: "burners_fought"),
        Encounter(id: "wightBattle", name: "The honour guard", subtitle: "Wired bone and three thousand years of patience", health: 20, defense: 3, moves: [
            EnemyMove(name: "Rusted blades", telegraph: "A dozen rusted swords rise together.", damage: 5, kind: .strike),
            EnemyMove(name: "Grave cold", telegraph: "The air goes cold enough to hurt.", damage: 4, kind: .drain),
            EnemyMove(name: "Reform", telegraph: "The broken bones crawl back together.", damage: 0, kind: .guarded)
        ], rewardSilver: 8, rewardItem: nil, rewardXP: 15, victoryDestination: "brThrone", escapeDestination: "barrows"),
        Encounter(id: "barrowKingBattle", name: "The King-Under-Turf", subtitle: "Crowned, armoured, and older than writing", health: 34, defense: 4, moves: [
            EnemyMove(name: "Greatsword", telegraph: "The greatsword drags a furrow toward you.", damage: 7, kind: .strike),
            EnemyMove(name: "Royal command", telegraph: "He speaks a word and your knees try to bend.", damage: 5, kind: .drain),
            EnemyMove(name: "Iron guard", telegraph: "He sets the greatsword point-down before him.", damage: 0, kind: .guarded),
            EnemyMove(name: "Kingsfall", telegraph: "He lifts the greatsword high in both hands.", damage: 13, kind: .heavy)
        ], rewardSilver: 30, rewardItem: "Grave-iron greatsword", rewardXP: 30, victoryDestination: "brAfter", escapeDestination: "barrows", victoryFlag: "barrow_slain"),
        Encounter(id: "slagBattle", name: "The Slag Engine", subtitle: "An iron automaton with fists like anvils", health: 28, defense: 4, moves: [
            EnemyMove(name: "Iron fist", telegraph: "A fist swings back, gears whining.", damage: 6, kind: .strike),
            EnemyMove(name: "Vent steam", telegraph: "Its joints hiss. Pressure is building.", damage: 0, kind: .guarded),
            EnemyMove(name: "Boiler burst", telegraph: "Every valve on it opens at once.", damage: 12, kind: .heavy)
        ], rewardSilver: 10, rewardItem: "Slag-iron gauntlets", rewardXP: 22, victoryDestination: "ironHollow", escapeDestination: "ironHollow", victoryFlag: "twelve_saved"),
        Encounter(id: "choirBattle", name: "The drowned choir", subtitle: "Dead sisters still singing", health: 20, defense: 2, moves: [
            EnemyMove(name: "Hymn", telegraph: "The note rises. The water shivers.", damage: 4, kind: .drain),
            EnemyMove(name: "Grasping hands", telegraph: "Pale hands reach for you through the water.", damage: 5, kind: .strike),
            EnemyMove(name: "Crescendo", telegraph: "Every mouth opens wide at once.", damage: 10, kind: .heavy)
        ], rewardSilver: 4, rewardItem: nil, rewardXP: 15, victoryDestination: "abCrypt", escapeDestination: "abbey")
    ]
}
