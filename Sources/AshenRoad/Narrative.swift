import Foundation

// Deaths, companion quests, origin-only scenes, Act II, and the reaction lines
// that make earlier choices show up later in the story.

extension Story {

    // MARK: Deaths
    // A death scene has the chapter "DEATH" and no choices. The journey screen offers Try again and Rewind.

    static let deaths: [StoryScene] = [
        StoryScene(id: "deathFord", chapter: "DEATH", title: "The Vey takes its toll",
                   body: "The water reaches your chest, then your chin. The current pulls your feet out from under you, and the bell in your pack pulls you down. The last thing you see is the courier’s satchel turning slowly beside you, as if it has been waiting for company.",
                   ambience: "Brown water closing", choices: []),
        StoryScene(id: "deathBridge", chapter: "DEATH", title: "Four legs or two",
                   body: "You run the beam. The sentry does exactly what Emberwick pays him to do. The bolt takes you under the collarbone and the Vey takes the rest. He watches the river for a while afterwards, to be sure, then goes back to his pipe.",
                   ambience: "A crossbow being rewound", choices: []),
        StoryScene(id: "deathDen", chapter: "DEATH", title: "Too heavy to carry",
                   body: "The town bell is heavier than it looks. It grinds against the stones as you drag it, and three grey heads come up off the pile at once. Hounds do not bark. You learn that they do not growl, either. Wren is already running.",
                   ambience: "Bronze scraping on stone", choices: []),
        StoryScene(id: "deathCliff", chapter: "DEATH", title: "Cape Sorrow",
                   body: "Halfway up, the wind changes. Your fingers are on wet rock and then they are not. The Teeth come up to meet you very fast. Ships have broken on them for three hundred years. Most of them, at least, were trying to avoid it.",
                   ambience: "Wind and then nothing", choices: []),
        StoryScene(id: "deathHanged", chapter: "DEATH", title: "Hanged at the harbour mouth",
                   body: "The Wardens catch you before you reach the stairs. Warden-Captain Sand does not raise her voice. Theft of tithe oil is theft from the faithful, she says, and the faithful are owed a lesson. They hang you at dawn, where the fishing boats will see.",
                   ambience: "A rope creaking in the wind", choices: []),
        StoryScene(id: "deathTeeth", chapter: "DEATH", title: "What lies under the Teeth",
                   body: "You wade out across the bared reef to see it with your own eyes. You see it. It is not a fish and not a whale and not a word you know. It sees you as well. The tide comes back in all at once, and the coast never finds you.",
                   ambience: "The sea returning", choices: []),
        StoryScene(id: "deathSand", chapter: "DEATH", title: "Grey justice",
                   body: "You draw on a Warden-Captain inside her own hall. Forty lamps, forty Wardens. Corwin shouts your name once. Sand’s sword is very old and very sharp, and she has done this before.",
                   ambience: "A hundred lamps hissing", choices: [])
    ]

    // MARK: Companion quests

    static let companionQuests: [StoryScene] = [
        // Corwin Hale: Grey Debts
        StoryScene(
            id: "corwinSand", chapter: "GREYWATER · GREY DEBTS", title: "Corwin and the Captain",
            body: "Sand looks up from her ledgers and sees Corwin, and for a moment she is only tired. “Hale,” she says. “You came back.”\n\n“You ordered the Union warehouse burned with nine people inside,” Corwin says, loud enough for the clerks. “I refused. You cut my badges off for it. I want it said out loud, in this hall, and then I want satisfaction.”\n\nForty lamps hiss overhead. Every Warden in the room has a hand near a hilt.",
            ambience: "Lamps hissing in a held breath", choices: [
                Choice(title: "Second him in the duel", hint: "If Corwin falls, you fight Sand yourself", destination: "sandBattle", journalEntry: "You stood second to Corwin Hale against Warden-Captain Sand.") { s in s.bond("Corwin", 2) },
                Choice(title: "Lay the Union’s fire records on her desk", hint: "Proof she gave the order · needs Ash Union standing 2 or Sand’s ledger", destination: "greywater", requirement: { s in
                    if s.inventory.contains("Tithe ledger") || s.rep(.union) >= 2 { return nil }
                    return "Need Ash Union standing 2 or Sand’s tithe ledger"
                }, journalEntry: "You read the fire order aloud in the Tithe Hall. Sand was stripped of her captaincy that week.") { s in
                    s.mark("corwin_vindicated"); s.bond("Corwin", 3); s.shiftRep(.wardens, -2); s.renown += 3
                },
                Choice(title: "Talk him out of it", hint: "Corwin lives; he will not thank you", destination: "greywater", check: StatCheck(.presence, 5), journalEntry: "You talked Corwin Hale out of his duel.") { s in s.mark("corwin_stood_down"); s.bond("Corwin", -1) },
                Choice(title: "Draw on Sand yourself", hint: "End it now", destination: "deathSand") { _ in }
            ]),
        StoryScene(id: "sandBattle", chapter: "ENCOUNTER · THE TITHE HALL", title: "Oriel Sand",
                   body: "Corwin takes a cut across the ribs in the first exchange and goes down on one knee. Sand steps back and raises her sword to you. “Well?” she says.",
                   ambience: "Boots on a polished floor", choices: []),
        StoryScene(
            id: "corwinAfter", chapter: "GREYWATER · GREY DEBTS", title: "First blood",
            body: "Sand looks at the blood on her sleeve for a long time. Then she says, to the whole hall, “The order was mine.” She sheathes her sword and walks out, and nobody stops her.\n\nCorwin is grinning through the pain. “I have waited three years to hear that,” he says. “I owe you more than silver.”",
            ambience: "A door closing", choices: [
                Choice(title: "Help Corwin to the tavern", hint: "Back to the streets", destination: "greywater", journalEntry: "Sand admitted the fire order in front of her own Wardens.") { s in s.mark("corwin_duel_won"); s.bond("Corwin", 2) }
            ]),

        // Kesh: Where the Hounds Run
        StoryScene(
            id: "keshTrail", chapter: "THE THORNWOOD · WHERE THE HOUNDS RUN", title: "Kesh’s trail",
            body: "Kesh has been reading hound tracks since you met. They all run the same way, she says: west out of the flats at dusk, east back toward the sea before dawn. “Animals do not do that. Animals that live on land do not do that.”\n\nShe has found a den in a gully near the Thornwood edge. There are pups in it. Past the den, the trail keeps going toward the coast.",
            ambience: "A bowstring being waxed", choices: [
                Choice(title: "Burn the den, pups and all", hint: "Fewer hounds on the flats · Kesh approves", destination: "thornwood", journalEntry: "You and Kesh burned a hound den with the pups inside.") { s in
                    s.mark("kesh_den_burned"); s.bond("Kesh", 2); s.nightsCount = max(0, s.nights - 6)
                },
                Choice(title: "Follow the trail to its end", hint: "Two days of tracking toward the sea", destination: "keshShore") { s in s.bond("Kesh", 1); s.passNight(); s.passNight() },
                Choice(title: "Tell Kesh it is not your fight", hint: "She will remember", destination: "thornwood") { s in s.bond("Kesh", -2) }
            ]),
        StoryScene(
            id: "keshShore", chapter: "THE THORNWOOD · WHERE THE HOUNDS RUN", title: "Where the tracks end",
            body: "The trail ends on a shingle beach facing the Teeth. The tracks go down to the waterline and into the sea. They do not come back out.\n\nAt dawn you watch a hound wade up out of the surf, shake itself, and trot inland, embers relighting in its coat one by one. Kesh lowers her bow. “They are not from the flats,” she says. “They are from out there. They belong to whatever is under the reef.”",
            ambience: "Surf on shingle", choices: [
                Choice(title: "Walk back to the Waymark Stone", hint: "You know where the hounds come from now", destination: "waymark", journalEntry: "The hounds come out of the sea at the Teeth. They belong to the sleeper.") { s in s.mark("kesh_followed"); s.mark("knows_quiet"); s.bond("Kesh", 1) }
            ]),

        // Nessa: The Apprentice's Question
        StoryScene(
            id: "nessaAnswer", chapter: "CHAPTER IV · THE LAMP ROOM", title: "The apprentice’s question",
            body: "Nessa steps past you before you can stop her. “Why did you send me away?”\n\nFor a long time Ysolde does not answer. Then the bell-tongues on her coat stop clinking, because she has stopped shaking. “Because your father died on the Teeth on a festival night,” she says, “and I worked out why. I could not tell you that the bells you loved had killed him. I could not let you watch me do this.”\n\nNessa takes her hand. Ysolde lets her.",
            ambience: "Two people breathing", choices: [
                Choice(title: "Let them have a moment, then go in", hint: "Ysolde lets the Quiet go", destination: "flame", journalEntry: "Nessa asked her question, and Ysolde answered it. Then she let the Quiet go.") { s in
                    s.mark("nessa_answered"); s.mark("bellwright_ally"); s.bond("Nessa", 2); s.gainXP(12)
                }
            ])
    ]

    // MARK: Origin-only scenes

    static let originScenes: [StoryScene] = [
        StoryScene(
            id: "sellCaptain", chapter: "GREYWATER · THE CINDER COMPANY", title: "Captain Rusk Varro",
            body: "Your old captain is drinking with three Warden officers at the best table in the Drowned Lantern. Rusk Varro has gone grey since you walked out, and fat on Warden contracts. He sees you, and his smile does not reach anywhere near his eyes.\n\n“The deserter,” he says to the Wardens. “Owes me a season’s service, by my count.”\n\n“You owe me a season’s pay,” you say. The officers find this very funny.",
            ambience: "A tavern going quiet", choices: [
                Choice(title: "Take your pay off him in front of his patrons", hint: "Gain 15 silver · the Cinder Company will not forget", destination: "tavern", check: StatCheck(.might, 5), journalEntry: "You took your back pay out of Rusk Varro’s purse in front of the Wardens.") { s in s.silver += 15; s.mark("varro_shamed") },
                Choice(title: "Sign back on for one job", hint: "The Cinder Company will come when Cape Sorrow needs them", destination: "tavern", journalEntry: "You signed back on with the Cinder Company for one job, to be named later.") { s in s.renown += 2; s.mark("company_rejoined") },
                Choice(title: "Walk away again", hint: "Gain 2 resolve", destination: "tavern") { $0.resolve += 2 }
            ]),
        StoryScene(
            id: "cutFence", chapter: "GREYWATER · THE UNDER-DOCKS", title: "Mother Lisk",
            body: "Mother Lisk’s fence boat is still tied up under the fish market, still smelling of tar and stolen perfume. She taught you to work a crowd when you were eight. She is not pleased to see you, but she is not surprised.\n\n“Wardens have your old face on a notice,” she says. “Lucky you got older. What do you need?”",
            ambience: "Bilge water slapping", choices: [
                Choice(title: "Buy a forged Warden’s seal", hint: "Spend 12 silver · good enough for Hollin, and for the lamp room", destination: "docks", requirement: Need.all(Need.silver(12), Need.notFlag("lisk_seal", "Lisk only had one")), journalEntry: "Mother Lisk sold you a forged Warden’s seal.") { s in s.silver -= 12; s.inventory.append("Warden’s seal"); s.mark("lisk_seal") },
                Choice(title: "Lift Sand’s tithe ledger from the Tithe Hall", hint: "Lisk knows the clerk’s habits · proof of every crooked order", destination: "docks", requirement: Need.notFlag("ledger_taken", "You already have it"), check: StatCheck(.finesse, 6), journalEntry: "You lifted Warden-Captain Sand’s private tithe ledger.") { s in s.inventory.append("Tithe ledger"); s.mark("ledger_taken"); s.shiftRep(.union, 1) },
                Choice(title: "Pay her for old times", hint: "Spend 3 silver · gain 2 renown", destination: "docks", requirement: Need.silver(3)) { s in s.silver -= 3; s.renown += 2 }
            ]),
        StoryScene(
            id: "scholarArchive", chapter: "THE ABBEY OF THE UNDERTOW", title: "The dry archive",
            body: "Above the flood line, the abbey keeps a room of books nobody has opened since the last abbess died. You know how to read the old hand. Most of the sisters do not.\n\nThe oldest ledger describes a winter three hundred years ago: the bells silenced, hounds on the land, and the sisters rowing out to the Teeth to sing one note over the water until the sea went flat. The note is written in the margin, in a notation only bell-founders still use.",
            ambience: "Pages that crack when turned", choices: [
                Choice(title: "Copy the note and the account", hint: "Learn what Ysolde learned · gain 2 resolve", destination: "abbey", journalEntry: "The abbey’s oldest ledger held the sleeping note, and an account of the last waking.") { s in s.resolve += 2; s.mark("knows_lullaby"); s.mark("knows_quiet"); s.shiftRep(.abbey, 1) },
                Choice(title: "Read the account aloud to the sisters", hint: "Gain 3 abbey standing", destination: "abbey", journalEntry: "You read the sisters their own history, and they wept.") { s in s.shiftRep(.abbey, 3); s.mark("knows_quiet") }
            ]),
        StoryScene(
            id: "oathFishers", chapter: "CHAPTER III · CAPE SORROW", title: "The fishers’ oath",
            body: "The fishers of the stilt village have a boat oath older than any temple: you swear on salt and a knotted line to bring the boats home, or go out after them. Nobody has sworn it since the Quiet. Everyone who might have is waiting on the boats themselves.\n\nYou were a temple’s oathspeaker. You know what an oath weighs.",
            ambience: "Salt hissing on a lamp", choices: [
                Choice(title: "Swear to bring the boats home", hint: "The coast’s boats will answer you · gain crew standing", destination: "reedVillage", journalEntry: "You swore the fishers’ oath on salt and a knotted line.") { s in s.mark("fishers_sworn"); s.shiftRep(.crew, 2); s.renown += 2 },
                Choice(title: "Bless the village instead", hint: "Gain 2 resolve", destination: "reedVillage") { $0.resolve += 2 }
            ]),

        // Sellsword
        StoryScene(
            id: "sellDeserters", chapter: "THE THORNWOOD · SELLSWORD", title: "Company knots",
            body: "Four of the seven deserters wear the Cinder Company’s red knot on their sword belts, under the Warden grey. They were sold to the Wardens the season after you left. They recognise your knot too, and the boy sergeant sees them straighten.\n\n“You were company,” one says. “Tell him how a line is held. He will not listen to us.”",
            ambience: "A small fire spitting in the damp", choices: [
                Choice(title: "Drill them into a proper line", hint: "Seven spears who will answer when you call", destination: "twDeserters", check: StatCheck(.might, 5), journalEntry: "You drilled the Thornwood deserters into a company line.") { s in s.mark("deserters_drilled"); s.renown += 2; s.gainXP(6) },
                Choice(title: "Turn them in to the Wardens", hint: "Gain 12 silver and Warden standing · they will hang", destination: "twDeserters", journalEntry: "You sold seven deserters to the Wardens.") { s in s.silver += 12; s.shiftRep(.wardens, 2); s.mark("deserters_sold"); s.renown = max(0, s.renown - 2) },
                Choice(title: "Share your rations and move on", hint: "Spend 1 supply · gain 2 resolve", destination: "twDeserters", requirement: Need.supplies(1)) { s in s.spendSupplies(1); s.resolve += 2 }
            ]),
        StoryScene(
            id: "sellPit", chapter: "GREYWATER · SELLSWORD", title: "Fighting under a name",
            body: "The pit-boss, a one-eyed woman called Ferro, knows a company fighter by the way you stand. Company names draw bets, she says. Fight under the Cinder Company’s name and the dockers will empty their pockets on you.\n\nOr fight the way the company taught you to win wars, which is to teach everyone else.",
            ambience: "A crowd counting silver", choices: [
                Choice(title: "Throw a bout for the bookmakers", hint: "Gain 20 silver · lose 2 renown", destination: "pit", journalEntry: "You lay down in the third exchange, and Ferro paid you well for it.") { s in s.silver += 20; s.renown = max(0, s.renown - 2); s.mark("pit_thrown") },
                Choice(title: "Teach the dockers the shield-wall", hint: "Gain Ash Union standing · they will hold a line for you", destination: "pit", check: StatCheck(.presence, 5), journalEntry: "You taught the Greywater dockers to lock shields.") { s in s.shiftRep(.union, 2); s.mark("pit_drilled") },
                Choice(title: "Decline", hint: "Back to the sand", destination: "pit") { $0.resolve += 1 }
            ]),
        StoryScene(
            id: "sellDask", chapter: "IRON HOLLOW · SELLSWORD", title: "A contract on the table",
            body: "Dask slides a contract across the tea tray. He knows a sellsword when he sees one, he says, and he pays sellswords better than he pays miners. Thirty silver to stand at the shaft head on the morning of the strike and break the first man who downs tools.\n\nThe ink is already dry. He has written your name in himself.",
            ambience: "A clock ticking in a quiet room", choices: [
                Choice(title: "Sign it, take the silver, warn Rook", hint: "Gain 30 silver · Dask will learn who crossed him", destination: "ihLord", check: StatCheck(.finesse, 5), journalEntry: "You took Dask’s silver and told Abel Rook everything.") { s in s.silver += 30; s.mark("dask_crossed"); s.renown += 2 },
                Choice(title: "Sign it and mean it", hint: "Gain 30 silver · Iron Hollow will remember", destination: "ihLord", journalEntry: "You signed on to break the Iron Hollow strike.") { s in s.silver += 30; s.mark("dask_contract"); s.renown = max(0, s.renown - 3) },
                Choice(title: "Tear it in half over his teacup", hint: "Gain 2 resolve", destination: "ihLord") { s in s.resolve += 2; s.mark("dask_refused") }
            ]),
        StoryScene(
            id: "sellShields", chapter: "THE HIGHMOOR BARROWS · SELLSWORD", title: "The first company",
            body: "Under the dust, one row of shields carries a mark you have worn on your own belt for twelve years: a knot of red cord, painted. The Cinder Company always claimed it was older than any kingdom. Nobody believed it.\n\nThe shields are arranged in a wall, three deep, the way the company still drills. The founder’s shield sits in the centre, its iron boss shaped like a flame.",
            ambience: "Dust sifting from the roof", choices: [
                Choice(title: "Pry the founder’s boss from the shield", hint: "The Cinder Company would follow whoever carried it", destination: "brHall", requirement: Need.notFlag("boss_taken", "You have it"), journalEntry: "You took the Cinder Company founder’s shield-boss from the barrow.") { s in s.inventory.append("Founder’s shield-boss"); s.mark("boss_taken") },
                Choice(title: "Salute the wall the company way", hint: "Gain 3 resolve", destination: "brHall") { s in s.resolve += 3; s.gainXP(4) }
            ]),

        // Cutpurse
        StoryScene(
            id: "cutUrchins", chapter: "THE LANTERN MARKET · CUTPURSE", title: "Small hands",
            body: "Three children are working the pilgrims at the salve stall, badly. One bumps, one lifts, one runs, and all three are too slow. You were faster at seven.\n\nThe oldest, a girl with a burned ear, clocks you watching and does not run. She knows a professional when she sees one, the way you once did.",
            ambience: "Coins on a wooden counter", choices: [
                Choice(title: "Hire them as your eyes on the coast", hint: "Spend 3 silver · they will watch the roads for you", destination: "market", requirement: Need.all(Need.silver(3), Need.notFlag("market_eyes", "They already work for you")), journalEntry: "You hired the Lantern Market children to watch the coast road.") { s in s.silver -= 3; s.mark("market_eyes") },
                Choice(title: "Show them a better pitch", hint: "They cut you in · gain 6 silver", destination: "market", check: StatCheck(.finesse, 5)) { s in s.silver += 6; s.mark("urchins_taught") },
                Choice(title: "Warn the pilgrims", hint: "Gain 2 renown", destination: "market") { $0.renown += 2 }
            ]),
        StoryScene(
            id: "cutTideDoor", chapter: "CAPE SORROW · CUTPURSE", title: "A lock worth picking",
            body: "The iron door is the obvious way in. The lock beside it is the clever one: a small brass keyhole set into the stone, the oil-room door, which opens straight into the cellar under Ysolde’s study. Builders always leave themselves a back way. Thieves always find it.",
            ambience: "Tide sucking at stone", choices: [
                Choice(title: "Pick the oil-room lock", hint: "Come up into the study without a sound", destination: "mirrorHall", check: StatCheck(.finesse, 5), journalEntry: "You came up into Ysolde’s study through the oil-room, unheard.") { s in s.mark("study_quiet"); s.gainXP(6) },
                Choice(title: "Pocket the oil-room key from its hook", hint: "Whoever holds it can keep the lamp fed in a siege", destination: "vault", requirement: Need.notFlag("oil_key", "You have the key")) { s in s.inventory.append("Oil-room key"); s.mark("oil_key") }
            ]),
        StoryScene(
            id: "cutShells", chapter: "THE SALTGLASS · CUTPURSE", title: "The shell man",
            body: "A caravan driver runs three walnut shells and a pea on an upturned sledge. He is good. The drovers are losing their wages a copper at a time, and they think it is luck.\n\nIt is not luck. You saw the pea leave the board on the second pass. It is in the web of his left hand.",
            ambience: "Shells clicking on wood", choices: [
                Choice(title: "Grab his left hand in front of everyone", hint: "The drovers get their wages back · gain renown", destination: "dunes", requirement: Need.notFlag("shells_done", "The shell man has gone"), journalEntry: "You caught the Saltglass shell man with the pea in his palm.") { s in s.renown += 3; s.mark("shells_done"); s.mark("shell_exposed") },
                Choice(title: "Take his board and run it better", hint: "Gain 15 silver", destination: "dunes", requirement: Need.notFlag("shells_done", "The shell man has gone"), check: StatCheck(.finesse, 6)) { s in s.silver += 15; s.mark("shells_done") }
            ]),
        StoryScene(
            id: "cutDebtBook", chapter: "IRON HOLLOW · CUTPURSE", title: "Dask’s debt book",
            body: "The foreman keeps a ledger chained to the foundry desk. Every family in Iron Hollow is in it: rent, tools, lamp oil, the doctor, all owed to Dask at a rate that doubles every winter. The chain is good. The padlock is a cheap one, which tells you Dask has never imagined anyone here would dare.",
            ambience: "Molten iron hissing", choices: [
                Choice(title: "Feed the book to the furnace", hint: "Every debt in Iron Hollow, gone", destination: "ihForge", requirement: Need.noneOf(["debts_burned", "debts_sold"], "The book is gone"), check: StatCheck(.finesse, 6), journalEntry: "You burned Corvane Dask’s debt book in his own furnace.") { s in s.mark("debts_burned"); s.renown += 3; s.gainXP(8) },
                Choice(title: "Sell it back to Dask", hint: "Gain 25 silver · nothing changes for the miners", destination: "ihForge", requirement: Need.noneOf(["debts_burned", "debts_sold"], "The book is gone"), check: StatCheck(.finesse, 6)) { s in s.silver += 25; s.mark("debts_sold") }
            ]),

        // Hedge-scholar
        StoryScene(
            id: "scholarLens", chapter: "CAPE SORROW · HEDGE-SCHOLAR", title: "The keeper’s sums",
            body: "Ysolde’s working notes are pinned above the grinding bench: the focal length of every shutter, the angle of the lens, and a column of figures for how far the beam would throw if all six shutters were locked together. Her last line is crossed out so hard the nib went through.\n\nYou can follow her working. You can see where she stopped.",
            ambience: "Brass settling after thunder", choices: [
                Choice(title: "Finish her calculation", hint: "You will know how to mend the lens if it ever cracks", destination: "lensWorkshop", requirement: Need.notFlag("lens_reckoned", "You have the figures"), check: StatCheck(.wits, 5), journalEntry: "You finished Ysolde’s sums for the great lens.") { s in s.mark("lens_reckoned"); s.gainXP(6) },
                Choice(title: "Read what she crossed out", hint: "Gain 2 resolve", destination: "lensWorkshop", journalEntry: "Ysolde’s crossed-out line read: IT HEARS THE LIGHT AS WELL.") { s in s.resolve += 2; s.mark("knows_quiet") }
            ]),
        StoryScene(
            id: "scholarHours", chapter: "THE SALTGLASS · HEDGE-SCHOLAR", title: "Imperial hours",
            body: "The dead on the threshold all guessed by the sun. The empire did not count by the sun. Its hours began at the evening bell, and the inscription around the dial, in a script you spent two winters learning, says the fire fell “in the ninth hour of the watch”.\n\nThat is not noon. That is a little after three in the morning.",
            ambience: "Hot stone ticking", choices: [
                Choice(title: "Set the dial to the ninth hour of the watch", hint: "The door opens without the trap", destination: "dnSanctum", requirement: Need.notFlag("temple_opened", "The temple is already open"), journalEntry: "You read the Temple of the Hours in imperial reckoning.") { s in s.mark("temple_opened"); s.mark("hours_read"); s.gainXP(8) },
                Choice(title: "Copy the inscription", hint: "Gain 2 resolve", destination: "dnTemple") { $0.resolve += 2 }
            ]),
        StoryScene(
            id: "scholarPell", chapter: "MIREFEN · HEDGE-SCHOLAR", title: "Pell’s recipe book",
            body: "Pell cannot read her own recipe book any more; she went blind before she finished copying it. She hands it to you and asks what the last page says.\n\nIt is a salve made from bitterroot and marsh-mallow that her teacher swore could close a hound bite in an hour. Pell has been trying to remember it for twenty years.",
            ambience: "Herbs rustling overhead", choices: [
                Choice(title: "Read it to her while she brews", hint: "Gain 2 field salves · Pell is grateful", destination: "mfHerbalist", requirement: Need.notFlag("pell_recipe", "You read her the page"), journalEntry: "You read blind Pell the last page of her teacher’s book.") { s in s.inventory.append("Field salve"); s.inventory.append("Field salve"); s.mark("pell_recipe") },
                Choice(title: "Keep the recipe for yourself", hint: "Gain 4 silver for the book · Pell never knows", destination: "mfHerbalist", requirement: Need.notFlag("pell_recipe", "You read her the page")) { s in s.silver += 4; s.mark("pell_recipe"); s.mark("pell_cheated") }
            ]),
        StoryScene(
            id: "scholarCode", chapter: "CAPE SORROW · HEDGE-SCHOLAR", title: "The signal code",
            body: "Coll Brennick’s semaphore arms are still set to the last message he sent. The code book is gone, but codes are only patterns, and you have broken harder ones for coin.\n\nIt takes you an hour. The last message reads: KEEPER HAS LOCKED THE LAMP. SEND NO SHIPS. Below the arms is the full alphabet, scratched into the rail by a bored signalman.",
            ambience: "Wind in the signal arms", choices: [
                Choice(title: "Learn the whole code", hint: "You could call the coast with these arms", destination: "tower", requirement: Need.notFlag("code_read", "You know the code"), check: StatCheck(.wits, 5), journalEntry: "You learned Coll Brennick’s semaphore code.") { s in s.mark("code_read"); s.gainXP(6) },
                Choice(title: "Note the message and go on", hint: "Gain 1 resolve", destination: "tower") { $0.resolve += 1 }
            ]),

        // Oathspeaker
        StoryScene(
            id: "oathKing", chapter: "THE HIGHMOOR BARROWS · OATHSPEAKER", title: "An oath three thousand years old",
            body: "You can hear the oath the dead army swore. It is still in the air, the way a struck bell stays in a room. They swore to march when the dark came, and to stop only when their king said it was ended.\n\nAn oathspeaker can end an oath. An oathspeaker can also amend one, if the swearers consent.",
            ambience: "An army breathing that does not breathe", choices: [
                Choice(title: "Release them, and let them rest", hint: "The king and his army sleep for good", destination: "brAfter", journalEntry: "You released the barrow army from its oath.") { s in s.mark("king_released"); s.renown += 3; s.gainXP(12) },
                Choice(title: "Bind them to the coast instead of the king", hint: "They will march for Cape Sorrow, under your word", destination: "brAfter", check: StatCheck(.presence, 6), journalEntry: "You re-swore the barrow army to the coast.") { s in s.mark("king_oath"); s.mark("crown_herald"); s.gainXP(12) },
                Choice(title: "Leave the oath as it stands", hint: "Back to the throne", destination: "brThrone") { _ in }
            ]),
        StoryScene(
            id: "oathCompact", chapter: "IRON HOLLOW · OATHSPEAKER", title: "The miners’ compact",
            body: "Rook’s men want to strike, but they do not trust each other. Half of them owe Dask money, and Dask buys people one at a time.\n\nAn oath sworn before an oathspeaker binds. Everybody on the coast knows the stories. Rook looks at your temple ring, then at his men, and asks whether you would witness something.",
            ambience: "Coughing in a cold hall", choices: [
                Choice(title: "Witness the compact", hint: "No miner will break the strike · gain 2 renown", destination: "ihMiners", requirement: Need.notFlag("miners_compact", "The compact is sworn"), journalEntry: "You witnessed the Iron Hollow miners’ compact.") { s in s.mark("miners_compact"); s.renown += 2; s.gainXP(6) },
                Choice(title: "Refuse to bind tired men", hint: "Gain 2 resolve", destination: "ihMiners") { $0.resolve += 2 }
            ]),
        StoryScene(
            id: "oathHart", chapter: "THE THORNWOOD · OATHSPEAKER", title: "What the hart swore",
            body: "You can feel an oath on the hart the way you feel weather. Somebody, long ago, bound it to this wood: to stay, to keep the briars, to be hunted only by those who asked first.\n\nNobody has asked in a very long time. The hart is waiting to see whether you will.",
            ambience: "Breath steaming in a silent glade", choices: [
                Choice(title: "Ask the hart’s leave to hunt", hint: "It refuses · Kesh hears the refusal and lowers her bow", destination: "twLodge", requirement: Need.noneOf(["hart_slain", "hart_spared"], "The hart is gone"), journalEntry: "You asked the white hart’s leave to hunt, and it refused.") { s in s.mark("hart_spared"); s.mark("hart_oath"); s.acquire("Hart’s blessing"); s.bond("Kesh", 1) },
                Choice(title: "Release it from the wood", hint: "It can leave, if it wants · gain 3 resolve", destination: "thornwood", requirement: Need.noneOf(["hart_slain", "hart_spared"], "The hart is gone"), journalEntry: "You freed the white hart from its oath.") { s in s.mark("hart_spared"); s.mark("hart_freed"); s.resolve += 3 }
            ]),
        StoryScene(
            id: "oathChapel", chapter: "CHAPTER II · VEY CROSSING · OATHSPEAKER", title: "The bell-frame rite",
            body: "The chapel bell was hung with an oath, the way every bell on the coast was: to call the faithful, to warn the shore, to keep the night off. The Quiet broke the sound. It did not break the oath. You can feel it in the frame, still holding.\n\nNessa stops ringing and watches you put your hand on the wood.",
            ambience: "A bell rope creaking", choices: [
                Choice(title: "Speak the bell-frame rite with her", hint: "Nessa will trust you · gain 2 resolve", destination: "chapel", requirement: Need.notFlag("chapel_blessed", "The rite is spoken"), journalEntry: "You and Nessa spoke the bell-frame rite over the chapel bell.") { s in s.mark("chapel_blessed"); s.bond("Nessa", 2); s.resolve += 2 },
                Choice(title: "Tell her the oath still holds", hint: "Gain 1 resolve", destination: "chapel") { s in s.resolve += 1; s.bond("Nessa", 1) }
            ])
    ]

    // MARK: Act II · The Waking

    static let actTwo: [StoryScene] = [
        StoryScene(
            id: "a2Start", chapter: "ACT II · THE WAKING", title: "Forty nights after the beam",
            body: "For forty nights the beam turns and the coast is glad of it. On the forty-first, the sea goes out at Cape Sorrow and does not come back for an hour. When it returns, the Teeth stand two fathoms higher than they did.\n\nThe hounds stop running at night. They come in daylight now, in hundreds, and they all face the lighthouse.\n\nSomething under the reef is awake enough to be angry.",
            ambience: "The sea going out", choices: [
                Choice(title: "Climb to the lamp room", hint: "Everyone who can help is gathering there", destination: "a2Council") { _ in }
            ]),
        StoryScene(
            id: "a2Council", chapter: "ACT II · THE WAKING", title: "The council in the lamp room",
            body: "The people who came sit on oil barrels around the lens. The abbey’s records agree with Ysolde’s maths: at the next spring tide, twelve nights out, the sleeper surfaces.\n\nThree things might stop it. The sleeping hymn, which only the Undertow sisters still sing. A bell cast to its note. And enough people on the headland to keep the hounds off whoever rings it.",
            ambience: "Many voices around a lamp", choices: [
                Choice(title: "Sit with Ysolde over the ledgers", hint: "She has been counting again", destination: "a2Ysolde", requirement: { s in Story.ysoldeHelps(s) ? nil : "Ysolde is not here" }) { _ in },
                Choice(title: "Go to the abbey for the hymn", hint: "Sister Maud keeps it · the causeway floods fast now", destination: "a2Causeway", requirement: Need.notFlag("a2_hymn", "You have the hymn")) { $0.passNight() },
                Choice(title: "Go to Hollin about a bell", hint: "Greywater’s bell-founder", destination: "a2Forge", requirement: Need.notFlag("a2_bell", "You have a bell")) { $0.passNight() },
                Choice(title: "Raise people to hold the headland", hint: "Call in what you are owed", destination: "a2Muster", requirement: Need.notFlag("a2_muster", "The headland is manned")) { $0.passNight() },
                Choice(title: "Go down to the fires on the beach", hint: "Forty people who keep no lamps", destination: "a2Tidebound", requirement: Need.noneOf(["cult_dispersed", "cult_slain"], "The beach is empty")) { _ in },
                Choice(title: "Go back to Emberwick", hint: "Word is the hounds have ringed it", destination: "a2Emberwick", requirement: Need.noneOf(["a2_ember_saved", "a2_ember_evacuated", "a2_ember_lost"], "Emberwick’s fate is settled")) { $0.passNight() },
                Choice(title: "Climb down onto the bared reef", hint: "At low water the wrecks stand clear", destination: "a2Wreck") { _ in },
                Choice(title: "Go to the Waymark Stone", hint: "The open road, while there is still time", destination: "waymark") { _ in },
                Choice(title: "Begin the vigil", hint: "The spring tide comes whether you are ready or not", destination: "a2Eve", journalEntry: "You began the vigil on Cape Sorrow.") { _ in }
            ]),
        StoryScene(
            id: "a2Abbey", chapter: "ACT II · THE WAKING", title: "Sister Maud",
            body: "Sister Maud meets you on the causeway with the tide already licking her boots. The abbey lost its lower floors when the Teeth rose. She has been singing in the flooded nave every night anyway.\n\n“The hymn is not a secret,” she says. “It is a duty. The question is whether you are the sort to carry it.”",
            ambience: "Singing under water", choices: [
                Choice(title: "Ask for the hymn as a friend of the abbey", hint: "Needs Undertow abbey standing 2", destination: "a2Hymn", requirement: Need.rep(.abbey, 2)) { _ in },
                Choice(title: "Persuade her the coast needs it now", hint: "Make the case", destination: "a2Hymn", check: StatCheck(.presence, 6)) { _ in },
                Choice(title: "Sing her the note you already carry", hint: "Needs the choir’s note or to know the note", destination: "a2Hymn", requirement: { s in
                    s.inventory.contains("Choir’s note") || s.has("knows_lullaby") ? nil : "Need the choir’s note"
                }) { _ in },
                Choice(title: "Dive the flooded nave for the hymn-stones", hint: "The note is carved under the water · lose 3 health", destination: "a2Hymn", check: StatCheck(.might, 5)) { $0.hurt(3) },
                Choice(title: "Return to Cape Sorrow", hint: "Back to the council", destination: "a2Council") { _ in }
            ]),
        StoryScene(
            id: "a2Hymn", chapter: "ACT II · THE WAKING", title: "The sleeping hymn",
            body: "Maud sings it once, standing in the flooded nave with the water at her waist. It is one note held for as long as a breath can hold it, then the same note again, a little lower. It does not sound like music. It sounds like the sea deciding to lie still.\n\n“Now you,” she says. You sing it until she nods.",
            ambience: "One note over still water", choices: [
                Choice(title: "Carry it back to Cape Sorrow", hint: "You have the hymn", destination: "a2Council", journalEntry: "Sister Maud taught you the sleeping hymn in the flooded nave.") { s in s.mark("a2_hymn"); s.mark("knows_lullaby"); s.shiftRep(.abbey, 1) }
            ]),
        StoryScene(
            id: "a2Forge", chapter: "ACT II · THE WAKING", title: "Hollin’s forge, again",
            body: "Hollin has not slept either. She knows the note; she cast it once. What she lacks is bronze. The Wardens took her stock for lamp brackets and every bell on the coast is hanging in a village that will not give it up.\n\n“Bring me bronze,” she says, “and I will give you a bell that will make that thing lie down.”",
            ambience: "A cold furnace", choices: [
                Choice(title: "Have Hollin check the bell you still carry", hint: "Needs the bronze bell", destination: "a2Bell", requirement: Need.item("Bronze bell")) { _ in },
                Choice(title: "Get the Wardens’ lamp brackets back", hint: "Needs Tithe Warden standing 2", destination: "a2Bell", requirement: Need.rep(.wardens, 2)) { $0.shiftRep(.wardens, -1) },
                Choice(title: "Pay for smuggled bronze", hint: "Spend 30 silver", destination: "a2Bell", requirement: Need.silver(30)) { $0.silver -= 30 },
                Choice(title: "Give her the Hesper’s bell to melt", hint: "Bronze from the Teeth itself", destination: "a2Bell", requirement: Need.item("Hesper’s bell"), journalEntry: "Hollin melted the Hesper’s bell into the new one.") { s in s.removeItem("Hesper’s bell") },
                Choice(title: "Melt the clappers from the lighthouse stair", hint: "A hundred villages’ voices · Ysolde will not forgive it", destination: "a2Bell", journalEntry: "You melted the clappers from Ysolde’s stair to make the new bell.") { s in s.mark("clappers_melted"); s.renown = max(0, s.renown - 2) },
                Choice(title: "Raid a hound den for the bells they hoard", hint: "Fight the pack for its bronze", destination: "denBattle", journalEntry: "You went into a hound den after its bells.") { _ in },
                Choice(title: "Return to Cape Sorrow", hint: "Back to the council", destination: "a2Council") { _ in }
            ]),
        StoryScene(id: "denBattle", chapter: "ENCOUNTER · THE LIMEKILN DEN", title: "The den",
                   body: "The pack is awake this time. Twenty bells lie under them, and they know what you came for.",
                   ambience: "Bronze shifting under paws", choices: []),
        StoryScene(
            id: "a2Bell", chapter: "ACT II · THE WAKING", title: "Cast to the note",
            body: "Hollin pours at midnight with the whole street watching. When the mould cracks open at dawn, she taps the bell once with a knuckle and closes her eyes. The note is right. Even mute under nothing, you can feel it in your teeth.\n\n“Ring it with the beam turning,” she says, “and do not stop until the sea goes flat.”",
            ambience: "A bell cooling in sand", choices: [
                Choice(title: "Carry the bell to Cape Sorrow", hint: "You have a bell", destination: "a2Council", journalEntry: "Hollin gave you a bell cast to the sleeping note.") { s in
                    s.mark("a2_bell"); if !s.inventory.contains("Bronze bell") { s.inventory.append("Bronze bell") }
                }
            ]),
        StoryScene(
            id: "a2Muster", chapter: "ACT II · THE WAKING", title: "Calling in debts",
            body: "You go up and down the coast road asking the people you helped to help you back. Some of them remember. Some of them were never going to.\n\nOn the headland you will need at least three bands of people who can hold a line against hounds in daylight.",
            ambience: "Fire bowls being relit", choices: [
                Choice(title: "Call in every debt you are owed", hint: "Needs 3 allies from your journey", destination: "a2Council", requirement: { s in
                    let n = ActTwo.allies(s).count
                    return n >= 3 ? nil : "You have \(n) of 3 allies · help more people on the road"
                }, journalEntry: "Everyone you had helped came to Cape Sorrow.") { s in s.mark("a2_muster"); s.renown += 3 },
                Choice(title: "Hire the Greywater pit fighters", hint: "Spend 20 silver", destination: "a2Council", requirement: Need.silver(20), journalEntry: "You hired the Greywater pit to hold Cape Sorrow.") { s in s.silver -= 20; s.mark("a2_muster") },
                Choice(title: "Shout the coast road into a militia", hint: "Fishers and refugees with boathooks", destination: "a2Council", check: StatCheck(.presence, 6), journalEntry: "You turned the coast road’s fire-tenders into a militia.") { s in s.mark("a2_muster") },
                Choice(title: "Signal the whole coast from the semaphore tower", hint: "Needs Coll Brennick’s code", destination: "a2Council", requirement: Need.flag("code_read", "Break the semaphore code in Act I"), journalEntry: "You sent MUSTER AT CAPE SORROW down the coast on Coll Brennick’s arms.") { s in s.mark("a2_muster") },
                Choice(title: "Raise the Cinder Company under its founder’s boss", hint: "Needs the Founder’s shield-boss", destination: "a2Council", requirement: Need.item("Founder’s shield-boss"), journalEntry: "The Cinder Company marched behind its founder’s shield-boss.") { s in s.mark("a2_muster"); s.mark("company_rejoined") },
                Choice(title: "Go to Greywater", hint: "Wardens and Union, both", destination: "a2Greywater", requirement: Need.notFlag("a2_ally_greywater", "Greywater is marching")) { $0.passNight() },
                Choice(title: "Go to the cove and the stilt village", hint: "Boats to hold the sea side", destination: "a2Boats", requirement: Need.notFlag("a2_ally_boats", "The boats are out")) { _ in },
                Choice(title: "Go to Iron Hollow", hint: "Two days inland", destination: "a2Hollow", requirement: Need.notFlag("a2_ally_hollow", "The miners are marching")) { s in s.passNight(); s.passNight() },
                Choice(title: "Walk the coast road fires", hint: "The refugees from the flats", destination: "a2Refugees", requirement: Need.notFlag("a2_ally_refugees", "The fire line is coming")) { _ in },
                Choice(title: "Return to Cape Sorrow", hint: "Back to the council", destination: "a2Council") { _ in }
            ]),
        StoryScene(
            id: "a2Siege", chapter: "ACT II · THE WAKING", title: "The spring tide",
            body: "The sea goes out and keeps going. By noon the Teeth stand bare for a mile, black and ridged and breathing. The hounds come up the headland in a grey tide of their own, silent, embers burning in their coats.\n\nWhoever rings the bell needs the lamp room. Whoever holds the lamp room needs the stair.",
            ambience: "A thousand paws on rock", choices: [
                Choice(title: "Let your people hold the stair", hint: "Your muster holds the line · climb to the lamp", destination: "a2Breach", requirement: Need.flag("a2_muster", "Nobody is here to hold the line"), journalEntry: "Your people held the stair while you climbed.") { _ in },
                Choice(title: "Hold the stair yourself", hint: "Fight the tide of hounds", destination: "siegeBattle", journalEntry: "You held the stair of Cape Sorrow against the hounds.") { _ in },
                Choice(title: "Walk out onto the bared reef to see it", hint: "You have to know", destination: "deathTeeth") { _ in }
            ]),
        StoryScene(id: "siegeBattle", chapter: "ENCOUNTER · THE STAIR", title: "The tide of hounds",
                   body: "They come up the stair three abreast. There is no end to them that you can see.",
                   ambience: "Embers on the stair", choices: []),
        StoryScene(
            id: "a2Lamp", chapter: "ACT II · THE WAKING", title: "It surfaces",
            body: "From the lamp room you watch it rise. The Teeth were its spine. Now its back breaks the water, a mile long, crusted with three hundred years of wrecks, and somewhere at the near end something opens that might be an eye.\n\nThe beam is still turning. Whatever you do, you do it now.",
            ambience: "The sea pouring off something vast", choices: [
                Choice(title: "Ring the sleeping hymn on Hollin’s bell", hint: "Needs the bell and the hymn", destination: "a2SongEnd", requirement: { s in
                    guard s.inventory.contains("Bronze bell") || s.has("a2_bell") else { return "Need a bell cast to the note" }
                    return s.has("a2_hymn") || s.has("knows_lullaby") ? nil : "Need the sleeping hymn"
                }, journalEntry: "You rang the sleeping hymn over the Teeth.") { s in s.mark("act2_done") },
                Choice(title: "Let Ysolde take the bell out to the reef", hint: "Needs Ysolde at your side, the bell and the hymn · she will not come back", destination: "a2KeeperEnd", requirement: { s in
                    guard Story.ysoldeHelps(s), s.has("ysolde_stays") else { return "Ysolde must stand the vigil with you" }
                    guard s.inventory.contains("Bronze bell") || s.has("a2_bell") else { return "Need a bell cast to the note" }
                    return s.has("a2_hymn") || s.has("knows_lullaby") ? nil : "Need the sleeping hymn"
                }, journalEntry: "Ysolde Marr rowed out to the Teeth with the bell.") { s in s.mark("act2_done"); s.mark("ysolde_rowed") },
                Choice(title: "Row out and face what climbs onto the reef", hint: "Fight its herald", destination: "heraldBattle", journalEntry: "You rowed out to the Teeth to fight.") { _ in },
                Choice(title: "Turn the beam inland and lead everyone away", hint: "Give up the coast to save its people", destination: "a2ExodusEnd", journalEntry: "You turned the beam inland and led the coast away.") { s in s.mark("act2_done") }
            ]),
        StoryScene(id: "heraldBattle", chapter: "ENCOUNTER · THE TEETH", title: "The herald",
                   body: "It climbs out of the wreck-crust onto the reef: man-shaped, eyeless, wearing the barnacled armour of every drowned sailor the Teeth ever took.",
                   ambience: "Water pouring off armour", choices: [])
    ]

    static let actTwoEndings: [StoryScene] = [
        StoryScene(id: "a2SongEnd", chapter: "EPILOGUE", title: "The sea lies still",
                   body: "You ring the note and hold it, and ring it again a little lower, the way Maud taught you. For a long time nothing changes. Then the eye closes. The back sinks. The sea comes in over the Teeth gently, like a blanket pulled up.\n\nThe hounds lie down where they stand and are ash by morning. Every bell on the coast rings at once without anyone touching it.",
                   ambience: "Every bell, and then the sea", choices: []),
        StoryScene(id: "a2HeraldEnd", chapter: "EPILOGUE", title: "Blood on the Teeth",
                   body: "The herald breaks on the reef, and the thing beneath it flinches the way a giant flinches from a splinter. It sinks back, not asleep, only hurt. The hounds scatter inland and do not come back in packs.\n\nIt will remember this. So will the coast. They put your name on the lighthouse door, under Ysolde’s, and they keep a boat ready on the beach.",
                   ambience: "A wounded sea", choices: []),
        StoryScene(id: "a2ExodusEnd", chapter: "EPILOGUE", title: "The long walk inland",
                   body: "The beam swings inland and the coast follows it: fishers, refugees, Wardens, dockers, sisters, children carrying lamps. Behind you the sleeper takes Cape Sorrow, then Greywater’s harbour, then nothing more. It wanted the sea quiet, not the land.\n\nYou found a new town on the far side of the Highmoor. It has no bells. Nobody there will ever ring one.",
                   ambience: "Many feet on the road", choices: [])
    ]

    static let extraEncounters: [Encounter] = [
        Encounter(id: "sandBattle", name: "Oriel Sand", subtitle: "Warden-Captain, and Greywater’s finest blade", health: 20, defense: 3, moves: [
            EnemyMove(name: "Measured cut", telegraph: "She circles, sword low, reading your feet.", damage: 5, kind: .strike),
            EnemyMove(name: "Grey guard", telegraph: "She steps back into a high guard and waits.", damage: 0, kind: .guarded),
            EnemyMove(name: "Lunge", telegraph: "Her weight shifts onto her front foot.", damage: 9, kind: .heavy)
        ], rewardSilver: 0, rewardItem: nil, rewardXP: 16, victoryDestination: "corwinAfter", escapeDestination: "greywater", victoryFlag: "sand_beaten"),
        Encounter(id: "denBattle", name: "The limekiln pack", subtitle: "Six hounds guarding their bells", health: 22, defense: 2, moves: [
            EnemyMove(name: "Snapping ring", telegraph: "They circle you, closing a step at a time.", damage: 5, kind: .strike),
            EnemyMove(name: "Pull down", telegraph: "Two go low for your legs while the rest wait.", damage: 9, kind: .heavy),
            EnemyMove(name: "Silent howl", telegraph: "Every head goes back at once. You hear nothing and feel it anyway.", damage: 4, kind: .drain)
        ], rewardSilver: 4, rewardItem: nil, rewardXP: 16, victoryDestination: "a2Bell", escapeDestination: "a2Forge"),
        Encounter(id: "siegeBattle", name: "The tide of hounds", subtitle: "More than you can count", health: 32, defense: 3, moves: [
            EnemyMove(name: "Three abreast", telegraph: "The next rank comes up the stair.", damage: 6, kind: .strike),
            EnemyMove(name: "Press", telegraph: "The ones behind push the ones in front onto your blade.", damage: 0, kind: .guarded),
            EnemyMove(name: "Pack-mother’s leap", telegraph: "A huge grey shape gathers itself on the landing below.", damage: 12, kind: .heavy),
            EnemyMove(name: "Silent howl", telegraph: "Every hound on the stair throws its head back.", damage: 5, kind: .drain)
        ], rewardSilver: 0, rewardItem: nil, rewardXP: 30, victoryDestination: "a2Breach", escapeDestination: "a2Breach", victoryFlag: "stair_held"),
        Encounter(id: "heraldBattle", name: "The herald of the Teeth", subtitle: "Armour of drowned sailors, and nothing inside", health: 40, defense: 4, moves: [
            EnemyMove(name: "Anchor-blade", telegraph: "It swings a blade made from a ship’s anchor.", damage: 7, kind: .strike),
            EnemyMove(name: "The undertow", telegraph: "The water around your knees starts pulling toward it.", damage: 6, kind: .drain),
            EnemyMove(name: "Shell of wrecks", telegraph: "It folds into its barnacled plates.", damage: 0, kind: .guarded),
            EnemyMove(name: "The reef rises", telegraph: "The whole reef heaves under your feet.", damage: 14, kind: .heavy)
        ], rewardSilver: 0, rewardItem: nil, rewardXP: 40, victoryDestination: "a2HeraldEnd", escapeDestination: "a2ExodusEnd", victoryFlag: "herald_slain")
    ]
}

// MARK: - Act II helpers

enum ActTwo {
    /// Endings that light the beam without the sleeping note lead into Act II.
    static let leadsOn: Set<String> = ["coastEnd", "homeEnd", "seaEnd", "networkEnd", "watchEnd", "titheEnd", "bellEnd", "forgeEnd", "namesEnd", "crownEnd"]

    /// People who will come to Cape Sorrow because of what you did.
    static func allies(_ s: GameState) -> [String] {
        var list: [String] = []
        if s.has("sided_wardens") { list.append("a Warden column") }
        if s.has("sided_union") { list.append("Union dockers") }
        if s.has("iven_ally") || s.has("iven_sworn") { list.append("Iven’s red-sailed crew") }
        if s.has("miners_free") { list.append("Iron Hollow miners") }
        if s.has("crown_herald") { list.append("the dead of the Highmoor") }
        if s.has("caravan_done") { list.append("Sefa Imrah’s caravan guards") }
        if s.has("burners_saved") { list.append("the Thornwood deserters") }
        if s.has("pit_champion") { list.append("the Greywater pit") }
        if s.has("company_rejoined") { list.append("the Cinder Company") }
        if s.has("fishers_sworn") { list.append("the stilt-village fishers") }
        if s.has("isle_saved") { list.append("Ada Thorne’s grown pupils") }
        if s.has("cellar_shared") || s.has("a2_ally_refugees") { list.append("Hessa Crane and the coast road fire line") }
        if s.has("a2_ally_greywater") { list.append("Greywater under one truce") }
        if s.has("a2_ally_boats") && !(s.has("iven_ally") || s.has("iven_sworn")) { list.append("the coast’s fishing boats") }
        if s.has("a2_ally_hollow") && !s.has("miners_free") { list.append("Abel Rook’s miners") }
        if s.has("a2_ember_saved") { list.append("Bram Hesk and the Emberwick shutters") }
        if s.has("deserters_drilled") && !s.has("burners_saved") { list.append("seven deserters in a company line") }
        if s.has("pit_drilled") { list.append("the dockers’ shield-wall") }
        if s.has("cult_dispersed") { list.append("Brother Cail’s penitents") }
        return list
    }
}

// MARK: - Reactions

/// Extra paragraphs shown under a scene, built from what the player has done.
/// This is where earlier choices, companions, factions and the passing nights show up.
enum Reactions {
    typealias Rule = (GameState) -> String?

    static func lines(for sceneID: String, _ s: GameState) -> [String] {
        var out: [String] = []
        for rule in table[sceneID] ?? [] {
            if let line = rule(s) { out.append(line) }
        }
        return out
    }

    private static let table: [String: [Rule]] = [
        "wake": [
            { s in
                switch s.origin ?? "" {
                case "sellsword": return "You check the dead the way the company taught you: weapons, boots, purse. Tully had none of the three. He was a carter, not a soldier, and he died like one."
                case "cutpurse": return "Out of habit you check Tully’s pockets before anything else. A pipe, a docket, three coppers. You leave the coppers. You are not sure why."
                case "scholar": return "Even from here you can see the bell is good work: thick at the lip, cast in one pour. Someone paid a founder a great deal to make it ring true."
                case "oathspeaker": return "You say the words for the dead over Ham Tully, the short form, the one for the road. Nobody answers. Nobody has answered in a long time."
                default: return nil
                }
            }
        ],
        "village": [
            { s in s.origin == "cutpurse" ? "Bram counts his spoons when you sit down. He does it without looking, the way innkeepers do. You know the look of a man who has been robbed before." : nil },
            { s in s.has("tully_buried") ? "When you tell Bram you buried Ham by the road, he goes quiet, then pours you a second bowl without being asked." : nil }
        ],
        "chapel": [
            { s in s.has("mara_reunited") ? "Pip Venn is sitting on the chapel wall with his sister, both of them swinging their legs. He waves at you like you have known each other for years." : nil }
        ],
        "drownedIsle": [
            { s in s.travelsWith("Nessa") ? "Nessa stares at the schoolhouse. “Ada taught me my letters,” she says. “I sat in that window.” She is already pulling off her boots." : nil }
        ],
        "coastRoad": [
            { s in s.travelsWith("Nessa") ? "Nessa counts the fire bowls under her breath as you pass them. She has been doing it since the river." : nil },
            { s in s.travelsWith("Corwin") ? "Corwin watches the Warden patrols on the road and keeps his hood up." : nil },
            { s in Reactions.houndLine(s) }
        ],
        "market": [
            { s in s.has("robbed_inn") ? "The salt-seller at the end of the row is Bram Hesk’s cousin. She has heard about the strongbox, and she makes sure you see her hear it." : nil },
            { s in s.has("robbed_armorer") ? "Dagny watches every move your hands make." : nil }
        ],
        "caveRefuge": [
            { s in s.has("isle_abandoned") ? "Halfway down one page you see eleven names from Gull Isle. Someone has drawn a line through each of them." : nil },
            { s in s.has("isle_saved") ? "Halfway down one page, in a child’s hand, eleven names from Gull Isle. Next to them: CROSSED THE VEY. ALL SAFE." : nil }
        ],
        "greywater": [
            { s in s.travelsWith("Corwin") ? "Corwin pulls his hood forward at the gate. Wardens look at him a beat too long." : nil },
            { s in s.has("both_cheated") ? "There is a Warden notice on the gate describing a stranger who sold the Tithe Hall a lie. There is a Union chalk mark beside it that means the same thing." : nil },
            { s in s.rep(.wardens) <= -3 ? "The gate Wardens write your name in a book as you pass." : nil },
            { s in Reactions.houndLine(s) }
        ],
        "tavern": [
            { s in s.has("corwin_vindicated") || s.has("corwin_duel_won") ? "The whole tavern stands when Corwin comes in. Someone has already paid for his drinks for a month." : nil }
        ],
        "lighthouse": [
            { s in s.travelsWith("Nessa") ? "Nessa looks up at the dark lamp room and does not say anything for a long time." : nil },
            { s in s.travelsWith("Kesh") ? "Kesh reads the ground at the tower door. “Something has been coming up from the sea every night and sitting here,” she says. “Waiting.”" : nil },
            { s in s.travelsWith("Corwin") ? "Corwin checks the edge of his sword. “If the keeper is mad,” he says, “I will try to make it quick.”" : nil }
        ],
        "bellwright": [
            { s in s.travelsWith("Nessa") ? "Ysolde sees Nessa behind you, and for the first time her face changes." : nil },
            { s in s.has("knows_lullaby") && s.inventory.contains("Bronze bell") ? "Her eyes go to the bell in your pack and stay there." : nil }
        ],
        "flame": [
            { s in s.has("isle_saved") ? "Down on Gull Isle, a lamp is burning in the schoolhouse window." : nil },
            { s in s.has("reed_lit") ? "Out in the red marsh, one lamp on stilts." : nil },
            { s in s.has("caves_fed") ? "In the cove below, the sea-cave families have climbed out onto the rocks to watch." : nil },
            { s in s.has("robbed_inn") ? "Somewhere west, Bram Hesk is counting what is left in an empty strongbox." : nil }
        ],
        "waymark": [
            { s in Reactions.houndLine(s) },
            { s in s.has("act2") ? "Out at Cape Sorrow, the Teeth are higher than they were. You can see them from here now." : nil }
        ],
        "a2Start": [
            { s in s.has("game_over") && s.has("bellwright_slain") ? "Nobody tends Ysolde’s grave under the stair. The hounds dig at it." : nil },
            { s in s.has("bellwright_freed") || s.has("bellwright_ally") ? "Ysolde has not slept since the sea went out. “I told you,” she says, without any pleasure at all." : nil },
            { s in s.travelsWith("Nessa") ? "Nessa has the lamp-room logbook open on her knees. She has started counting the hounds." : nil }
        ],
        "a2Council": [
            { s in
                let allies = ActTwo.allies(s)
                return allies.isEmpty ? "Very few people came. You have not made many friends on the road." : "Around the lens: \(allies.joined(separator: ", "))."
            }
        ],
        "a2Siege": [
            { s in s.travelsWith("Kesh") ? "Kesh takes the first landing with her bow and does not miss." : nil },
            { s in s.travelsWith("Corwin") ? "Corwin takes the second landing. He is laughing." : nil },
            { s in s.has("clappers_melted") && !s.has("bellwright_slain") ? "Ysolde will not look at the new bell. A hundred villages’ voices went into it." : nil },
            { s in s.has("corwin_stair") && s.travelsWith("Corwin") ? "At the turn of the stair, Corwin sets his feet exactly where he said he would." : nil },
            { s in s.has("a2_ally_boats") ? "Out in the cove, a line of boats with lamps at their bows holds the sea side." : nil },
            { s in s.has("market_eyes") ? "A girl with a burned ear pushes through the crowd to you. “The man from the beach went up the stair an hour ago,” she says. “With a hammer.”" : nil },
            { s in s.has("a2_ember_lost") ? "Smoke is rising inland, where Emberwick used to be." : nil }
        ],
        "a2Eve": [
            { s in s.has("a2_ember_saved") ? "Bram Hesk has set up a stew pot by the cottage wall. He will not take silver for it." : nil },
            { s in s.has("cult_ignored") && !s.has("cult_dispersed") && !s.has("cult_slain") ? "The Tidebound’s fires on the beach have gone out. Nobody saw them leave." : nil }
        ],
        "a2Lamp": [
            { s in s.has("beam_weak") ? "The cracked beam throws six thin lines across the water. The hounds on the headland follow them like roads." : nil },
            { s in s.has("nessa_lamp") && s.travelsWith("Nessa") ? "Nessa has both hands on the turning gear and does not look up." : nil },
            { s in s.has("kesh_gallery") && s.travelsWith("Kesh") ? "From the gallery below, the steady snap of Kesh’s bow." : nil },
            { s in s.has("a2_children_saved") ? "Down in the cottage window, a row of small faces." : nil }
        ]
    ]

    static func houndLine(_ s: GameState) -> String? {
        switch s.houndThreat {
        case 1: return "Night \(s.nights) since you woke on the Cinder Road. The packs are bigger now. People talk about them in daylight."
        case 2: return "Night \(s.nights). Word on the road is that two villages on the flats are empty. The packs hunt in daylight now."
        case 3: return "Night \(s.nights). Emberwick is gone, they say. The hounds come right up to the fire bowls and sit, watching."
        default: return nil
        }
    }
}
