import Foundation

// The main quest: the Cinder Road to Cape Sorrow. The open road (StoryWorld.swift) branches off the coast road.

extension Story {

    // MARK: Prologue and Chapter I
    //
    // The spine of the main quest, so every scene can point at it:
    // Eighty nights ago every bell on the Ashen coast went mute and the Cape Sorrow lighthouse went dark.
    // The same night, cinder hounds came out of the ash flats. The bells had always kept them off.
    // Ysolde Marr, the lighthouse keeper, did it on purpose. Abbey records convinced her that the bells and the
    // beacon together were waking something asleep under the Teeth, the reef off Cape Sorrow.
    // The player is guarding a bell she ordered before the Quiet. Every chapter adds a piece of why.

    static let chapterOne: [StoryScene] = [
        StoryScene(
            id: "origin", chapter: "PROLOGUE · WHO WALKS THE ROAD", title: "Eighty nights of quiet",
            body: "Eighty nights ago, every bell on the Ashen coast stopped making a sound. They were not cracked or stolen. They still swing, and nothing comes out. The same night, the lighthouse at Cape Sorrow went dark, and the cinder hounds came up out of the ash flats for the first time in living memory.\n\nYou took work guarding a carter named Ham Tully, who was hauling one crate east to the lighthouse. The pay was good, because nobody else would take it.\n\nBefore all that, who were you?",
            ambience: "A cold wind with no source", choices: [
                Choice(title: "A sellsword who walked out on a contract", hint: "Might +2 · start with a notched falchion", destination: "wake", journalEntry: "You left the Cinder Company with your pay still owed.") { s in
                    s.origin = "sellsword"; s.raise(.might, by: 2); s.acquire("Notched falchion"); s.mark("main_open")
                },
                Choice(title: "A cutpurse from the Greywater docks", hint: "Finesse +2 · start with 8 extra silver", destination: "wake", journalEntry: "You left Greywater a step ahead of the Wardens, with other people’s silver.") { s in
                    s.origin = "cutpurse"; s.raise(.finesse, by: 2); s.silver += 8; s.mark("main_open")
                },
                Choice(title: "A hedge-scholar who studied bells", hint: "Wits +2 · start with an extra field salve", destination: "wake", journalEntry: "You studied bell-founding until the bells stopped answering.") { s in
                    s.origin = "scholar"; s.raise(.wits, by: 2); s.inventory.append("Field salve"); s.mark("main_open")
                },
                Choice(title: "An oathspeaker whose temple burned", hint: "Presence +2 · start with 2 renown and 1 resolve", destination: "wake", journalEntry: "You still keep oaths for a temple that burned.") { s in
                    s.origin = "oathspeaker"; s.raise(.presence, by: 2); s.renown += 2; s.resolve += 1; s.mark("main_open")
                }
            ]),
        StoryScene(
            id: "wake", chapter: "CHAPTER I · THE CINDER ROAD", title: "The ditch on the Cinder Road",
            body: "You wake in a ditch with ash in your mouth. The cart is on its side. Ham Tully lies a few yards off, and he is not going to get up. The hounds came in the last hour before dawn, the way everyone said they would.\n\nThe crate split when the cart went over. Packed in straw is a bronze bell the size of a child’s head, with a delivery docket nailed to the lid. Two miles east, chimney smoke rises from the village of Emberwick. Black paw-prints lead north across the flats.",
            ambience: "Wind over cinders", choices: [
                Choice(title: "Read the docket and take the bell", hint: "Learn who ordered it, then walk to Emberwick", destination: "village", journalEntry: "The docket read: one bell, cast by Hollin of Greywater, for Keeper Ysolde Marr, Cape Sorrow. Ordered nine days before the Quiet.") { s in s.mark("knows_ysolde") },
                Choice(title: "Bury Ham Tully before you go", hint: "It costs an hour of daylight · gain 1 resolve", destination: "village", journalEntry: "You buried Ham Tully by the Cinder Road and piled ash-stones on him.") { s in s.resolve += 1; s.mark("tully_buried") },
                Choice(title: "Right the cart and salvage Tully’s stores", hint: "Gain 2 supplies", destination: "village", check: StatCheck(.might, 4), journalEntry: "You heaved the cart upright and saved Tully’s stores.") { $0.supplies += 2 },
                Choice(title: "Swing the bell", hint: "See for yourself what the Quiet means", destination: "bell") { _ in }
            ]),
        StoryScene(
            id: "bell", chapter: "CHAPTER I · THE CINDER ROAD", title: "A bell with no voice",
            body: "You swing the bell. The clapper strikes bronze and nothing comes out: no note, no hum, only the jolt of the strike in your wrist. That is the Quiet. You had heard about it. Feeling it is different.\n\nThen, north across the flats, something howls. Whatever the hounds are, they heard something you did not.",
            ambience: "A howl with no echo", choices: [
                Choice(title: "Wait for it in the open", hint: "Fight a cinder hound", destination: "houndBattle", journalEntry: "You waited on the Cinder Road for the thing that answered your bell.") { _ in },
                Choice(title: "Follow the paw-prints north", hint: "Find out where they go", destination: "tracker") { $0.renown += 1 },
                Choice(title: "Wrap the bell and run for Emberwick", hint: "Reach the village before the hound reaches you", destination: "village") { $0.resolve += 1 }
            ]),
        StoryScene(id: "houndBattle", chapter: "ENCOUNTER · ASH FLATS", title: "The cinder hound", body: "It comes out of the ash low and fast: a lean grey dog the size of a calf, with embers caught in its coat that never go out. It does not bark. Nothing out here makes a sound any more except the things that hunt.", ambience: "Paws on hot cinders", choices: []),
        StoryScene(
            id: "village", chapter: "CHAPTER I · THE CINDER ROAD", title: "The Black Shutter",
            body: "Every window in Emberwick is painted black from the inside. Lamplight draws the hounds, the innkeeper Bram Hesk tells you as he bolts the door behind you. He gives you broth for free, because Ham Tully drank here every month for twenty years.\n\n“The bells kept them off,” Bram says. “My grandmother told us so and we laughed at her. Then the bells went dumb, and the light went out at Cape Sorrow the same night, and now look at us.”\n\nHe nods at the ceiling. “The woman upstairs came off that lighthouse. She hasn’t opened her door in a week. I’ve a family from the flats hiding in my cellar. And you’ve got a bell nobody can hear.”",
            ambience: "A bolt sliding home", choices: [
                Choice(title: "Talk to Bram", hint: "He has questions of his own, and answers", destination: "bramTalk") { _ in },
                Choice(title: "Knock on the locked door upstairs", hint: "Talk to the woman who fled the lighthouse", destination: "stranger") { _ in },
                Choice(title: "Go down to the cellar", hint: "Meet the family from the flats", destination: "cellar") { _ in },
                Choice(title: "Ask Bram for the road to Cape Sorrow", hint: "East to the crossroads, then the river", destination: "crossroads", journalEntry: "Bram drew you the road east on the bar with his finger.") { _ in },
                Choice(title: "Leave at first light by the river path", hint: "The direct way to the River Vey", destination: "river") { _ in }
            ]),
        StoryScene(
            id: "stranger", chapter: "CHAPTER I · THE CINDER ROAD", title: "The under-keeper",
            body: "The door opens a hand’s width. The woman behind it wears a lamp-tender’s oilskin and has not slept. She is Orla Fenn, and until eighty nights ago she was under-keeper at Cape Sorrow.\n\n“Ysolde was strange all winter,” she says. “Reading books she borrowed from the Abbey of the Undertow. That last night she sent me down for oil and locked the lamp room behind me. I heard her ring the great bell once. Then nothing. Not the bell, not the sea. The light went out, and every bell on the coast went dumb with it.”\n\nShe looks at the bell in your pack. “She ordered that. I never knew why.”",
            ambience: "Rain on a black window", choices: [
                Choice(title: "Promise to climb the tower and find Ysolde", hint: "Take up the keeper’s errand · gain 1 resolve", destination: "crossroads", journalEntry: "You promised Orla Fenn you would climb Cape Sorrow and find out what happened to Ysolde.") { s in s.resolve += 1; s.mark("keeper_promise"); s.mark("knows_ysolde") },
                Choice(title: "Ask what was in the abbey books", hint: "She does not want to say", destination: "stranger", requirement: Need.notFlag("knows_quiet", "You already know what Ysolde feared"), check: StatCheck(.presence, 4), journalEntry: "Orla admitted Ysolde believed the bells and the beacon were waking something under the Teeth.") { s in s.mark("knows_quiet"); s.mark("knows_ysolde") },
                Choice(title: "Study Ysolde’s tide-table", hint: "Orla kept it · gain the tide-table and 2 resolve", destination: "crossroads", requirement: Need.origin("scholar", "Hedge-scholar"), journalEntry: "Ysolde’s margins matched every festival of bells to a wreck on the Teeth. She had been counting for thirty years.") { s in
                    s.inventory.append("Keeper’s tide-table"); s.resolve += 2; s.mark("knows_ysolde"); s.mark("knows_quiet")
                },
                Choice(title: "Ask about the bell Ysolde ordered", hint: "Orla posted her letters", destination: "orlaBell", requirement: Need.notFlag("heard_orla_bell", "You already asked")) { $0.mark("heard_orla_bell") },
                Choice(title: "Leave her to her door", hint: "Back to the common room", destination: "village") { _ in }
            ]),
        StoryScene(
            id: "cellar", chapter: "CHAPTER I · THE CINDER ROAD", title: "Bram’s cellar",
            body: "The cellar smells of apples and wet ash. A woman named Hessa Crane sits on the grain sacks with her two boys. The hounds took her farm on the flats nine nights ago. Bram feeds them from his own stores, which are running low. His strongbox sits on the shelf above them.\n\n“We need to reach Greywater,” Hessa says. “The Wardens keep the lamps lit there. But the boys can’t cross the flats at night.”",
            ambience: "Water dripping through beams", choices: [
                Choice(title: "Give the Cranes a ration for the road", hint: "Spend 1 supply · gain 2 renown", destination: "crossroads", requirement: Need.supplies(1), journalEntry: "You gave Hessa Crane and her boys food for the road to Greywater.") { s in s.spendSupplies(1); s.renown += 2; s.mark("cellar_shared") },
                Choice(title: "Pick the lock on Bram’s strongbox", hint: "Gain 6 silver · Bram fed you for free", destination: "river", check: StatCheck(.finesse, 4), journalEntry: "You emptied the strongbox of the man who fed you.") { s in s.silver += 6; s.mark("robbed_inn") },
                Choice(title: "Wrench the strongbox open", hint: "Gain 6 silver · tear your hands on the hinges (lose 1 health)", destination: "river", check: StatCheck(.might, 4), journalEntry: "You tore Bram’s strongbox open while his guests watched.") { s in s.silver += 6; s.hurt(1); s.mark("robbed_inn") },
                Choice(title: "Go back upstairs", hint: "Leave them be", destination: "village") { _ in }
            ]),
        StoryScene(
            id: "crossroads", chapter: "CHAPTER I · THE CINDER ROAD", title: "The blank signposts",
            body: "At the crossroads east of Emberwick, someone has hacked every signpost blank. Wreckers do that, Bram said: lost travellers wander into the flats, and the wreckers pick over whatever the hounds leave.\n\nA boy of about ten sits under the posts with a shuttered lantern. He is Pip Venn. His sister Mara went to the old quarry for water two days ago and did not come back. Down the east fork, three scavengers are stripping a cart. One of them is wearing a girl’s blue coat.",
            ambience: "Splintered signboards in the wind", choices: [
                Choice(title: "Go to the quarry for Mara", hint: "Pip says it is an hour north", destination: "hollow") { $0.renown += 1 },
                Choice(title: "Ask Pip the way to the river", hint: "He knows a short cut to the burned bridge", destination: "bridge") { $0.resolve += 1 },
                Choice(title: "Give Pip a ration and move on", hint: "Spend 1 supply; leave him something warm", destination: "chapel", requirement: Need.supplies(1)) { s in s.spendSupplies(1); s.renown += 1 },
                Choice(title: "Take the blue coat off the scavengers", hint: "Fight them for it", destination: "scavengerBattle", journalEntry: "You went after the scavengers at the crossroads.") { _ in },
                Choice(title: "Order the scavengers to drop the coat", hint: "They run without a fight · gain the coat", destination: "hollow", check: StatCheck(.presence, 5), journalEntry: "The scavengers dropped the blue coat and ran.") { s in s.renown += 1; s.inventory.append("Mara’s coat") }
            ]),
        StoryScene(id: "scavengerBattle", chapter: "ENCOUNTER · THE CROSSROADS", title: "Cart-strippers", body: "Their leader is a big man with a door-hinge for a club. He says they found the coat at the quarry, on the ground, and that finders are keepers. The other two circle wide. They have done this before.", ambience: "Boots on gravel", choices: []),
        StoryScene(
            id: "bramTalk", chapter: "CHAPTER I · THE CINDER ROAD", title: "Bram Hesk",
            body: "Bram wipes the same cup he has been wiping since you came in. He is a heavy man with a burn scar up one forearm, and he talks the way innkeepers do, as if every question has been asked a hundred times and he still does not mind.\n\n“Ask, then,” he says. “Nobody else comes through any more.”",
            ambience: "A cup turning in a cloth", choices: [
                Choice(title: "“What are the hounds?”", hint: "Ask about the things on the flats", destination: "bramHounds", requirement: Need.notFlag("heard_hounds", "You already asked")) { $0.mark("heard_hounds") },
                Choice(title: "“What happened the night of the Quiet?”", hint: "Ask what he saw", destination: "bramQuiet", requirement: Need.notFlag("heard_quiet_night", "You already asked")) { $0.mark("heard_quiet_night") },
                Choice(title: "“Tell me about Ham Tully.”", hint: "Ask about the carter", destination: "bramTully", requirement: Need.notFlag("heard_tully", "You already asked")) { $0.mark("heard_tully") },
                Choice(title: "Finish your broth", hint: "Back to the common room", destination: "village") { _ in }
            ]),
        StoryScene(
            id: "bramHounds", chapter: "CHAPTER I · THE CINDER ROAD", title: "Bram Hesk",
            body: "“Grey. Big as a calf. Coals in the coat that never burn out,” Bram says. “They don’t bark. They don’t eat all of what they kill. And they won’t cross running water, which is why we burned our own bridge.”\n\nHe sets the cup down. “My grandmother said they came once a lifetime, whenever some fool let the coast bells go quiet for a winter. Bells keep them off. Light draws them in. We laughed at her. I’d give a lot to apologise.”",
            ambience: "A cup set down hard", choices: [
                Choice(title: "Ask him something else", hint: "Back to Bram", destination: "bramTalk") { _ in }
            ]),
        StoryScene(
            id: "bramQuiet", chapter: "CHAPTER I · THE CINDER ROAD", title: "Bram Hesk",
            body: "“Harvest-end. The whole village was out for the bell-fair, every bell in Emberwick going at once, the way we do.” He stops wiping. “Then the chapel bell went dumb in the middle of a swing. Then the rest. You could see the ropes jerk and hear nothing at all.\n\n“Out east, the Cape Sorrow light went out the same moment. Like a hand closed over it. The hounds came over the flats three nights later.”",
            ambience: "The fire settling", choices: [
                Choice(title: "Ask him something else", hint: "Back to Bram", destination: "bramTalk") { _ in }
            ]),
        StoryScene(
            id: "bramTully", chapter: "CHAPTER I · THE CINDER ROAD", title: "Bram Hesk",
            body: "“Twenty years Ham came through with his cart. Paid for his ale in news.” Bram looks at the shape in your pack. “Last time, he told me the keeper had paid him double to fetch that out of Greywater. She’d sent three letters asking where it was. Said it was late.”\n\nHe shakes his head. “Late for what, I asked. He didn’t know. Now he won’t.”",
            ambience: "Rain finding the chimney", choices: [
                Choice(title: "Ask him something else", hint: "Back to Bram", destination: "bramTalk") { _ in }
            ]),
        StoryScene(
            id: "orlaBell", chapter: "CHAPTER I · THE CINDER ROAD", title: "The under-keeper",
            body: "“She wrote to Hollin the founder all summer,” Orla says. “Sheets and sheets of numbers. I carried the letters down to the carter myself.” She almost smiles. “Once, at supper, she said she had found the right note at last. She said it like a girl.\n\n“Then the bell didn’t come. And didn’t come. And she stopped sleeping, and started taking the clappers out of the tower bells to look at them.”",
            ambience: "A candle guttering", choices: [
                Choice(title: "Ask her something else", hint: "Back to Orla", destination: "stranger") { _ in }
            ])
    ]

    // MARK: Chapter II

    static let chapterTwo: [StoryScene] = [
        StoryScene(
            id: "river", chapter: "CHAPTER II · THE RIVER VEY", title: "The river crossing",
            body: "The Vey runs fast and brown between steep banks. Emberwick burned its own bridge the week after the Quiet. Hounds will not swim, and the village wanted water between itself and the flats.\n\nNow there are three ways over: Garran’s ferry, the ford at low water, and the one blackened beam left of the bridge. Garran sits in his boat with his hand out. “One ration or three silver,” he says. “Prices went up when the world ended.”",
            ambience: "Fast brown water", choices: [
                Choice(title: "Pay Garran a ration", hint: "Spend 1 supply to cross", destination: "ferry", requirement: Need.supplies(1)) { s in s.spendSupplies(1) },
                Choice(title: "Pay Garran three silver", hint: "Spend 3 silver to cross", destination: "ferry", requirement: Need.silver(3)) { s in s.silver -= 3 },
                Choice(title: "Wade the ford", hint: "Free, cold, and rising", destination: "riverbed", journalEntry: "You chose the ford over Garran’s price.") { _ in },
                Choice(title: "Walk upstream to the burned bridge", hint: "A free-company sentry guards it", destination: "bridge") { _ in },
                Choice(title: "Visit the chapel on the bank", hint: "Someone is ringing a bell that makes no sound", destination: "chapel") { _ in }
            ]),
        StoryScene(
            id: "riverbed", chapter: "CHAPTER II · THE RIVER VEY", title: "The ford",
            body: "At low water the ford is waist-deep and full of wreckage from the burned bridge. A courier’s cart went over here not long ago. Its satchel is pinned under a charred beam, and the water is climbing your ribs.",
            ambience: "Current over stones", choices: [
                Choice(title: "Heave the beam and free the satchel", hint: "Gain 6 silver", destination: "bridge", check: StatCheck(.might, 4), journalEntry: "You pulled a drowned courier’s satchel out of the Vey.") { $0.silver += 6 },
                Choice(title: "Dig the satchel out from underneath", hint: "Gain 6 silver · the cold costs 1 health", destination: "bridge", check: StatCheck(.finesse, 4), journalEntry: "You dug a drowned courier’s satchel out of the Vey.") { s in s.silver += 6; s.hurt(1) },
                Choice(title: "Leave it and keep your footing", hint: "Reach the far bank · gain 1 resolve", destination: "marsh", journalEntry: "You left the courier’s satchel to the river.") { $0.resolve += 1 },
                Choice(title: "Push for the deep channel", hint: "Shorter, if the current lets you", destination: "deathFord") { _ in }
            ]),
        StoryScene(
            id: "ferry", chapter: "CHAPTER II · THE RIVER VEY", title: "Garran’s ferry",
            body: "Garran rows without looking at the water. Halfway over he asks your business, and when you tell him he grunts. “I rowed the keeper across in the autumn. Ysolde Marr. She had a crate of books with the abbey’s seal on them, and she held it like it might bite.”\n\nDownstream, on Gull Isle, a schoolhouse stands on a mudbank with the tide coming in around it. Someone on the roof is waving a red flag.",
            ambience: "Oars in fast water", choices: [
                Choice(title: "Make Garran put in at Gull Isle", hint: "Find out who is waving", destination: "drownedIsle", journalEntry: "Garran rowed you to Gull Isle, complaining the whole way.") { s in s.mark("knows_ysolde") },
                Choice(title: "Stay on course for the east bank", hint: "Someone else will see the flag", destination: "marsh") { s in s.mark("knows_ysolde"); s.supplies += 1 }
            ]),
        StoryScene(
            id: "hollow", chapter: "CHAPTER II · THE RIVER VEY", title: "The old quarry",
            body: "The quarry is a white bowl cut into the hillside, with a cistern at the bottom and a pump-house above it. Hound tracks cross the floor in every direction. You find Mara Venn on the pump-house roof, where she has been for two days, with a pail, a stick, and no coat.\n\n“They come at dusk to drink,” she says, very calm. “Then they go into the far cut, where the bells are. I counted forty-one bells going in.” She has scratched the tallies into the roof tiles. “I counted the hounds, too. There are more every night.”",
            ambience: "Wind across cut stone", choices: [
                Choice(title: "Take Mara back to her brother", hint: "Pip is waiting on the river road · gain 2 renown", destination: "chapel", journalEntry: "You walked Mara Venn back to her brother.") { s in s.renown += 2; s.mark("mara_reunited") },
                Choice(title: "Let her stay and keep count for the Wardens", hint: "Gain her tallies and 1 resolve · Pip waits alone", destination: "chapel", journalEntry: "Mara Venn stayed at the quarry to count hounds for the Greywater Wardens.") { s in s.resolve += 1; s.inventory.append("Mara’s tallies"); s.mark("mara_below") }
            ]),
        StoryScene(
            id: "chapel", chapter: "CHAPTER II · THE RIVER VEY", title: "The chapel at Vey Crossing",
            body: "The chapel stands on the west bank where the bridge used to meet it. Its bell hangs in a frame by the door, and a young woman in a lamp-tender’s apron is ringing it. It makes no sound. She rings it anyway, every hour, the way she was taught.\n\nHer name is Nessa. She was Ysolde Marr’s apprentice for six years, until Ysolde sent her away a month before the Quiet without saying why. “If I stop,” she says, “then I’ve agreed it’s over.”\n\nShe sees the bell in your pack and lets go of the rope.",
            ambience: "A bell rope creaking", choices: [
                Choice(title: "Lay a hand on the bell-frame", hint: "Its oath still holds", destination: "oathChapel", requirement: Need.all(Need.origin("oathspeaker", "Oathspeaker"), Need.notFlag("chapel_blessed", "The rite is spoken"))) { _ in },
                Choice(title: "Ask Nessa to come east with you", hint: "Nessa joins you · +1 guard and stronger ember arts in combat", destination: "pilgrimRoad", journalEntry: "Nessa left the chapel bell and came with you.") { s in s.resolve += 1; s.recruit("Nessa"); s.bond("Nessa", 1) },
                Choice(title: "Ask what Ysolde was afraid of", hint: "Nessa read over her shoulder", destination: "chapel", requirement: Need.notFlag("knows_quiet", "You already know what Ysolde feared"), journalEntry: "Nessa said Ysolde found an abbey record: the Teeth are not rocks, and the bells and the beacon were waking what they belong to.") { s in s.resolve += 1; s.mark("knows_quiet") },
                Choice(title: "Copy the chapel’s bell-hymn", hint: "The Undertow sisters sing it in place of bells · gain the choir’s note", destination: "chapel", requirement: Need.notFlag("hymn_copied", "You already copied it"), check: StatCheck(.wits, 4), journalEntry: "You copied the old bell-hymn from the chapel wall.") { s in s.inventory.append("Choir’s note"); s.mark("hymn_copied") },
                Choice(title: "Ask about her six years at the light", hint: "She has not talked about it to anyone", destination: "nessaPast", requirement: Need.notFlag("heard_nessa", "You already asked")) { $0.mark("heard_nessa") },
                Choice(title: "Go down to the river", hint: "Find a way across", destination: "river") { _ in }
            ]),
        StoryScene(
            id: "bridge", chapter: "CHAPTER II · THE RIVER VEY", title: "The burned bridge",
            body: "One blackened beam still spans the Vey. At the far end a sentry sits behind a barricade with a crossbow across his knees. He wears the faded red sash of the Cinder Company, a free company that hires out to whoever pays, and Emberwick pays him to shoot anything with four legs that tries the beam.\n\nHe watches you, deciding how many legs you have.",
            ambience: "Water under charred timber", choices: [
                Choice(title: "Walk the beam", hint: "Keep your balance · gain 1 resolve", destination: "coastRoad") { $0.resolve += 1 },
                Choice(title: "Share a ration with the sentry", hint: "Spend 1 supply · he walks you through the marsh", destination: "marsh", requirement: Need.supplies(1)) { s in s.spendSupplies(1); s.renown += 1 },
                Choice(title: "Give the Cinder Company’s call-sign", hint: "The sentry was your sergeant · gain 2 supplies and company lamellar", destination: "coastRoad", requirement: Need.origin("sellsword", "Sellsword"), journalEntry: "Your old sergeant let you across, paid you some of what the company owed, and asked no questions.") { s in
                    s.supplies += 2; s.acquire("Company lamellar")
                },
                Choice(title: "Talk him into lowering the rope bridge", hint: "Gain 1 renown and keep dry", destination: "coastRoad", check: StatCheck(.presence, 4), journalEntry: "You talked the Cinder Company sentry into letting down his rope bridge.") { $0.renown += 1 },
                Choice(title: "Run the beam before he can aim", hint: "He looks half asleep", destination: "deathBridge") { _ in }
            ]),
        StoryScene(
            id: "pilgrimRoad", chapter: "CHAPTER II · THE RIVER VEY", title: "The old lamp-men",
            body: "Nessa talks as you walk: the oil, the wicks, the smell of the lamp room at midnight. At a roadside shrine east of the river, three old men are tending a fire. They kept the lamp at Cape Sorrow before Ysolde did, and they have known her for forty years.\n\nThey will tell you how to get into the tower, they say, if you can tell them what a beacon is for. They have argued about it all winter and come to blows twice.",
            ambience: "A shrine fire in the rain", choices: [
                Choice(title: "Say it is for everyone", hint: "Gain 2 renown; Nessa trusts your answer", destination: "coastRoad", journalEntry: "You told the old lamp-men that a light belongs to everyone.") { s in s.renown += 2; s.bond("Nessa", 1) },
                Choice(title: "Say it is for the people you can reach", hint: "Gain 2 resolve; accept a harder truth", destination: "coastRoad", journalEntry: "You told the old lamp-men a light is for whoever it can reach.") { s in s.resolve += 2; s.bond("Nessa", 1) },
                Choice(title: "Say it is for whoever pays for the oil", hint: "Gain 5 silver from their shrine box; Nessa will remember", destination: "coastRoad", journalEntry: "You told the lamp-men the truth about oil, and took their silver.") { s in s.silver += 5; s.mark("nessa_doubts"); s.bond("Nessa", -2) }
            ]),
        StoryScene(
            id: "drownedIsle", chapter: "CHAPTER II · THE RIVER VEY", title: "Gull Isle",
            body: "The schoolhouse on Gull Isle is cut off by the spring tide. Its teacher, Ada Thorne, brought eleven children here when the hounds reached the shore, because hounds will not cross water. It worked for eighty nights. Now the water is coming up through the floorboards.\n\n“We need a line to the bank,” she says. “And we need it within the hour.”",
            ambience: "Water knocking at chalkboards", choices: [
                Choice(title: "Build a rope crossing", hint: "Lose 1 health; save the children and gain 3 renown", destination: "marsh", journalEntry: "You rigged a rope line from Gull Isle to the bank.") { s in s.hurt(1); s.renown += 3; s.mark("isle_saved") },
                Choice(title: "Carry the children across on your back", hint: "No rope needed · save them all and gain 3 renown", destination: "marsh", check: StatCheck(.might, 5), journalEntry: "You carried every child off Gull Isle, two at a time.") { s in s.renown += 3; s.mark("isle_saved") },
                Choice(title: "Leave Ada your supplies and Garran’s boat", hint: "Spend 2 supplies; she gives you her signal flags", destination: "marsh", requirement: Need.supplies(2), journalEntry: "You left Ada Thorne food and the boat, and walked the rest.") { s in s.spendSupplies(2); s.inventory.append("Signal flags"); s.resolve += 2; s.mark("isle_saved") },
                Choice(title: "Take the signal flags and go", hint: "Gain the flags and 3 silver · the children stay behind", destination: "marsh", journalEntry: "You took Ada Thorne’s flags and left Gull Isle to the tide.") { s in s.inventory.append("Signal flags"); s.silver += 3; s.renown = max(0, s.renown - 2); s.mark("isle_abandoned"); s.bond("Nessa", -3) }
            ]),
        StoryScene(
            id: "nessaPast", chapter: "CHAPTER II · THE RIVER VEY", title: "Nessa",
            body: "Nessa sits on the chapel step with the bell rope across her knees. She was born on Gull Isle, she says. Her father’s boat went onto the Teeth when she was nine, on a festival night, with every bell on the coast ringing.\n\n“Ysolde came down to the beach the next morning and took me home with her. Taught me wicks and lenses and tides. Six years.” She turns the rope in her hands. “Then one morning she said I was done, and put me on Garran’s ferry with a month’s pay. I thought I’d failed her. I think now she was getting me out of the way.”",
            ambience: "A bell rope creaking", choices: [
                Choice(title: "“She was protecting you.”", hint: "Gain 1 resolve · Nessa will remember you said it", destination: "chapel", journalEntry: "You told Nessa that Ysolde sent her away to protect her.") { s in s.resolve += 1; s.mark("nessa_comforted"); s.bond("Nessa", 1) },
                Choice(title: "“Then let’s go and ask her.”", hint: "Gain 1 renown", destination: "chapel", journalEntry: "You told Nessa you would put the question to Ysolde yourself.") { $0.renown += 1 }
            ])
    ]

    // MARK: Chapter III

    static let chapterThree: [StoryScene] = [
        StoryScene(
            id: "marsh", chapter: "CHAPTER III · CAPE SORROW", title: "The red marsh",
            body: "East of the Vey the road sinks into the red marsh, where iron in the water stains the reeds the colour of rust. A marsh guide named Yarrow, thin and sun-blackened, offers to walk you through for nothing. Her village is out here, and she wants someone from outside to see it.\n\nOff the path, something with hooked limbs is dragging a deer into the water.",
            ambience: "Reeds bowing together", choices: [
                Choice(title: "Follow Yarrow to her village", hint: "A stilt village with its lamps put out", destination: "reedVillage") { $0.renown += 1 },
                Choice(title: "Ask Yarrow for the fastest path to the coast", hint: "Skip the village · gain 1 resolve", destination: "coastRoad") { $0.resolve += 1 },
                Choice(title: "Go after the hooked thing", hint: "Fight the mire-stalker for marsh steel", destination: "mireStalkerBattle", journalEntry: "You followed the mire-stalker into the reeds.") { _ in }
            ]),
        StoryScene(id: "mireStalkerBattle", chapter: "ENCOUNTER · RED MARSH", title: "Eyes under the reeds", body: "A mire-stalker rises where the path should be: a long, hooked, many-jointed thing that the marsh folk say was here long before the hounds. It blocks the only dry ground.", ambience: "Water pulled through roots", choices: []),
        StoryScene(
            id: "reedVillage", chapter: "CHAPTER III · CAPE SORROW", title: "The village on stilts",
            body: "Yarrow’s village is twenty houses on stilts. Its lamps have been dark since the Quiet by order of Elder Mott, who has watched the hounds come to the marsh edge every night to stare across the water at the windows.\n\nThe younger fishers want one lamp lit, so the boats still out past the Teeth can find their way home. Mott says a lamp will bring the hounds into the reeds. Both of them are probably right.",
            ambience: "Stilts creaking in water", choices: [
                Choice(title: "Help the fishers light one lamp", hint: "Gain 2 renown and a flask of reed oil", destination: "coastRoad", journalEntry: "You helped the stilt village light one lamp for its boats.") { s in s.renown += 2; s.inventory.append("Reed oil"); s.mark("reed_lit"); s.bond("Nessa", 1) },
                Choice(title: "Back Elder Mott and keep the village dark", hint: "Gain 2 resolve and 1 supply", destination: "coastRoad", journalEntry: "You backed Elder Mott, and the stilt village stayed dark.") { s in s.resolve += 2; s.supplies += 1; s.mark("reed_silent"); s.bond("Nessa", -1) },
                Choice(title: "Swear the fishers’ boat oath", hint: "An oath older than any temple", destination: "oathFishers", requirement: Need.all(Need.origin("oathspeaker", "Oathspeaker"), Need.notFlag("fishers_sworn", "You already swore it"))) { _ in }
            ]),
        StoryScene(
            id: "tracker", chapter: "CHAPTER III · CAPE SORROW", title: "The hound-hunter",
            body: "The tracks lead to a woman crouched over a dead hound with a skinning knife. She wears Warden grey under a hunter’s coat and calls herself Wren Calloway. The Greywater Wardens pay her to find out where the hounds come from.\n\n“They den in old quarries and sea caves,” she says. “And they carry bells there. Every bell that fell or was thrown down since the Quiet, they drag off and bury, like a dog with a bone it hates.” She looks at the bulge in your pack. “Keep that wrapped.”",
            ambience: "A knife on a whetstone", choices: [
                Choice(title: "Help her search the nearest den", hint: "An old limekiln, an hour north", destination: "signalNest", journalEntry: "You went with Wren Calloway to a hound den.") { _ in },
                Choice(title: "Walk with her to the coast", hint: "She knows a hound-free road · gain 1 renown and 1 resolve", destination: "coastRoad") { s in s.renown += 1; s.resolve += 1 },
                Choice(title: "Buy her map of the dens and old roads", hint: "Spend 2 silver · learn the way to the Highmoor barrows", destination: "crossroads", requirement: Need.silver(2), journalEntry: "Wren sold you her map. The Highmoor barrows were marked in red.") { s in s.silver -= 2; s.supplies += 1; s.mark("knows_barrows") }
            ]),
        StoryScene(
            id: "signalNest", chapter: "CHAPTER III · CAPE SORROW", title: "The hound den",
            body: "Wren leads you to a fold in the flats where an old limekiln has fallen in. The smell reaches you first. Inside, among gnawed bones, dozens of bells lie half-buried in the ash: chapel bells, ship’s bells, sheep bells, one town bell too heavy for a single hound to have moved. Three hounds sleep on top of them.\n\nNear the entrance lies a small hand-bell stamped with a lamp over a wave, the seal of Cape Sorrow. “The keeper’s own,” Wren whispers. “They carry them for miles.”",
            ambience: "Breathing in the dark", choices: [
                Choice(title: "Creep in and take the keeper’s bell", hint: "Gain the keeper’s bell and 2 renown", destination: "crossroads", check: StatCheck(.finesse, 4), journalEntry: "You stole the keeper’s bell from under three sleeping hounds.") { s in s.inventory.append("Keeper’s bell"); s.renown += 2 },
                Choice(title: "Lure the hounds out with a ration", hint: "Spend 1 supply · Wren grabs the keeper’s bell", destination: "crossroads", requirement: Need.supplies(1), journalEntry: "You drew the hounds off with meat while Wren took the keeper’s bell.") { s in s.spendSupplies(1); s.inventory.append("Keeper’s bell"); s.mark("stormbird_spared") },
                Choice(title: "Back away and leave the den alone", hint: "Gain 2 resolve", destination: "crossroads", journalEntry: "You left the hound den undisturbed.") { s in s.resolve += 2 },
                Choice(title: "Drag out the town bell as well", hint: "Some village would pay well to have it back", destination: "deathDen") { _ in }
            ]),
        StoryScene(
            id: "coastRoad", chapter: "CHAPTER III · CAPE SORROW", title: "The road of small fires",
            body: "The coast road runs along the cliffs toward Cape Sorrow. People have set bowls of fire along it every hundred paces, the only lights anyone here still dares: fishers, refugees from the flats, families waiting for boats that went out before the Quiet. Every fire faces the dark lighthouse.\n\nAbove the road stands the Waymark Stone, carved with every road in the country. From there the whole coast is open to you. Down in the dunes, something large is rooting through a camp.",
            ambience: "Small fires in the rain", choices: [
                Choice(title: "Climb to the Waymark Stone", hint: "Open the road map · travel freely to every region", destination: "waymark", journalEntry: "You climbed to the Waymark Stone and saw the whole country.") { s in s.mark("waymark_found") },
                Choice(title: "Enter the walled port of Greywater", hint: "The town that kept its lamps lit", destination: "greywater", journalEntry: "You came to Greywater.") { _ in },
                Choice(title: "Visit the Lantern Market", hint: "Trade silver for survival gear", destination: "market") { _ in },
                Choice(title: "See what is in the dunes", hint: "Protect the people on the road", destination: "beast") { _ in },
                Choice(title: "Climb down to the sea caves", hint: "Families shelter there from the hounds", destination: "seaCaves", journalEntry: "You climbed down to the sea caves.") { _ in },
                Choice(title: "Tend the bowls and walk on to Cape Sorrow", hint: "Arrive late, but leave no fire dark · a night passes", destination: "lighthouse") { s in s.renown += 2; s.passNight() },
                Choice(title: "Share a Warden patrol’s fire", hint: "Needs Tithe Warden standing 3 · gain 2 supplies", destination: "coastRoad", requirement: Need.all(Need.rep(.wardens, 3), Need.notFlag("warden_rations", "They have shared what they can"))) { s in s.supplies += 2; s.mark("warden_rations") },
                Choice(title: "Take Iven’s boat to the abbey", hint: "Needs red-sailed crew standing 3", destination: "abbey", requirement: Need.rep(.crew, 3), journalEntry: "Iven’s crew rowed you out to the Abbey of the Undertow.") { _ in }
            ]),
        StoryScene(
            id: "seaCaves", chapter: "CHAPTER III · CAPE SORROW", title: "The sea caves",
            body: "Under the cliff, the caves shelter four families and a cracked signal lamp. Hound tracks come in from the beach and stop at a wall of driftwood the families have built across the mouth. Their lamp oil is nearly gone.\n\nA smugglers’ shaft runs from the back of the cave up toward the lighthouse headland.",
            ambience: "Tide booming in stone", choices: [
                Choice(title: "Give the families a ration", hint: "Spend 1 supply · gain 3 renown and a cliff guide", destination: "caveRefuge", requirement: Need.supplies(1), journalEntry: "You shared a ration in the sea caves.") { s in s.spendSupplies(1); s.renown += 3; s.mark("caves_fed") },
                Choice(title: "Take the smugglers’ shaft", hint: "Faster · gain 1 resolve", destination: "caveRefuge", journalEntry: "You took the fastest way to the lighthouse.") { $0.resolve += 1 }
            ]),
        StoryScene(
            id: "caveRefuge", chapter: "CHAPTER III · CAPE SORROW", title: "The refuge ledger",
            body: "Before you go, the oldest woman in the caves, a net-mender called Grandmother Iles, opens a ledger. Every boat that left this coast is in it, and every one that came back. Three were still at sea the night the light went out. Their lines are blank.\n\nShe asks whether you will light the beacon for them.",
            ambience: "Pages turning by a weak lamp", choices: [
                Choice(title: "Promise the light to the three ships", hint: "Gain 2 renown and the ledger", destination: "lighthouse", journalEntry: "You promised Grandmother Iles the light would be for the three lost ships.") { s in s.renown += 2; s.inventory.append("Refuge ledger") },
                Choice(title: "Promise only that you will try", hint: "Gain 2 resolve; keep your vow narrow", destination: "lighthouse", journalEntry: "You promised Grandmother Iles only that you would try.") { $0.resolve += 2 }
            ]),
        StoryScene(
            id: "market", chapter: "CHAPTER III · CAPE SORROW", title: "The Lantern Market",
            body: "Under patched sails on the cliff road, the market sells what the coast can spare: salvage sharpened into blades, boiled leather, salves, and hound-bane charms that do not work. The armorer, a broad woman called Dagny, watches the dunes from behind a rack of rust-bright weapons. Her purse hangs loose at her belt.",
            ambience: "Coins on a wooden counter", choices: [
                Choice(title: "Watch the children at the salve stall", hint: "They are working the pilgrims, badly", destination: "cutUrchins", requirement: Need.origin("cutpurse", "Cutpurse")) { _ in },
                Shop.buy("Pilgrim’s cudgel", returnTo: "market"),
                Shop.buy("Harpoon spear", returnTo: "market"),
                Shop.buy("Bellhammer", returnTo: "market"),
                Shop.buy("Tideglass sabre", returnTo: "market"),
                Shop.buy("Boiled leather jerkin", returnTo: "market"),
                Shop.buy("Oilskin lamellar", returnTo: "market"),
                Shop.salves(1, price: 2, returnTo: "market"),
                Shop.supplies(2, price: 3, returnTo: "market"),
                Choice(title: "Lift Dagny’s purse", hint: "Gain 8 silver · she will not forget your face", destination: "coastRoad", requirement: Need.origin("cutpurse", "Cutpurse"), check: StatCheck(.finesse, 5), journalEntry: "You robbed Dagny the armorer.") { s in s.silver += 8; s.mark("robbed_armorer") },
                Choice(title: "Ask Dagny about the thing in the dunes", hint: "Learn where to hit it", destination: "beast") { $0.renown += 1 },
                Choice(title: "Play knives with the sailors", hint: "A wager on a steady hand", destination: "wager") { _ in },
                Choice(title: "Leave the market", hint: "Return to the coast road", destination: "coastRoad") { _ in }
            ]),
        StoryScene(
            id: "beast", chapter: "CHAPTER III · CAPE SORROW", title: "The saltback",
            body: "The thing in the dunes is an old saltback: boar-shaped, barnacled, and blind. The hounds drove it up off the beach, and now it is rooting through a refugee camp, overturning fire bowls. Dagny told you the plates on its shoulder are thick, and its belly is not.",
            ambience: "Sand scraping on shell", choices: [
                Choice(title: "Draw your weapon and strike low", hint: "Enter combat; weapon and armour matter", destination: "saltbackBattle", journalEntry: "You faced the saltback in the dunes.") { _ in },
                Choice(title: "Throw a ration away from the camp", hint: "Spend 1 supply and lead it off safely", destination: "armorer", requirement: Need.supplies(1)) { s in s.spendSupplies(1); s.renown += 2 },
                Choice(title: "Rally the camp to drive it off", hint: "Shout them into a line with torches", destination: "armorer", check: StatCheck(.presence, 4), journalEntry: "The camp drove the saltback off together.") { s in s.resolve += 1; s.renown += 2 }
            ]),
        StoryScene(id: "saltbackBattle", chapter: "ENCOUNTER · DUNES", title: "The saltback charges", body: "Its plated shoulder lowers. There is no safe way back to the road until it yields.", ambience: "Shell scraping over sand", choices: []),
        StoryScene(
            id: "armorer", chapter: "CHAPTER III · CAPE SORROW", title: "A debt of iron",
            body: "When the saltback is gone, the camp gathers up its fire bowls. Dagny has walked down from the market to watch. She presses a small brass scale into your palm, the kind lamp-men use to weigh oil.\n\n“Ysolde bought her wicks from me for thirty years,” she says. “Whatever you find up there, weigh it before you act on it.”",
            ambience: "Fire bowls relit one by one", choices: [
                Choice(title: "Keep the brass scale", hint: "Gain a keepsake and 1 resolve", destination: "coastRoad") { s in s.inventory.append("Brass balance"); s.resolve += 1 },
                Choice(title: "Give the scale to the camp’s children", hint: "Gain 2 renown", destination: "coastRoad") { $0.renown += 2 }
            ]),
        StoryScene(
            id: "wager", chapter: "CHAPTER III · CAPE SORROW", title: "Knives in a saucer",
            body: "Three sailors sit around a cracked saucer. The game is simple: flick your knife into the saucer, keep your nerve, and do not blink when the table shudders in the wind.",
            ambience: "Laughter under canvas", choices: [
                Choice(title: "Show them a steady hand", hint: "Win 5 silver", destination: "market", requirement: Need.notFlag("wager_won", "The sailors will not play you again"), check: StatCheck(.finesse, 5), journalEntry: "You won at knives.") { s in s.silver += 5; s.mark("wager_won") },
                Choice(title: "Call it a fool’s game", hint: "Leave with your coins and your pride", destination: "market") { $0.resolve += 1 }
            ]),
        StoryScene(
            id: "lighthouse", chapter: "CHAPTER III · CAPE SORROW", title: "Cape Sorrow",
            body: "The lighthouse stands on a black headland above the Teeth, the reef that has broken more ships than anyone has counted. Its lamp room is dark. The tower door is barred from the inside and has been for eighty nights.\n\nThere are other ways up. The semaphore tower on the next headland used to talk to the lamp room every night. Smugglers camp in the cove below and know the cliff. A tide door under the headland reaches the tower cellars when the water is out. And the outside ladder to the lens gallery still hangs from the rail, if you trust it in this wind.",
            ambience: "Storm at the glass", choices: [
                Choice(title: "Go to the semaphore tower", hint: "It has half fallen down the cliff", destination: "tower") { $0.resolve += 1 },
                Choice(title: "Climb down to the smugglers’ cove", hint: "Trade words instead of steel", destination: "smugglers") { $0.renown += 1 },
                Choice(title: "Wait for low tide at the tide door", hint: "Spend 1 supply waiting · a sure way in", destination: "vault", requirement: Need.supplies(1)) { s in s.spendSupplies(1) },
                Choice(title: "Climb the outside ladder", hint: "Risk the height to reach the lens gallery", destination: "gallery") { _ in },
                Choice(title: "Signal the Ash Union crews", hint: "Union dockers haul oil up the cliff · gain 2 supplies and 2 renown", destination: "stair", requirement: Need.flag("sided_union", "Requires the Ash Union’s favour"), journalEntry: "The Ash Union broke the tower door and hauled oil up for you.") { s in s.supplies += 2; s.renown += 2 },
                Choice(title: "Let the Tithe Wardens take the door", hint: "A Warden column breaks it for you · gain 2 resolve", destination: "stair", requirement: Need.flag("sided_wardens", "Requires the Tithe Wardens’ favour"), journalEntry: "Tithe Wardens broke the tower door and marched you to the stair.") { $0.resolve += 2 },
                Choice(title: "Bring the miners’ coal up the cliff", hint: "Iron Hollow carts and crowbars arrive · gain 3 supplies", destination: "stair", requirement: Need.flag("miners_free", "Requires the free miners of Iron Hollow"), journalEntry: "Iron Hollow’s free miners pried the door and brought coal for the beacon.") { s in s.supplies += 3 },
                Choice(title: "Let the abbey sisters sing you up the stair", hint: "Needs Undertow abbey standing 3 · they teach you their oldest note on the way", destination: "stair", requirement: Need.rep(.abbey, 3), journalEntry: "The Undertow sisters sang the tower door open and taught you the sleeping note on the stair.") { s in s.mark("knows_lullaby"); s.mark("knows_quiet") },
                Choice(title: "Free-climb the headland to the lamp room", hint: "No ladder, no rope, no waiting", destination: "deathCliff") { _ in },
                Choice(title: "Return to the Waymark Stone", hint: "You are not ready. The beacon will wait", destination: "waymark") { _ in }
            ]),
        StoryScene(
            id: "gallery", chapter: "CHAPTER III · CAPE SORROW", title: "The lens gallery",
            body: "The ladder takes you up the tower’s seaward face to the lens gallery. Through salt-crusted glass you can see the great lens in its brass cradle. Its shutters can split one beam into many, each turned by its own wheel. The gallery door is not barred. Ysolde never expected anyone to come this way.",
            ambience: "Wind through brass teeth", choices: [
                Choice(title: "Work out how the shutters turn", hint: "Gain 2 resolve", destination: "lensWorkshop") { $0.resolve += 2 },
                Choice(title: "Tie a rag to the rail for the coast to see", hint: "Gain 2 renown · let the fires know someone is up here", destination: "lensWorkshop") { $0.renown += 2 }
            ]),
        StoryScene(
            id: "tower", chapter: "CHAPTER III · CAPE SORROW", title: "The semaphore tower",
            body: "The semaphore tower on the next headland has half fallen down the cliff. Its signalman, Coll Brennick, is pinned under a fallen spar at the base, alive and very thirsty. Cinder hounds circle the rubble, waiting for him to stop moving.\n\n“Get me out,” he says, “and I’ll show you the keeper’s signal book. Ysolde and I talked every night by lamp and arm. Until the night she stopped.”",
            ambience: "Semaphore arms creaking", choices: [
                Choice(title: "Break the semaphore code", hint: "The arms still hold the last message", destination: "scholarCode", requirement: Need.all(Need.origin("scholar", "Hedge-scholar"), Need.notFlag("code_read", "You know the code"))) { _ in },
                Choice(title: "Work the spar loose bit by bit", hint: "Slow, but the hounds keep their distance · gain 2 renown", destination: "relayRoom", journalEntry: "You dug Coll Brennick out from under his tower.") { $0.renown += 2 },
                Choice(title: "Heave the spar off in one go", hint: "Gain 2 renown and 1 supply from Coll’s stores", destination: "relayRoom", check: StatCheck(.might, 5), journalEntry: "You threw the spar off Coll Brennick in one heave.") { s in s.renown += 2; s.supplies += 1 },
                Choice(title: "Drive off the hounds first", hint: "Fight the pack-mother for a rare trinket", destination: "wireWraithBattle", journalEntry: "You stood between the hounds and the semaphore tower.") { _ in }
            ]),
        StoryScene(id: "wireWraithBattle", chapter: "ENCOUNTER · SEMAPHORE TOWER", title: "The pack-mother", body: "The biggest hound you have ever seen comes over the rubble: grey-muzzled, scarred, with embers burning deep in her coat. The others fall back to let her through.", ambience: "Embers in the wind", choices: []),
        StoryScene(
            id: "smugglers", chapter: "CHAPTER III · CAPE SORROW", title: "The red-sailed captain",
            body: "Captain Iven listens without laughing. His crew have been stealing lamp oil from Greywater to keep the families in the sea caves warm. He knows the cliff path to the lamp room, and he will give you the path and the oil, but only if you promise the beam will never lead Warden ships to the caves.",
            ambience: "Canvas snapping", choices: [
                Choice(title: "Give the captain your word", hint: "Win a difficult ally and hear the crew’s story", destination: "captainsLog") { s in s.resolve += 1; s.renown += 1 },
                Choice(title: "Demand the oil for the whole coast", hint: "Choose duty over trust · gain 2 supplies", destination: "captainsLog") { $0.supplies += 2 },
                Choice(title: "Swear a binding oath on the tide", hint: "The crew will follow you anywhere · gain 3 renown", destination: "captainsLog", requirement: Need.origin("oathspeaker", "Oathspeaker"), journalEntry: "You swore an oathspeaker’s binding on the tide.") { s in s.renown += 3; s.mark("iven_sworn") },
                Choice(title: "Call Iven’s bluff about the oil", hint: "Take the oil and keep your word free", destination: "captainsLog", check: StatCheck(.presence, 6), journalEntry: "Iven laughed and handed over the oil.") { s in s.supplies += 2; s.renown += 1 }
            ]),
        StoryScene(
            id: "vault", chapter: "CHAPTER III · CAPE SORROW", title: "The tide door",
            body: "At low water a tunnel under the headland comes clear, cut by the lighthouse’s builders to bring oil up from the cove. The iron door at the end is rusted but not barred. Beyond it, stone steps climb into the tower cellars, where a lamp is still burning low in Ysolde’s study.",
            ambience: "Tide sucking at stone", choices: [
                Choice(title: "Look for the back way", hint: "Builders always leave one", destination: "cutTideDoor", requirement: Need.origin("cutpurse", "Cutpurse")) { _ in },
                Choice(title: "Go straight into the study", hint: "See what Ysolde was working on", destination: "mirrorHall") { $0.resolve += 1 },
                Choice(title: "Search the oil stores first", hint: "Gain 2 supplies", destination: "mirrorHall") { $0.supplies += 2 }
            ]),
        StoryScene(
            id: "lensWorkshop", chapter: "CHAPTER III · CAPE SORROW", title: "The lens workshop",
            body: "Behind the gallery, the lighthouse tools hang in rows as if the keeper stepped out moments ago. Two brass keys hang by the door: one locks the shutters together into a single beam, the other leaves them free to turn separately.",
            ambience: "Brass settling after thunder", choices: [
                Choice(title: "Read the sums above the bench", hint: "Ysolde’s working notes on the lens", destination: "scholarLens", requirement: Need.origin("scholar", "Hedge-scholar")) { _ in },
                Choice(title: "Lock the shutters together", hint: "Gain 2 resolve for one decisive beam", destination: "stair", journalEntry: "You set the lens for one decisive beam.") { $0.resolve += 2 },
                Choice(title: "Free the shutters", hint: "Gain 2 renown for a light shared widely", destination: "stair", journalEntry: "You set the lens to share its light.") { $0.renown += 2 }
            ]),
        StoryScene(
            id: "relayRoom", chapter: "CHAPTER III · CAPE SORROW", title: "The signal book",
            body: "From the tower’s platform, Coll shows you the semaphore arms that talk to every headland tower down the coast, and the book where he logged each night’s messages from the lamp room. The last one came the night of the Quiet. Coll never understood it and never answered.",
            ambience: "Wind in the signal arms", choices: [
                Choice(title: "Signal a warning down every tower", hint: "Spend 1 supply of lamp oil · gain 3 renown", destination: "stair", requirement: Need.supplies(1), journalEntry: "You signalled every headland that someone was going up Cape Sorrow.") { s in s.spendSupplies(1); s.renown += 3 },
                Choice(title: "Decode the keeper’s last message", hint: "Gain the keeper’s signal and 2 resolve", destination: "stair", journalEntry: "Ysolde’s last signal read: FORGIVE ME. KEEP THE BELLS DOWN. IT HEARS THEM.") { s in s.resolve += 2; s.inventory.append("Keeper’s signal"); s.mark("knows_ysolde"); s.mark("knows_quiet") }
            ]),
        StoryScene(
            id: "captainsLog", chapter: "CHAPTER III · CAPE SORROW", title: "The captain’s log",
            body: "Iven shows you his log. Every stolen barrel has a name beside it, and every name is a person the crew kept alive through eighty cold nights. Then he walks you up the cliff path to a door in the lamp room’s base that only smugglers know about.\n\nThe crew wait to see what kind of keeper you will be.",
            ambience: "Rain on red canvas", choices: [
                Choice(title: "Invite the crew to tend the beacon", hint: "Gain 3 renown and a future crew", destination: "stair", journalEntry: "You invited the red-sailed crew to keep the beacon with you.") { s in s.renown += 3; s.inventory.append("Red-sailed promise"); s.mark("iven_ally") },
                Choice(title: "Ask them for one last crossing", hint: "Gain 2 supplies and accept their distance", destination: "stair", journalEntry: "You asked the red-sailed crew for one last crossing.") { s in s.supplies += 2; s.resolve += 1; s.mark("iven_distant") }
            ]),
        StoryScene(
            id: "mirrorHall", chapter: "CHAPTER III · CAPE SORROW", title: "Ysolde’s study",
            body: "The study is full of books stamped with the Undertow abbey’s seal, and of Ysolde’s own hand: tide-tables, wreck lists going back two hundred years, and a chart of the Teeth with a shape drawn underneath it, far too large, curled like something asleep.\n\nOn the desk is a list of every bell on the coast, each one crossed out. Under it is a letter addressed to Nessa that was never sent.",
            ambience: "A lamp burning low", choices: [
                Choice(title: "Read the letter to Nessa", hint: "Learn why Ysolde did it · gain 2 resolve", destination: "stair", journalEntry: "Ysolde wrote that she sent Nessa away so that no one else would have to carry this. The bells and the beam were waking what sleeps under the Teeth, and she would rather the coast be dark than eaten.") { s in s.resolve += 2; s.mark("knows_ysolde"); s.mark("knows_quiet") },
                Choice(title: "Read the casting order pinned above the desk", hint: "Sheets of numbers addressed to Hollin of Greywater", destination: "stair", journalEntry: "Ysolde’s casting order asked Hollin for one bell tuned to the abbey’s sleeping hymn. Rung with the beam turning, she wrote, it would sing the sleeper down for a hundred years, and the other bells could ring as they liked.") { s in s.mark("knows_lullaby"); s.mark("knows_quiet") },
                Choice(title: "Take the wreck lists", hint: "Proof for the coast of what she feared · gain 2 renown", destination: "stair", journalEntry: "You took Ysolde’s wreck lists. Every great ringing of bells was followed by ships lost on the Teeth.") { s in s.renown += 2; s.inventory.append("Wreck lists"); s.mark("knows_quiet") }
            ])
    ]

    // MARK: Greywater

    static let greywater: [StoryScene] = [
        StoryScene(
            id: "greywater", chapter: "GREYWATER · THE WALLED PORT", title: "A town that kept its lamps",
            body: "Greywater never went dark. The Tithe Wardens saw to that: grey-cloaked, oil-rich, and certain that the Quiet only takes the unfaithful. Their lamps burn on every corner. Under the lamps, the Ash Union’s dockers sleep in doorways and watch the Warden patrols with flat eyes.\n\nEveryone here wants something. Most of them will pay for it.",
            ambience: "Lamp oil and fish salt", choices: [
                Choice(title: "The Drowned Lantern tavern", hint: "Rumours, drink, a bed, and a disgraced Warden looking for work", destination: "tavern") { _ in },
                Choice(title: "The Tithe Hall", hint: "The Wardens are hiring for a quiet job", destination: "titheHall") { _ in },
                Choice(title: "The Union docks", hint: "Where the town’s stolen oil really goes", destination: "docks") { _ in },
                Choice(title: "The pit under the fish market", hint: "Fight for silver and a name", destination: "pit") { _ in },
                Choice(title: "Hollin’s bell-forge", hint: "The best steel on the coast, at Greywater prices", destination: "forge") { _ in },
                Choice(title: "A Union safe house", hint: "Needs Ash Union standing 3 · rest for free", destination: "greywater", requirement: Need.all(Need.rep(.union, 3), { $0.health < $0.maxHealth ? nil : "You are already rested" })) { s in s.health = s.maxHealth; s.passNight() },
                Choice(title: "Return to the Waymark Stone", hint: "Leave Greywater for the open road", destination: "waymark") { _ in }
            ]),
        StoryScene(
            id: "tavern", chapter: "GREYWATER · THE WALLED PORT", title: "The Drowned Lantern",
            body: "The tavern is built from the hull of a ship that never reached harbour. In the corner, a man in a Warden’s grey coat with the badges cut off drinks alone. His name is Corwin Hale. He was the Wardens’ best duellist until he refused to burn a Union warehouse with people still inside it.\n\n“You have the look of someone going up the cliff,” he says. “I would like to see what is up there before someone hangs me.”",
            ambience: "Rain drumming on an upturned hull", choices: [
                Choice(title: "Hire Corwin for 8 silver", hint: "Corwin joins you · +1 damage on every strike", destination: "tavern", requirement: { s in
                    if s.travelsWith("Corwin") { return "Corwin already travels with you" }
                    return s.silver >= 8 ? nil : "Need 8 silver"
                }, journalEntry: "You hired Corwin Hale, a Warden without badges.") { s in s.silver -= 8; s.recruit("Corwin") },
                Choice(title: "Convince Corwin to come for the cause", hint: "Corwin joins you for free", destination: "tavern", requirement: { s in s.travelsWith("Corwin") ? "Corwin already travels with you" : nil }, check: StatCheck(.presence, 5), journalEntry: "Corwin Hale joined you for nothing but the cause.") { s in s.recruit("Corwin"); s.bond("Corwin", 1) },
                Choice(title: "Buy the dockers a round", hint: "Spend 2 silver; learn where the tithe oil goes", destination: "tavern", requirement: { s in
                    if s.has("rumor_oil") { return "You already know the rumour" }
                    return s.silver >= 2 ? nil : "Need 2 silver"
                }, journalEntry: "The dockers told you the tithe oil feeds Union families.") { s in s.silver -= 2; s.mark("rumor_oil"); s.renown += 1 },
                Choice(title: "Ask the barkeep about the old roads", hint: "Learn the way to the Highmoor barrows", destination: "tavern", requirement: Need.notFlag("knows_barrows", "You already know the way"), journalEntry: "The barkeep drew you the road to the Highmoor barrows.") { s in s.mark("knows_barrows") },
                Choice(title: "Sleep upstairs", hint: "Spend 3 silver; restore all health · a night passes", destination: "tavern", requirement: Need.silver(3)) { s in s.silver -= 3; s.health = s.maxHealth; s.passNight() },
                Choice(title: "Your old captain is at the best table", hint: "Rusk Varro of the Cinder Company", destination: "sellCaptain", requirement: Need.all(Need.origin("sellsword", "Sellsword"), Need.notFlag("varro_met", "You have settled with Varro"))) { $0.mark("varro_met") },
                Choice(title: "Back to the streets", hint: "Leave the tavern", destination: "greywater") { _ in }
            ]),
        StoryScene(
            id: "titheHall", chapter: "GREYWATER · THE WALLED PORT", title: "The Tithe Hall",
            body: "Warden-Captain Oriel Sand receives you under a ceiling of hanging lamps, every one lit. Oil is being stolen from the tithe stores, she says. A barrel a night. She wants a name, and she does not care how you get it.\n\n“Bring me the thief,” she says, “and the Wardens will remember you at the lighthouse.”",
            ambience: "A hundred lamps hissing", choices: [
                Choice(title: "Take the Wardens’ commission", hint: "Gain 3 silver in advance · find the oil thief at the docks", destination: "docks", requirement: Need.notFlag("tithe_quest", "You already took the commission"), journalEntry: "You took Warden-Captain Sand’s commission.") { s in s.silver += 3; s.mark("tithe_quest") },
                Choice(title: "Ask why the Wardens hoard oil while the docks freeze", hint: "Gain 1 resolve · Sand marks you as trouble", destination: "greywater", requirement: Need.notFlag("warden_suspicious", "Sand already distrusts you")) { s in s.resolve += 1; s.mark("warden_suspicious") },
                Choice(title: "Corwin asks for a word with Sand", hint: "His personal quest · Grey Debts", destination: "corwinSand", requirement: Need.all(Need.loyal("Corwin", 0), Need.noneOf(["corwin_vindicated", "corwin_duel_won", "corwin_stood_down"], "Corwin has had his say"))) { $0.mark("corwin_debt") },
                Choice(title: "Walk out with a barrel of tithe oil", hint: "Nobody is watching the store door", destination: "deathHanged") { _ in },
                Choice(title: "Return to the streets", hint: "Leave the hall", destination: "greywater") { _ in }
            ]),
        StoryScene(
            id: "docks", chapter: "GREYWATER · THE WALLED PORT", title: "The Union docks",
            body: "Marrow Tuck runs the Ash Union from a crane cabin above the water. She is small, burned down one side, and entirely unafraid of you. Below her, children sleep around a stove that burns tithe oil.\n\n“So,” she says. “Who sent you?”",
            ambience: "Cranes groaning in the wind", choices: [
                Choice(title: "Haul cargo for a day", hint: "Gain 1 supply and 3 silver", destination: "docks", requirement: Need.notFlag("docks_worked", "You already worked the docks")) { s in s.supplies += 1; s.silver += 3; s.mark("docks_worked") },
                Choice(title: "Turn Marrow in to the Wardens", hint: "Gain 12 silver and the Wardens’ favour · the Union will not forgive it", destination: "wardenReward", requirement: { s in
                    if s.has("sided_wardens") || s.has("sided_union") || s.has("both_cheated") || s.has("feud_burned") { return "Greywater’s feud is settled" }
                    return s.has("tithe_quest") ? nil : "Take the Wardens’ commission first"
                }, journalEntry: "You gave Marrow Tuck to the Tithe Wardens.") { s in s.silver += 12; s.mark("sided_wardens"); s.inventory.append("Warden’s seal"); s.renown = max(0, s.renown - 2); s.bond("Corwin", -3); s.bond("Nessa", -1) },
                Choice(title: "Protect the Union and lie to the Wardens", hint: "Gain 3 renown and the Union’s favour", destination: "docks", requirement: { s in
                    if s.has("sided_wardens") || s.has("sided_union") || s.has("both_cheated") || s.has("feud_burned") { return "Greywater’s feud is settled" }
                    return s.has("tithe_quest") || s.has("rumor_oil") ? nil : "Learn where the oil goes first"
                }, journalEntry: "You sided with the Ash Union against the Wardens.") { s in s.renown += 3; s.mark("sided_union"); s.inventory.append("Union passkey"); s.bond("Corwin", 2); s.bond("Nessa", 1) },
                Choice(title: "Sell both sides the same lie", hint: "Collect 16 silver from both and make enemies of neither, for now", destination: "docks", requirement: { s in
                    if s.has("sided_wardens") || s.has("sided_union") || s.has("both_cheated") || s.has("feud_burned") { return "Greywater’s feud is settled" }
                    return s.has("tithe_quest") ? nil : "Take the Wardens’ commission first"
                }, check: StatCheck(.wits, 6), journalEntry: "You sold the Wardens and the Union the same lie, and got paid twice.") { s in s.silver += 16; s.mark("both_cheated"); s.bond("Corwin", -1); s.bond("Nessa", -1) },
                Choice(title: "Mother Lisk’s fence boat", hint: "The woman who taught you to steal", destination: "cutFence", requirement: Need.origin("cutpurse", "Cutpurse")) { _ in },
                Choice(title: "Back to the streets", hint: "Leave the docks", destination: "greywater") { _ in }
            ]),
        StoryScene(
            id: "wardenReward", chapter: "GREYWATER · THE WALLED PORT", title: "Paid in grey",
            body: "The Wardens take Marrow Tuck at dawn. She does not struggle. As they lead her past you she says, quite calmly, “The children will be cold tonight. Remember that when you light your lamp.”\n\nSand pays you in new silver and a seal of grey wax. By nightfall, Union knifemen are waiting at the mouth of your alley.",
            ambience: "Chains on wet stone", choices: [
                Choice(title: "Face the knifemen", hint: "Fight your way out of the alley", destination: "alleyBattle", journalEntry: "The Union came for you in the alley.") { _ in },
                Choice(title: "Buy your way past with 6 silver", hint: "Avoid the fight; the Union keeps the grudge", destination: "greywater", requirement: Need.silver(6)) { $0.silver -= 6 }
            ]),
        StoryScene(id: "alleyBattle", chapter: "ENCOUNTER · GREYWATER ALLEYS", title: "Knives in the fish-salt alley", body: "Three Union dockers block both ends of the alley. Their leader carries a gutting hook and does not bother with threats.", ambience: "Salt crunching underfoot", choices: []),
        StoryScene(
            id: "pit", chapter: "GREYWATER · THE WALLED PORT", title: "The pit under the fish market",
            body: "Under the market floor, a circle of wet sand is lit by stolen tithe lamps. Dockers and off-duty Wardens bet side by side, the only place in Greywater they do. The current champion is a quarryman named Brask with a jaw like a cut stone. He has not lost this year.",
            ambience: "A crowd counting silver", choices: [
                Choice(title: "Fight under the company’s name", hint: "Ferro the pit-boss has an offer", destination: "sellPit", requirement: Need.all(Need.origin("sellsword", "Sellsword"), Need.noneOf(["pit_thrown", "pit_drilled"], "Ferro has had her bout"))) { _ in },
                Choice(title: "Climb down and fight Brask", hint: "Win 12 silver, the champion’s belt, and the crowd", destination: "pitBattle", requirement: Need.notFlag("pit_champion", "You are already champion"), journalEntry: "You climbed into the Greywater pit.") { _ in },
                Choice(title: "Read the undercard and bet", hint: "Spend nothing, win 4 silver", destination: "pit", requirement: Need.notFlag("pit_bet", "The bookies know your face now"), check: StatCheck(.wits, 4), journalEntry: "You read the undercard right.") { s in s.silver += 4; s.mark("pit_bet") },
                Choice(title: "Back to the streets", hint: "Leave the pit", destination: "greywater") { _ in }
            ]),
        StoryScene(id: "pitBattle", chapter: "ENCOUNTER · THE PIT", title: "Brask, champion of the pit", body: "Brask rolls his shoulders and grins with half his teeth. The crowd starts stamping. There is nowhere to run that the crowd will allow.", ambience: "Stamping boots overhead", choices: []),
        StoryScene(
            id: "forge", chapter: "GREYWATER · THE WALLED PORT", title: "Hollin’s bell-forge",
            body: "Hollin used to cast bells. Since the Quiet, nobody buys bells, so she casts blades from the bronze instead. They ring faintly when they strike.",
            ambience: "Bronze cooling in water", choices: [
                Shop.buy("Bell-bronze longsword", returnTo: "forge"),
                Shop.buy("Hollin’s ringmail", returnTo: "forge"),
                Shop.buy("Bellbreaker maul", returnTo: "forge"),
                Choice(title: "Show Hollin the Warden’s seal", hint: "Wardens get the longsword free", destination: "forge", requirement: { s in
                    if s.owns("Bell-bronze longsword") { return "Already owned" }
                    return s.inventory.contains("Warden’s seal") ? nil : "Need the Warden’s seal"
                }) { s in s.acquire("Bell-bronze longsword") },
                Shop.salves(2, price: 3, returnTo: "forge"),
                Choice(title: "Show Hollin the bell you carry", hint: "Her mark is on it", destination: "forgeBell", requirement: { s in
                    if s.has("heard_hollin") { return "Hollin has told you what she knows" }
                    return s.inventory.contains("Bronze bell") ? nil : "Need the bronze bell"
                }) { $0.mark("heard_hollin") },
                Choice(title: "Leave the forge", hint: "Back to the streets", destination: "greywater") { _ in }
            ])
    ]

    static let forgeExtras: [StoryScene] = [
        StoryScene(
            id: "forgeBell", chapter: "GREYWATER · THE WALLED PORT", title: "Nine days late",
            body: "Hollin turns the bell over in her burned hands and goes very still. “That’s mine,” she says. “That was my mother’s bell, before I recast it.”\n\nYsolde came to her in spring with figures copied from the abbey: the one note the Undertow sisters once sang the sleeper down with. “Ring that with the beam turning, she told me, and whatever lies under the Teeth sleeps another hundred years.”\n\nThen the Wardens took Hollin’s bronze in the summer tithe. She melted her mother’s bell to fill the order, and it left Greywater nine days late. “Nine days,” Hollin says. “She did that to the whole coast because I was nine days late.”",
            ambience: "Bronze cooling in water", choices: [
                Choice(title: "“It was the Wardens, not you.”", hint: "Gain 1 resolve", destination: "forge", journalEntry: "Hollin told you what the bell was cast to do: one note to sing the sleeper under the Teeth back down for a hundred years.") { s in s.resolve += 1; s.mark("knows_lullaby"); s.mark("knows_quiet") },
                Choice(title: "“Then I’ll finish the delivery.”", hint: "Gain 2 renown", destination: "forge", journalEntry: "You promised Hollin her bell would reach the lamp room. She told you what it was cast to do.") { s in s.renown += 2; s.mark("knows_lullaby"); s.mark("knows_quiet") }
            ])
    ]

    // MARK: Finale

    static let finale: [StoryScene] = [
        StoryScene(
            id: "stair", chapter: "CHAPTER IV · THE CHOICE OF LIGHT", title: "The hundred-step stair",
            body: "The stair to the lamp room winds up the inside of the tower. The clappers of a hundred bells hang from the rail on wires, one for every steeple on the coast, each tagged in Ysolde’s hand with the name of the village it came from. None of them move. The air is so still you can hear your own blood.\n\nAt the top, someone is waiting.",
            ambience: "A silence with weight", choices: [
                Choice(title: "Climb to the top", hint: "Meet what waits at the flame chamber door", destination: "bellwright") { _ in },
                Choice(title: "Use a field salve before you climb", hint: "Restore 4 health", destination: "stair", requirement: Need.item("Field salve")) { s in s.removeItem("Field salve"); s.heal(4) }
            ]),
        StoryScene(
            id: "bellwright", chapter: "CHAPTER IV · THE CHOICE OF LIGHT", title: "The Bellwright",
            body: "She is old and very tall, and she has sewn the bell-tongues she could not hang into a coat that clinks when she breathes. Ysolde Marr, keeper of Cape Sorrow. Eighty nights alone in a dark tower have worn her down to bone and certainty.\n\n“Every festival the coast rang its bells, and every year it rose closer,” she says. “The Teeth are its back. I took the bells’ voices and put out the light, and it went back to sleep. Yes, the hounds came. Hounds you can fight.”\n\nShe looks at the bell in your pack, the one she ordered before she understood. “Light the lamp and you will wake it. Go home.”",
            ambience: "A hundred silent bells", choices: [
                Choice(title: "Draw steel", hint: "Fight the Bellwright for the flame chamber", destination: "bellwrightBattle", journalEntry: "You drew steel on the Bellwright.") { _ in },
                Choice(title: "Ring the keeper’s bell", hint: "Her own bell, the one she could not silence · breaks her hold without a fight", destination: "flame", requirement: Need.item("Keeper’s bell"), journalEntry: "You rang Ysolde Marr’s own bell and broke the silence.") { s in s.mark("bellwright_freed"); s.resolve += 3; s.gainXP(10) },
                Choice(title: "Tell her what you know of the Quiet", hint: "Persuade her to let the bells go", destination: "flame", requirement: { s in
                    s.has("knows_quiet") || s.has("knows_ysolde") ? nil : "Learn about Ysolde or the Quiet on the road"
                }, check: StatCheck(.presence, 6), journalEntry: "You convinced Ysolde Marr to give the bells back their voices.") { s in s.mark("bellwright_ally"); s.renown += 3; s.gainXP(10) },
                Choice(title: "Let Nessa ask her question", hint: "Needs Nessa’s trust · end the Quiet without a fight", destination: "nessaAnswer", requirement: Need.loyal("Nessa", 2)) { _ in },
                Choice(title: "Show Ysolde the bell she ordered", hint: "Needs the bronze bell and to know what it is for · end the Quiet without a fight", destination: "flame", requirement: { s in
                    guard s.inventory.contains("Bronze bell") else { return "Need the bronze bell" }
                    return s.has("knows_lullaby") ? nil : "Learn what the bell was cast to do"
                }, journalEntry: "Ysolde held Hollin’s bell in both hands and wept. Then she let the Quiet go.") { s in s.mark("bellwright_ally"); s.mark("bell_delivered"); s.resolve += 2; s.gainXP(12) },
                Choice(title: "Slip past her along the outer gallery", hint: "Reach the flame without a fight", destination: "flame", check: StatCheck(.finesse, 6), journalEntry: "You slipped past the Bellwright in the storm.") { $0.gainXP(5) }
            ]),
        StoryScene(id: "bellwrightBattle", chapter: "ENCOUNTER · THE FLAME CHAMBER DOOR", title: "Ysolde Marr, the Bellwright", body: "She raises both hands and the stair answers: a hundred bell-tongues tear loose from her coat and hang in the air around her like knives.", ambience: "Bronze screaming", choices: []),
        StoryScene(
            id: "bellwrightSpared", chapter: "CHAPTER IV · THE CHOICE OF LIGHT", title: "Let through",
            body: "You wake on the top step with a bell-tongue lodged in your coat. The Bellwright is sitting beside the chamber door, watching you.\n\n“Go on, then,” she says. “Light it. I want to see your face when it comes.”",
            ambience: "One bell, very far away", choices: [
                Choice(title: "Go into the flame chamber", hint: "She does not stop you", destination: "flame", journalEntry: "The Bellwright let you through.") { $0.mark("bellwright_mocked") }
            ]),
        StoryScene(
            id: "flame", chapter: "CHAPTER IV · THE CHOICE OF LIGHT", title: "The flame chamber",
            body: "The lamp room is cold. The wick is trimmed and the oil tank is full; Ysolde kept it ready every night, in case she changed her mind. Beyond the glass: the coast road with its fire bowls, the flats where the hounds run, the hills where the barrows sleep, and far out past the Teeth, a single lamp on a ship that should not still be afloat.\n\nOne flame can do one thing well. Everything you did on the road is in this room with you.",
            ambience: "A furnace breathing", choices: [
                Choice(title: "Hang Hollin’s bell and ring it with the beam", hint: "Sing the sleeper down and give the coast its bells back", destination: "sleepEnd", requirement: { s in
                    guard s.inventory.contains("Bronze bell") else { return "Need the bronze bell" }
                    guard s.has("knows_lullaby") else { return "Learn what the bell was cast to do" }
                    let quietBroken = s.has("bellwright_ally") || s.has("bellwright_freed") || s.has("bellwright_slain")
                    return quietBroken ? nil : "The Quiet still holds every bell · Ysolde must let it go"
                }, journalEntry: "You hung Hollin’s bell in the lamp room and rang it with the beam.") { s in s.removeItem("Bronze bell"); s.renown += 3; s.resolve += 3; s.mark("game_over") },
                Choice(title: "Light the coastward beacon", hint: "Guide the ships and distant shore · needs 6 renown", destination: "coastEnd", requirement: { $0.renown >= 6 ? nil : "Need 6 renown" }, journalEntry: "You chose the coastward beacon.") { s in s.renown += 2; s.mark("game_over") },
                Choice(title: "Turn the light toward home", hint: "Guide the lost across the ash flats · needs 6 resolve", destination: "homeEnd", requirement: { $0.resolve >= 6 ? nil : "Need 6 resolve" }, journalEntry: "You turned the light toward home.") { s in s.resolve += 2; s.mark("game_over") },
                Choice(title: "Send one narrow beam to the sea", hint: "Answer the unknown lamp · needs the keeper’s bell and 1 supply", destination: "seaEnd", requirement: { s in
                    guard s.inventory.contains("Keeper’s bell") else { return "Find the keeper’s bell" }
                    return s.supplies > 0 ? nil : "Need 1 supply"
                }, journalEntry: "You answered the lamp beyond the storm.") { s in s.supplies -= 1; s.mark("game_over") },
                Choice(title: "Split the lens into many small lights", hint: "Needs Nessa (who still trusts you) and 4 renown · build a network of beacons", destination: "networkEnd", requirement: { s in
                    guard s.travelsWith("Nessa") else { return "Nessa must be with you" }
                    if s.has("nessa_doubts") { return "Nessa no longer trusts your reasons" }
                    return s.renown >= 4 ? nil : "Need 4 renown"
                }, journalEntry: "You and Nessa split the beacon into a network of lights.") { s in s.renown += 1; s.mark("game_over") },
                Choice(title: "Light the beacon for the Wardens alone", hint: "Needs the Warden’s seal · the light belongs to the faithful", destination: "titheEnd", requirement: Need.item("Warden’s seal"), journalEntry: "You gave the beacon to the Tithe Wardens.") { s in s.silver += 20; s.mark("game_over") },
                Choice(title: "Give the flame to Ysolde", hint: "Needs the Bellwright as an ally · let the bells and the beacon wake together", destination: "bellEnd", requirement: Need.flag("bellwright_ally", "Ysolde must trust you"), journalEntry: "You and Ysolde woke the bells and the beacon together.") { s in s.resolve += 2; s.mark("game_over") },
                Choice(title: "Feed the flame with Hollow coal", hint: "Needs the free miners of Iron Hollow · a beacon that never runs dry", destination: "forgeEnd", requirement: Need.flag("miners_free", "Free the miners of Iron Hollow"), journalEntry: "You lit the beacon with the free miners’ coal.") { $0.mark("game_over") },
                Choice(title: "Read every name in the psalter into the flame", hint: "Needs the Undertow psalter · call the whole coast home", destination: "namesEnd", requirement: Need.item("Undertow psalter"), journalEntry: "You read every name on the coast into the beacon.") { $0.mark("game_over") },
                Choice(title: "Light the beacon as herald of the Turf", hint: "Needs the Crown of the Turf · the dead will march to the light", destination: "crownEnd", requirement: Need.flag("crown_herald", "Swear yourself to the King-Under-Turf"), journalEntry: "You lit the beacon for the King-Under-Turf.") { $0.mark("game_over") },
                Choice(title: "Keep one flame in the tower", hint: "A hard, solitary ending that is always possible", destination: "watchEnd", journalEntry: "You chose to keep the lighthouse burning yourself.") { s in s.resolve += 1; s.mark("game_over") },
                Choice(title: "Leave it dark and walk away", hint: "Trust Ysolde’s warning · always possible", destination: "darkEnd", journalEntry: "You left the lighthouse dark.") { $0.mark("game_over") }
            ])
    ]

    static let endings: [StoryScene] = [
        StoryScene(id: "sleepEnd", chapter: "EPILOGUE", title: "The note under the Teeth", body: "You hang the bell from the lamp-room beam, trim the wick, and turn the light out to sea. Then you ring.\n\nThe note goes out low and long, a note no festival bell was ever cast to make, and for a mile around the reef the sea goes flat as a plate. Down the coast the village bells find their voices one by one, ragged and out of time. Before dawn the hounds go back into the ash.\n\nYsolde sits on the top step and listens until the last echo dies. “A hundred years,” she says. “Then someone will have to do this again.” You write the note down for them, and the date, and your name.", ambience: "One long note over flat water", choices: []),
        StoryScene(id: "coastEnd", chapter: "EPILOGUE", title: "The coast answers", body: "The beam sweeps across black water. One by one, distant lamps wake and answer. Your road is not over, but nobody will walk it unseen tonight.", ambience: "Many bells", choices: []),
        StoryScene(id: "homeEnd", chapter: "EPILOGUE", title: "A road made visible", body: "The beam turns inland. In the ash flats, doorways open and figures begin to move toward one another. You stay until the first family finds its way home.", ambience: "Voices in the dawn", choices: []),
        StoryScene(id: "seaEnd", chapter: "EPILOGUE", title: "A light returned", body: "Your narrow beam crosses the water. For a long time, nothing. Then the distant lamp answers twice, the old signal for safe passage. Somewhere beyond the storm, another road is waiting.", ambience: "A far-off horn", choices: []),
        StoryScene(id: "networkEnd", chapter: "EPILOGUE", title: "The thousand small lights", body: "Nessa takes the second wheel. You turn the first. Across the coast, bowls, windows, boats, and old watchposts catch the beacon one by one. No single light saves the country; together, they make every road legible again.", ambience: "Many hands at work", choices: []),
        StoryScene(id: "watchEnd", chapter: "EPILOGUE", title: "The long watch", body: "You keep the flame close and low. It cannot save every road tonight, but it gives the people at the cliff one certain light to return to. At dawn, the work begins again.", ambience: "One steady flame", choices: []),
        StoryScene(id: "titheEnd", chapter: "EPILOGUE", title: "A light for the faithful", body: "The Wardens fit grey shutters to the lens. The beam falls only where the tithe is paid. Greywater shines; the reed villages and the caves stay dark. Sand thanks you in public and has your name carved over the lighthouse door. On clear nights, you can see the dark places from the gallery. You try not to look.", ambience: "Shutters closing", choices: []),
        StoryScene(id: "bellEnd", chapter: "EPILOGUE", title: "Every bell at once", body: "Ysolde opens her coat and the bells go home, ringing, down the stair and out over the coast. The beacon catches. For one long moment the whole country is noise and light, and something vast beneath the sea turns over in its sleep and does not wake. “Not yet,” Ysolde says. “Not tonight.”", ambience: "Every bell on the coast", choices: []),
        StoryScene(id: "forgeEnd", chapter: "EPILOGUE", title: "The light that does not run dry", body: "The miners keep the coal coming, cart after cart up the cliff road. Within a year there are beacons on every hill between Iron Hollow and the sea, each fed by Hollow coal, each tended by someone who once owed Corvane Dask everything. The light belongs to the people who dig it out of the ground. They do not let anybody forget that.", ambience: "Carts on the cliff road", choices: []),
        StoryScene(id: "namesEnd", chapter: "EPILOGUE", title: "Called home", body: "You read until your voice goes, and then Nessa or Corwin or nobody at all reads for you. Every name in the psalter goes into the flame, and the beam carries them. Across the coast, people stop in doorways because someone, very far away, has said their name. Most of them start walking toward the light before they know why.", ambience: "A thousand names, softly", choices: []),
        StoryScene(id: "crownEnd", chapter: "EPILOGUE", title: "The march of the Turf", body: "The beacon catches and the hills answer. Out of every barrow on the Highmoor, the King-Under-Turf’s dead climb into the light, armoured and patient, and march for the coast. They keep the Quiet away. They keep everything away. The living learn to bow when you pass. You learn to like it.", ambience: "Iron feet on the cliff road", choices: []),
        StoryScene(id: "darkEnd", chapter: "EPILOGUE", title: "The dark you chose", body: "You go back down the hundred-step stair and out into the rain without lighting anything. Ysolde watches you go. The coast stays dark. Nothing wakes beneath the sea. The hounds still come every night, and the coast learns to live behind black windows. Years later, people will argue about whether you were a coward or the only one who listened. You never tell them which.", ambience: "Rain, and nothing else", choices: [])
    ]

    // MARK: Main encounters

    static let mainEncounters: [Encounter] = [
        Encounter(id: "houndBattle", name: "Cinder hound", subtitle: "Fast, low, and silent", health: 8, defense: 0, moves: [
            EnemyMove(name: "Snap", telegraph: "It circles, looking for your ankle.", damage: 3, kind: .strike),
            EnemyMove(name: "Lunge", telegraph: "It drops low, haunches bunching for a lunge.", damage: 5, kind: .heavy)
        ], rewardSilver: 2, rewardItem: "Hound’s throat-bell", rewardXP: 6, victoryDestination: "tracker", escapeDestination: "village"),
        Encounter(id: "scavengerBattle", name: "Cart-strippers", subtitle: "Three scavengers and a door-hinge club", health: 11, defense: 1, moves: [
            EnemyMove(name: "Flanking knives", telegraph: "The other two circle to your sides.", damage: 3, kind: .strike),
            EnemyMove(name: "Hinge club", telegraph: "The big one winds up the door-hinge.", damage: 6, kind: .heavy),
            EnemyMove(name: "Regroup", telegraph: "They back off and shout to each other.", damage: 0, kind: .guarded)
        ], rewardSilver: 5, rewardItem: "Mara’s coat", rewardXP: 7, victoryDestination: "hollow", escapeDestination: "crossroads", victoryFlag: "scavengers_beaten"),
        Encounter(id: "saltbackBattle", name: "Saltback", subtitle: "Blind, plated, and defending the dunes", health: 14, defense: 2, moves: [
            EnemyMove(name: "Gore", telegraph: "It swings its head, tusks low.", damage: 4, kind: .strike),
            EnemyMove(name: "Shell up", telegraph: "It hunkers behind its plates.", damage: 0, kind: .guarded),
            EnemyMove(name: "Plated charge", telegraph: "It lowers its plated shoulder and paws the sand.", damage: 7, kind: .heavy)
        ], rewardSilver: 6, rewardItem: "Saltback tusk", rewardXP: 9, victoryDestination: "armorer", escapeDestination: "coastRoad"),
        Encounter(id: "mireStalkerBattle", name: "Mire-stalker", subtitle: "A hooked hunter in the red marsh", health: 12, defense: 1, moves: [
            EnemyMove(name: "Hook", telegraph: "A hooked limb draws back through the reeds.", damage: 4, kind: .strike),
            EnemyMove(name: "Drown", telegraph: "It sinks, reaching for your legs under the water.", damage: 4, kind: .drain)
        ], rewardSilver: 4, rewardItem: "Marsh-steel hook", rewardXP: 8, victoryDestination: "reedVillage", escapeDestination: "marsh"),
        Encounter(id: "wireWraithBattle", name: "Hound pack-mother", subtitle: "Old, scarred, and leading the pack", health: 16, defense: 2, moves: [
            EnemyMove(name: "Snap", telegraph: "She circles, head low, looking for your leg.", damage: 4, kind: .strike),
            EnemyMove(name: "Call the pack", telegraph: "She throws her head back. The pack answers without a sound and closes in.", damage: 4, kind: .drain),
            EnemyMove(name: "Bear down", telegraph: "She gathers her whole weight to bowl you over.", damage: 8, kind: .heavy)
        ], rewardSilver: 8, rewardItem: "Pack-mother’s fang", rewardXP: 12, victoryDestination: "relayRoom", escapeDestination: "tower"),
        Encounter(id: "alleyBattle", name: "Union knifemen", subtitle: "Three dockers and a gutting hook", health: 14, defense: 2, moves: [
            EnemyMove(name: "Boxed in", telegraph: "Two more close from behind.", damage: 4, kind: .strike),
            EnemyMove(name: "Gutting hook", telegraph: "The leader steps in with the hook held low.", damage: 7, kind: .heavy),
            EnemyMove(name: "Hold the alley", telegraph: "They hold both ends and wait.", damage: 0, kind: .guarded)
        ], rewardSilver: 6, rewardItem: nil, rewardXP: 10, victoryDestination: "greywater", escapeDestination: "greywater", victoryFlag: "alley_survived"),
        Encounter(id: "pitBattle", name: "Brask", subtitle: "Champion of the Greywater pit", health: 18, defense: 2, moves: [
            EnemyMove(name: "Jab", telegraph: "Brask bounces on his toes, jab ready.", damage: 4, kind: .strike),
            EnemyMove(name: "Play to the crowd", telegraph: "Brask turns to the crowd, arms wide, daring you.", damage: 0, kind: .guarded),
            EnemyMove(name: "Jab", telegraph: "Brask bounces on his toes, jab ready.", damage: 4, kind: .strike),
            EnemyMove(name: "Quarry hammer", telegraph: "Brask plants his feet and draws back his right.", damage: 9, kind: .heavy)
        ], rewardSilver: 12, rewardItem: "Champion’s belt", rewardXP: 14, victoryDestination: "pit", escapeDestination: "pit", victoryFlag: "pit_champion"),
        Encounter(id: "bellwrightBattle", name: "Ysolde Marr, the Bellwright", subtitle: "The keeper who silenced every bell", health: 30, defense: 3, moves: [
            EnemyMove(name: "Bell-tongue volley", telegraph: "A dozen bronze tongues turn their points toward you.", damage: 6, kind: .strike),
            EnemyMove(name: "The Silence", telegraph: "The air goes dead. You cannot hear your own heartbeat.", damage: 5, kind: .drain),
            EnemyMove(name: "Coat of bronze", telegraph: "She folds her bell-coat around herself.", damage: 0, kind: .guarded),
            EnemyMove(name: "Toll", telegraph: "Every bell on the stair swings back at once.", damage: 11, kind: .heavy)
        ], rewardSilver: 0, rewardItem: "Bellwright’s coat", rewardXP: 25, victoryDestination: "flame", escapeDestination: "bellwrightSpared", victoryFlag: "bellwright_slain")
    ]
}

// MARK: - Epilogue fates

/// Ending slides built from flags set across the journey, so earlier choices are paid off at the end.
enum Fates {
    static func lines(for s: GameState) -> [String] {
        var lines: [String] = []
        if s.has("mara_reunited") {
            lines.append("Mara Venn and her brother keep the crossroads now. Every signpost carries a name again, chalked fresh each morning.")
        } else if s.has("mara_below") {
            lines.append("Mara Venn counted hounds at the quarry all winter. Her tallies told the Wardens where the packs would run next, and Pip learned to wait.")
        }
        if s.has("cellar_shared") {
            lines.append("Hessa Crane and her boys reached Greywater. She opened a soup kitchen by the gate and never charged anyone off the flats.")
        }
        if s.has("robbed_inn") {
            lines.append("Bram Hesk closed the Black Shutter that spring. He tells travellers to bolt their strongboxes, and does not say why.")
        }
        if s.has("tully_buried") {
            lines.append("Someone keeps fresh stones on Ham Tully’s grave by the Cinder Road. Carters stop there for luck.")
        }
        if s.has("isle_saved") {
            lines.append("The children of the drowned isle crossed safely. Years later, one of them builds the first stone bridge over the River Vey.")
        } else if s.has("isle_abandoned") {
            lines.append("The schoolhouse on the drowned isle went under with the spring tide. Nobody on the river will say your name.")
        }
        if s.has("reed_lit") {
            lines.append("The reed village kept one lamp burning. Boats found it. So, once, did something else, and the fishers drove it off together.")
        } else if s.has("reed_silent") {
            lines.append("The reed village stayed dark and stayed safe. When its elder died, the young fishers lit every lamp the same night.")
        }
        if s.has("sided_union") {
            lines.append("The Ash Union took the Greywater docks within the year. The tithe oil went to the families who had been stealing it.")
        } else if s.has("sided_wardens") {
            lines.append("The Tithe Wardens hanged Marrow Tuck at the harbour mouth. Greywater grew orderly, well lit, and very quiet.")
        } else if s.has("both_cheated") {
            lines.append("Greywater’s Wardens and Union each spent a year blaming the other for your theft. Neither learned your name. Both still want it.")
        }
        if s.has("pit_champion") {
            lines.append("The Greywater pit painted your mark on its wall. New fighters touch it for luck before they climb down.")
        }
        if s.has("eelwife_slain") {
            lines.append("With the Eel-Wife dead, the fish left Mirefen. Wenna stayed. The town learned to farm the reed-beds, and nobody gave a child to the pool again.")
        } else if s.has("eelwife_bargain") {
            lines.append("Mirefen pays the Eel-Wife in lamp oil and songs now. The fish still come. Wenna sings the loudest.")
        } else if s.has("wenna_freed") {
            lines.append("Wenna of Mirefen never went home. She runs a fish stall in Greywater and tells anyone who asks that she was not rescued, she left.")
        }
        if s.has("caravan_done") {
            lines.append("Sefa Imrah’s salt caravans cross the glass every season. The reavers leave them alone. Sefa says that is your doing; you suspect it is hers.")
        }
        if s.has("hart_freed") {
            lines.append("The white hart left the Thornwood the spring after you freed it. The briars have been smaller ever since, and nobody knows where it went.")
        } else if s.has("hart_spared") {
            lines.append("The white hart still walks the Thornwood. Hunters who see it go home without loosing a single arrow, and cannot say why.")
        } else if s.has("hart_slain") {
            lines.append("The Thornwood lodge ate well that winter. In spring, the briars grew over the lodge door, and Kesh moved her hunters south.")
        }
        if s.has("burners_saved") {
            lines.append("The deserters stayed in Thornwood as charcoal-burners. Their smoke is the first thing travellers see from the Waymark Stone.")
        } else if s.has("burners_fought") {
            lines.append("The charcoal-burners buried the deserters at the forest edge and planted thorn over them. It grew very fast.")
        }
        if s.has("barrow_rested") {
            lines.append("The King-Under-Turf sleeps again, sung down with the right rites. Gethin the warden finally retired, and nothing has knocked on the barrow doors since.")
        } else if s.has("barrow_slain") {
            lines.append("The King-Under-Turf is ash. His barrows stand open and empty, and grave-robbers have learned there is nothing left to take.")
        }
        if s.has("miners_free") {
            lines.append("Iron Hollow’s miners own their own pits now. Abel Rook keeps the ledgers and burns a page of Dask’s old debts every new year.")
        } else if s.has("sided_dask") {
            lines.append("Corvane Dask’s mines run day and night. The Hollow is rich, the miners are not, and they remember who broke their strike.")
        }
        if s.has("debts_burned") {
            lines.append("Nobody in Iron Hollow could prove what they owed Corvane Dask after the foundry fire. Most of them stopped paying.")
        }
        if s.has("dask_contract") {
            lines.append("Iron Hollow has a song about the sellsword who signed Dask’s contract. It is not a kind song.")
        }
        if s.has("king_released") {
            lines.append("The barrow army lay down when you released its oath, and did not stand up again. Gethin swears he heard three thousand men sigh.")
        } else if s.has("king_oath") {
            lines.append("The barrow army is sworn to the coast now. On storm nights, fishers see a column of iron marching along the cliffs, keeping watch.")
        }
        if s.has("deserters_sold") {
            lines.append("Seven deserters hanged at Greywater for running from an order to burn the docks. The Warden who wrote their warrant was later hanged for giving it.")
        } else if s.has("deserters_drilled") {
            lines.append("The Thornwood deserters still drill the way you taught them. They hire out as caravan guards now, under a red knot.")
        }
        if s.has("chapel_blessed") {
            lines.append("The chapel bell at Vey Crossing was the first on the coast to ring again. Nessa says it never stopped meaning to.")
        }
        if s.has("a2_ember_saved") {
            lines.append("Emberwick still stands. Bram Hesk reopened the Black Shutter and painted the shutters red.")
        } else if s.has("a2_ember_evacuated") {
            lines.append("Emberwick’s people live in Greywater now. They go back each spring to sweep out the empty inn.")
        } else if s.has("a2_ember_lost") {
            lines.append("Emberwick fell on the eve of the spring tide. Nobody has rebuilt it.")
        }
        if s.has("a2_children_saved") {
            lines.append("The children from the keeper’s cottage grew up on Cape Sorrow. Three of them became keepers.")
        } else if s.has("a2_cottage_lost") {
            lines.append("There is a small stone by the keeper’s cottage with no names on it.")
        }
        if s.has("cult_dispersed") {
            lines.append("The Tidebound carry oil up the lighthouse stair every evening. Cail was never seen again.")
        } else if s.has("cult_slain") || s.has("cail_stopped") {
            lines.append("Nobody on the coast keeps dark any more. Brother Cail is buried at the abbey, facing the Teeth.")
        }
        if s.has("psalter_burned") {
            lines.append("The abbess’s psalter is ash, and the names in it are free of anything that might call them. Sister Maud has not forgiven you.")
        } else if s.has("psalter_kept") {
            lines.append("The Undertow sisters copy the psalter by hand, one name at a time. They add new names every week.")
        }
        if s.has("iven_ally") {
            lines.append("Captain Iven’s red sails tend the beacon’s oil. No warship has ever followed its beam to the caves.")
        } else if s.has("iven_distant") {
            lines.append("The red-sailed crew made their last crossing for you, then sailed south. Their logbook was found years later, every page filled.")
        }
        if s.has("bellwright_slain") {
            lines.append("Ysolde Marr, the Bellwright, is buried under the hundred-step stair. The bells she silenced ring wild for a month, then settle.")
        } else if s.has("bellwright_freed") {
            lines.append("The keeper’s bell broke the Bellwright’s hold. Ysolde Marr walked down the cliff an ordinary, frightened old woman, and lived.")
        } else if s.has("bellwright_ally") {
            lines.append("Ysolde Marr let the bells go one by one, listening to each before she did. She says the Quiet is not gone. She says it is listening.")
        }
        if s.travelsWith("Corwin") {
            lines.append("Corwin Hale never wore Warden grey again. He walked beside you until the road ran out, and argued about every turn.")
        }
        if s.travelsWith("Kesh") {
            lines.append("Kesh of the Thornwood taught you to read tracks in ash. You never got as good as her. She never let you forget it.")
        }
        if s.has("corwin_vindicated") || s.has("corwin_duel_won") {
            lines.append("Oriel Sand never held a Warden command again. Corwin Hale was offered his badges back, and laughed.")
        } else if s.has("corwin_left") {
            lines.append("Corwin Hale went back to Greywater alone. Nobody saw him duel again.")
        }
        if s.has("kesh_followed") {
            lines.append("Kesh told the lodge where the hounds come from. The Thornwood hunters still keep one bowman on the beach at the Teeth, every night.")
        } else if s.has("kesh_den_burned") {
            lines.append("Kesh burned three more dens that winter. The flats were quieter for it.")
        }
        if s.has("nessa_left") {
            lines.append("Nessa went back to ringing the mute chapel bell at Vey Crossing. She never said your name again.")
        }
        if s.has("company_rejoined") {
            lines.append("The Cinder Company held the coast road when it mattered, and Rusk Varro paid you the season he owed. Late.")
        }
        if s.has("fishers_sworn") {
            lines.append("The stilt-village fishers still swear their boat oath in your name.")
        }
        if s.nights >= 24 && !s.has("act2_done") {
            lines.append("The hounds took Emberwick in the deep winter, \(s.nights) nights after you woke on the Cinder Road. Bram Hesk got everyone across the river first.")
        }
        if s.has("bell_delivered") {
            lines.append("Hollin of Greywater heard that her mother’s bell reached the lamp room. She cast bells again that spring, and the Wardens paid for the bronze.")
        }
        if s.travelsWith("Nessa") && s.has("nessa_comforted") && !s.has("bellwright_slain") {
            lines.append("Nessa and Ysolde kept the light together for one more winter. Nessa never asked again why she was sent away.")
        }
        if s.travelsWith("Nessa") {
            lines.append("Nessa finally saw the lighthouse lit. She did not cry. She wrote down the name of every person who came to see it.")
        }
        if lines.isEmpty {
            lines.append("The road forgets most travellers. It will not forget you.")
        }
        return lines
    }
}
