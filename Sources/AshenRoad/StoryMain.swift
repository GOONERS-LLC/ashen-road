import Foundation

// The main quest: the Cinder Road to the lighthouse. The open road (StoryWorld.swift) branches off the coast road.

extension Story {

    // MARK: Prologue and Chapter I

    static let chapterOne: [StoryScene] = [
        StoryScene(
            id: "origin", chapter: "PROLOGUE · WHO WALKS THE ROAD", title: "Before the bells went quiet",
            body: "You were someone before the Quiet. Ash has a way of scraping that off a person, but not all of it. Your hands still remember a trade. Your back still remembers a debt.\n\nWho were you?",
            ambience: "A cold wind with no source", choices: [
                Choice(title: "A sellsword who broke contract", hint: "Might +2 · start with a notched falchion", destination: "wake", journalEntry: "You walked out of a sellsword company with its pay still owed.") { s in
                    s.origin = "sellsword"; s.raise(.might, by: 2); s.acquire("Notched falchion"); s.mark("main_open")
                },
                Choice(title: "A cutpurse from the river docks", hint: "Finesse +2 · start with 8 extra silver", destination: "wake", journalEntry: "You left the docks with other people’s silver.") { s in
                    s.origin = "cutpurse"; s.raise(.finesse, by: 2); s.silver += 8; s.mark("main_open")
                },
                Choice(title: "A hedge-scholar of dead bells", hint: "Wits +2 · start with an extra field salve", destination: "wake", journalEntry: "You studied the bells until they stopped answering.") { s in
                    s.origin = "scholar"; s.raise(.wits, by: 2); s.inventory.append("Field salve"); s.mark("main_open")
                },
                Choice(title: "An oathspeaker without a temple", hint: "Presence +2 · start with 2 renown and 1 resolve", destination: "wake", journalEntry: "You still keep oaths for a temple that burned.") { s in
                    s.origin = "oathspeaker"; s.raise(.presence, by: 2); s.renown += 2; s.resolve += 1; s.mark("main_open")
                }
            ]),
        StoryScene(
            id: "wake", chapter: "CHAPTER I · THE CINDER ROAD", title: "Where the bells went quiet",
            body: "Dawn crawls over the ash flats. Beyond the broken milestone, the road splits around a village whose windows have all been painted black. A bronze bell lies half-buried at your feet, still warm from last night’s storm.\n\nNo birds. No dogs. Somewhere east, the sea is breathing.",
            ambience: "Wind over cinders", choices: [
                Choice(title: "Enter the silent village", hint: "Seek shelter and answers", destination: "village") { $0.renown += 1 },
                Choice(title: "Follow the river east", hint: "A longer, safer-looking path", destination: "river") { $0.supplies += 1 },
                Choice(title: "Ring the bronze bell", hint: "Risk calling whoever is listening", destination: "bell") { $0.resolve += 1 },
                Choice(title: "Read the bell’s maker’s mark", hint: "Learn who cast it · gain resolve and a name", destination: "village", check: StatCheck(.wits, 4), journalEntry: "The bell was cast by Ysolde Marr, keeper of the coast light.") { s in
                    s.resolve += 1; s.mark("knows_ysolde")
                }
            ]),
        StoryScene(
            id: "village", chapter: "CHAPTER I · THE CINDER ROAD", title: "The black-windowed inn",
            body: "Inside the inn, a child has chalked a map across the floorboards. It marks the old lighthouse with a circle and one word: HOME. Upstairs, someone coughs behind a locked door. Downstairs, something in the cellar shifts its weight.",
            ambience: "Floorboards settling", choices: [
                Choice(title: "Follow the chalk map", hint: "Travel toward the old crossroads · costs 1 supply", destination: "crossroads") { $0.spendSupplies(1) },
                Choice(title: "Knock on the locked door", hint: "Offer aid to a stranger", destination: "stranger") { $0.renown += 2 },
                Choice(title: "Search the inn cellar", hint: "Risk the dark for old supplies", destination: "cellar", journalEntry: "You searched beneath the black-windowed inn.") { _ in },
                Choice(title: "Leave before dark", hint: "Return to the river path", destination: "river") { _ in }
            ]),
        StoryScene(
            id: "bell", chapter: "CHAPTER I · THE CINDER ROAD", title: "The answering note",
            body: "The bell gives one clear note. Far away, another answers from the sea. The ash around you shivers into the shape of footprints, all leading east.\n\nThen, closer, a third bell answers. It is not a friendly sound.",
            ambience: "A fading bell", choices: [
                Choice(title: "Follow the fresh footprints", hint: "Trust the sign", destination: "tracker") { $0.renown += 1 },
                Choice(title: "Hide the bell in your pack", hint: "Keep its secret close", destination: "village") { $0.supplies += 1 },
                Choice(title: "Wait for whatever rang the third bell", hint: "Face it in the open: fight a cinder hound", destination: "houndBattle", journalEntry: "You waited for the thing that answered your bell.") { _ in }
            ]),
        StoryScene(id: "houndBattle", chapter: "ENCOUNTER · ASH FLATS", title: "The cinder hound", body: "It comes out of the ash low and fast, a dog-shaped thing with a bell sewn into its throat. The bell does not ring when it runs.", ambience: "Paws on hot cinders", choices: []),
        StoryScene(
            id: "stranger", chapter: "CHAPTER I · THE CINDER ROAD", title: "A keeper without a flame",
            body: "The door opens onto a woman in a salt-stained coat. She was once under-keeper of the lighthouse. Its flame is gone, she says, and the head keeper with it. The people beyond the water still wait for it.\n\n“Ysolde went up the stair the night the bells stopped,” she says. “She did not come down.”",
            ambience: "Rain beginning", choices: [
                Choice(title: "Promise to relight the beacon", hint: "Take the keeper’s charge", destination: "chapel", journalEntry: "You promised the under-keeper you would relight the beacon.") { s in s.resolve += 1; s.mark("keeper_promise"); s.mark("knows_ysolde") },
                Choice(title: "Ask for a safer route", hint: "Learn the river crossing", destination: "river") { $0.supplies += 1 },
                Choice(title: "Study her tide-tables", hint: "Gain the keeper’s tide-table and 2 resolve", destination: "chapel", requirement: Need.origin("scholar", "Hedge-scholar"), journalEntry: "You read the keeper’s tide-tables and saw the pattern in the silence.") { s in
                    s.inventory.append("Keeper’s tide-table"); s.resolve += 2; s.mark("knows_ysolde")
                }
            ]),
        StoryScene(
            id: "cellar", chapter: "CHAPTER I · THE CINDER ROAD", title: "Beneath the black windows",
            body: "The inn cellar smells of wet ash and apples. A coal brazier is still warm beside a cache of road rations and an iron strongbox. Then a voice in the wall asks whether you came to take, or to remember.",
            ambience: "Water dripping through beams", choices: [
                Choice(title: "Share the cache with the hidden family", hint: "Gain renown and a promise on the coast", destination: "crossroads", journalEntry: "You shared the inn’s hidden food.") { s in s.renown += 2; s.supplies += 1; s.mark("cellar_shared") },
                Choice(title: "Take the surveyor’s compass", hint: "Gain 2 supplies, but leave the cache behind", destination: "river", journalEntry: "You took the compass and followed the river.") { $0.supplies += 2 },
                Choice(title: "Pick the strongbox lock", hint: "Gain 6 silver", destination: "river", check: StatCheck(.finesse, 4), journalEntry: "You emptied the inn’s strongbox.") { $0.silver += 6 },
                Choice(title: "Wrench the strongbox open", hint: "Gain 6 silver · tear your hands on the hinges (lose 1 health)", destination: "river", check: StatCheck(.might, 4), journalEntry: "You tore the inn’s strongbox open.") { s in s.silver += 6; s.hurt(1) }
            ]),
        StoryScene(
            id: "crossroads", chapter: "CHAPTER I · THE CINDER ROAD", title: "The road with no names",
            body: "Four signposts point in four directions, though every board has been scraped blank. Beneath them sits a boy with a paper lantern. He says he is waiting for his sister, and that the road took her name before it took her away.\n\nDown the east fork, three scavengers are stripping a cart. One of them is wearing a girl’s coat.",
            ambience: "Paper rustling in wind", choices: [
                Choice(title: "Help search for the sister", hint: "Follow the lantern’s thin blue flame", destination: "hollow") { $0.renown += 1 },
                Choice(title: "Ask what he knows of the lighthouse", hint: "Learn the safer route east", destination: "bridge") { $0.resolve += 1 },
                Choice(title: "Give him a ration and move on", hint: "Spend 1 supply; leave him something warm", destination: "chapel", requirement: Need.supplies(1)) { s in s.spendSupplies(1); s.renown += 1 },
                Choice(title: "Run off the scavengers", hint: "Fight for the girl’s coat and whatever is on the cart", destination: "scavengerBattle", journalEntry: "You went after the scavengers at the crossroads.") { _ in },
                Choice(title: "Order the scavengers to drop the coat", hint: "They run without a fight · gain the coat", destination: "hollow", check: StatCheck(.presence, 5), journalEntry: "The scavengers dropped the coat and ran.") { s in s.renown += 1; s.inventory.append("Mara’s coat") }
            ]),
        StoryScene(id: "scavengerBattle", chapter: "ENCOUNTER · NAMELESS CROSSROADS", title: "Cart-strippers", body: "Their leader is a big man with a door-hinge for a club. The other two circle wide. They have done this before.", ambience: "Boots on gravel", choices: [])
    ]

    // MARK: Chapter II

    static let chapterTwo: [StoryScene] = [
        StoryScene(
            id: "river", chapter: "CHAPTER II · SALT AND IRON", title: "A river that remembers",
            body: "The River Vey carries flecks of copper instead of foam. A ferryman waits beneath a red sail, rowing in place against a current that does not move. He holds out an empty cup.",
            ambience: "Slow water", choices: [
                Choice(title: "Give the ferryman a ration", hint: "Spend 1 supply to cross", destination: "ferry", requirement: Need.supplies(1)) { s in s.spendSupplies(1); s.renown += 1 },
                Choice(title: "Ask what the river remembers", hint: "Gain resolve from its answer", destination: "memory") { $0.resolve += 1 },
                Choice(title: "Wade the riverbed", hint: "A dangerous shortcut to the drowned bridge", destination: "riverbed", journalEntry: "You chose the riverbed over the ferryman’s bargain.") { _ in },
                Choice(title: "Walk the bank alone", hint: "Keep your supplies", destination: "bridge") { _ in }
            ]),
        StoryScene(
            id: "riverbed", chapter: "CHAPTER II · SALT AND IRON", title: "Coins under the current",
            body: "At low water, the riverbed is paved in old coins. Each bears a face rubbed blank by the current. A child-sized handprint points toward a satchel pinned beneath a fallen iron span.",
            ambience: "Current over copper", choices: [
                Choice(title: "Heave the span and free the satchel", hint: "Gain 6 silver", destination: "bridge", check: StatCheck(.might, 4), journalEntry: "You pulled a drowned satchel from the riverbed.") { $0.silver += 6 },
                Choice(title: "Dig the satchel out from underneath", hint: "Gain 6 silver · cold water costs 1 health", destination: "bridge", check: StatCheck(.finesse, 4), journalEntry: "You dug a drowned satchel out of the riverbed.") { s in s.silver += 6; s.hurt(1) },
                Choice(title: "Follow the handprint", hint: "Find the crossing without disturbing the dead", destination: "bridge", journalEntry: "You left the river’s coins where they lay.") { $0.resolve += 1 }
            ]),
        StoryScene(
            id: "memory", chapter: "CHAPTER II · SALT AND IRON", title: "The ferryman’s memory",
            body: "“It remembers every promise,” he says. “The kind that carry you, and the kind that drown you.” He points to a cliff where a dead lighthouse leans into the cloudbank. “The keeper made a promise up there. The river is still waiting to see which kind.”",
            ambience: "Oars against water", choices: [
                Choice(title: "Take the river crossing", hint: "Step into the ferryman’s boat · costs 1 supply", destination: "ferry") { $0.spendSupplies(1) },
                Choice(title: "Keep walking east", hint: "Let the river keep its price", destination: "marsh") { _ in }
            ]),
        StoryScene(
            id: "hollow", chapter: "CHAPTER II · SALT AND IRON", title: "The hollow of names",
            body: "The lantern leads into a quarry filled with old travellers’ tags. Thousands flutter from wire branches. One is still warm: Mara Venn. When you read it aloud, a girl answers from behind the stones.\n\nShe is thin and calm and much too quiet. “There is a bell under the quarry,” she says. “It is ringing. You just cannot hear it.”",
            ambience: "Tags clicking together", choices: [
                Choice(title: "Lead Mara back to her brother", hint: "Keep a promise at the crossroads", destination: "chapel", journalEntry: "You brought Mara Venn back to the crossroads.") { s in s.renown += 2; s.mark("mara_reunited") },
                Choice(title: "Ask Mara what she heard below", hint: "Learn a secret about the Quiet", destination: "marsh", journalEntry: "Mara told you the Quiet is a bell nobody can hear.") { s in s.resolve += 1; s.mark("mara_below"); s.mark("knows_quiet") }
            ]),
        StoryScene(
            id: "chapel", chapter: "CHAPTER II · SALT AND IRON", title: "The chapel of open doors",
            body: "Every door in the abandoned chapel stands open except one. The keeper’s apprentice waits beside it with a matchbox. “The lighthouse is hungry,” she says. “It remembers the hands that light it.”",
            ambience: "Rain through broken glass", choices: [
                Choice(title: "Ask the apprentice to travel with you", hint: "Nessa joins you · +1 guard and stronger ember arts in combat", destination: "pilgrimRoad", journalEntry: "Nessa joined you on the road.") { s in s.resolve += 1; s.recruit("Nessa") },
                Choice(title: "Open the final chapel door", hint: "Risk waking what was left inside", destination: "murmur") { $0.renown += 1 }
            ]),
        StoryScene(
            id: "murmur", chapter: "CHAPTER II · SALT AND IRON", title: "A prayer that answers",
            body: "Behind the final door there is no room, only a dark full of voices. They recite your own footsteps before you take them. One voice asks you to leave a memory behind so it can show you the coast.",
            ambience: "Whispers behind stone", choices: [
                Choice(title: "Leave a happy memory", hint: "Trade comfort for a clear path through the silent choir", destination: "silentChoir") { $0.resolve += 2 },
                Choice(title: "Answer the voices with a riddle they cannot finish", hint: "Keep your memory and take theirs · gain the choir’s note", destination: "silentChoir", check: StatCheck(.wits, 5), journalEntry: "You out-riddled the dark behind the chapel door.") { s in s.resolve += 2; s.inventory.append("Choir’s note"); s.mark("knows_quiet") },
                Choice(title: "Refuse the bargain", hint: "Keep what is yours", destination: "bridge") { $0.renown += 1 }
            ]),
        StoryScene(
            id: "bridge", chapter: "CHAPTER II · SALT AND IRON", title: "The bridge that drowned twice",
            body: "The river bridge has collapsed, yet its reflection remains whole beneath the water. A sentry on the far bank, wearing the faded sash of a free company, points at the reflection and waits to see whether you understand.",
            ambience: "Water under old iron", choices: [
                Choice(title: "Cross the reflected bridge", hint: "Trust what the water remembers", destination: "coastRoad") { $0.resolve += 1 },
                Choice(title: "Share your supplies with the sentry", hint: "Spend 1 supply; earn a guide through the marsh", destination: "marsh", requirement: Need.supplies(1)) { s in s.spendSupplies(1); s.renown += 1 },
                Choice(title: "Give the company’s old call-sign", hint: "The sentry was your sergeant · gain 2 supplies and company lamellar", destination: "coastRoad", requirement: Need.origin("sellsword", "Sellsword"), journalEntry: "Your old sergeant let you across and asked no questions.") { s in
                    s.supplies += 2; s.acquire("Company lamellar")
                },
                Choice(title: "Talk the sentry into rowing you over", hint: "Gain 1 renown and keep dry", destination: "coastRoad", check: StatCheck(.presence, 4), journalEntry: "You talked your way across the drowned bridge.") { $0.renown += 1 }
            ]),
        StoryScene(
            id: "ferry", chapter: "CHAPTER II · SALT AND IRON", title: "The fare of truth",
            body: "Halfway across, the ferryman asks what you regret most. The current waits for your answer. A lie would be easier, but the boat is listening too.",
            ambience: "Oars beneath the water", choices: [
                Choice(title: "Tell the truth", hint: "Let the river carry the weight with you to the drowned isle", destination: "drownedIsle") { $0.resolve += 2 },
                Choice(title: "Give a careful lie", hint: "Protect the wound you carry", destination: "marsh") { $0.supplies += 1 }
            ]),
        StoryScene(
            id: "pilgrimRoad", chapter: "CHAPTER II · SALT AND IRON", title: "The pilgrim road",
            body: "Nessa walks beside you with the matchbox cupped in both hands. She admits she has never seen the lighthouse lit, only the faces of people waiting for it. At a collapsed shrine, three old signal-keepers refuse to let you pass until you answer what a beacon is for.",
            ambience: "Prayer ribbons in rain", choices: [
                Choice(title: "Say it is for everyone", hint: "Gain 2 renown; Nessa trusts your answer", destination: "coastRoad", journalEntry: "You told the keepers that a light belongs to everyone.") { $0.renown += 2 },
                Choice(title: "Say it is for the people you can reach", hint: "Gain 2 resolve; accept a harder truth", destination: "coastRoad", journalEntry: "You chose the people within reach.") { $0.resolve += 2 },
                Choice(title: "Say it is for whoever pays for the oil", hint: "Gain 5 silver from the keepers’ collection box; Nessa will remember", destination: "coastRoad", journalEntry: "You told the keepers the truth about oil, and took their silver.") { s in s.silver += 5; s.mark("nessa_doubts") }
            ]),
        StoryScene(
            id: "silentChoir", chapter: "CHAPTER II · SALT AND IRON", title: "The silent choir",
            body: "Your memory becomes a note, then joins hundreds of others beneath the chapel floor. The choir cannot speak, but it can point: one passage leads toward a family trapped in floodwater, the other toward the coast road.",
            ambience: "A note held under stone", choices: [
                Choice(title: "Follow the notes to the floodwater", hint: "Gain 3 renown, but spend a supply", destination: "drownedIsle", requirement: Need.supplies(1), journalEntry: "You followed the choir to people in danger.") { s in s.supplies -= 1; s.renown += 3 },
                Choice(title: "Carry the choir’s warning east", hint: "Gain a secret that strengthens your resolve", destination: "coastRoad", journalEntry: "You carried the silent choir’s warning east.") { s in
                    s.resolve += 2
                    if !s.inventory.contains("Choir’s note") { s.inventory.append("Choir’s note") }
                }
            ]),
        StoryScene(
            id: "drownedIsle", chapter: "CHAPTER II · SALT AND IRON", title: "The island at low tide",
            body: "The river reveals an island for only an hour each day. A schoolhouse stands there with its roof half gone. Inside, a teacher guards a chest of signal flags and refuses to leave until every child has a way across.\n\nThe water is already rising.",
            ambience: "Water knocking at chalkboards", choices: [
                Choice(title: "Build a rope crossing", hint: "Lose 1 health; save the children and gain 3 renown", destination: "coastRoad", journalEntry: "You built a crossing from the drowned isle.") { s in s.hurt(1); s.renown += 3; s.mark("isle_saved") },
                Choice(title: "Carry the children across on your back", hint: "No rope needed · save them all and gain 3 renown", destination: "coastRoad", check: StatCheck(.might, 5), journalEntry: "You carried every child off the drowned isle.") { s in s.renown += 3; s.mark("isle_saved") },
                Choice(title: "Give the teacher your supplies", hint: "Spend 2 supplies; receive signal flags", destination: "coastRoad", requirement: Need.supplies(2), journalEntry: "You left provisions at the drowned schoolhouse.") { s in s.supplies -= 2; s.inventory.append("Signal flags"); s.resolve += 2 },
                Choice(title: "Take the signal flags and go", hint: "Gain the flags and 3 silver · the children stay behind", destination: "coastRoad", journalEntry: "You took the flags and left the schoolhouse to the tide.") { s in s.inventory.append("Signal flags"); s.silver += 3; s.renown = max(0, s.renown - 2); s.mark("isle_abandoned") }
            ])
    ]

    // MARK: Chapter III

    static let chapterThree: [StoryScene] = [
        StoryScene(
            id: "marsh", chapter: "CHAPTER III · A LIGHT KEPT", title: "The reed-walker",
            body: "Reeds grow taller than houses here. A masked traveller walks their narrow paths without leaving tracks. They offer you a compass whose needle points to the nearest person in need.\n\nSomewhere off the path, something with hooked limbs is dragging a deer into the water.",
            ambience: "Reeds bowing together", choices: [
                Choice(title: "Take the compass", hint: "Follow need, not distance, to the reed village", destination: "reedVillage") { $0.renown += 2 },
                Choice(title: "Ask the traveller to lead you", hint: "Reach the coast before the storm", destination: "reedVillage") { $0.resolve += 1 },
                Choice(title: "Follow the hooked tracks", hint: "Fight the mire-stalker for marsh steel", destination: "mireStalkerBattle", journalEntry: "You followed the mire-stalker into the reeds.") { _ in }
            ]),
        StoryScene(id: "mireStalkerBattle", chapter: "ENCOUNTER · RED MARSH", title: "Eyes under the reeds", body: "A mire-stalker rises where the path should be. Its hooked limbs block the only dry ground.", ambience: "Water pulled through roots", choices: []),
        StoryScene(
            id: "reedVillage", chapter: "CHAPTER III · A LIGHT KEPT", title: "The village on stilts",
            body: "The compass brings you to houses raised above the marsh. Their lamps are dark by order of the village elder, who fears any signal will draw the Quiet back to them. The younger fishers want the coast to know they are alive.",
            ambience: "Stilts creaking in water", choices: [
                Choice(title: "Help the fishers relight one lamp", hint: "Gain 2 renown and a packet of oil", destination: "coastRoad", journalEntry: "You helped the reed village make itself visible.") { s in s.renown += 2; s.inventory.append("Reed oil"); s.mark("reed_lit") },
                Choice(title: "Respect the elder’s silence", hint: "Gain 2 resolve and a quiet guide", destination: "coastRoad", journalEntry: "You respected the reed village’s silence.") { s in s.resolve += 2; s.supplies += 1; s.mark("reed_silent") }
            ]),
        StoryScene(
            id: "tracker", chapter: "CHAPTER III · A LIGHT KEPT", title: "Footprints of cinder",
            body: "The tracks end at a woman kneeling over a blackened map. She is hunting the thing that silenced the bells, not the lighthouse. “It collects them,” she says. “Every bell on this coast. I can show you the coast, but you may not like what shines there.”",
            ambience: "A match struck against stone", choices: [
                Choice(title: "Travel with the signal-tracker", hint: "Learn what may wait beyond the storm", destination: "coastRoad") { s in s.renown += 1; s.resolve += 1; s.mark("knows_quiet") },
                Choice(title: "Help trace the silenced bells", hint: "Investigate a strange signal before heading east", destination: "signalNest", journalEntry: "You followed the tracker toward the silenced bells.") { _ in },
                Choice(title: "Take her marked map instead", hint: "Walk alone with better knowledge · learn the way to the Highmoor barrows", destination: "coastRoad") { s in s.supplies += 1; s.mark("knows_barrows") }
            ]),
        StoryScene(
            id: "signalNest", chapter: "CHAPTER III · A LIGHT KEPT", title: "The nest of bells",
            body: "In a thorn tree above the road, dozens of missing bells hang from wire. A stormbird has carried them here, nesting among their silent mouths. One bell bears the lighthouse keeper’s seal.",
            ambience: "Wings beating in thorns", choices: [
                Choice(title: "Climb for the keeper’s bell", hint: "Gain the relic and 2 renown", destination: "coastRoad", check: StatCheck(.finesse, 4), journalEntry: "You recovered the keeper’s bell from the thorn tree.") { s in s.inventory.append("Keeper’s bell"); s.renown += 2 },
                Choice(title: "Coax the stormbird down with a ration", hint: "Spend 1 supply · it drops the keeper’s bell at your feet", destination: "coastRoad", requirement: Need.supplies(1), journalEntry: "The stormbird traded you the keeper’s bell for bread.") { s in s.spendSupplies(1); s.inventory.append("Keeper’s bell"); s.mark("stormbird_spared") },
                Choice(title: "Leave the nest undisturbed", hint: "Let the bells return when the stormbird is ready", destination: "coastRoad", journalEntry: "You spared the stormbird’s nest.") { s in s.resolve += 2; s.mark("stormbird_spared") }
            ]),
        StoryScene(
            id: "coastRoad", chapter: "CHAPTER III · A LIGHT KEPT", title: "The road of small fires",
            body: "The coast road is lined with bowls of fire. Each is tended by someone waiting for a signal from the lighthouse: fishers, exiles, children, and people who do not know where else to go. Far ahead, something large moves between the dunes.\n\nAbove the road, a standing stone carved with every road in the country catches the firelight. From here, the whole coast is open to you.",
            ambience: "Small fires in the rain", choices: [
                Choice(title: "Climb to the Waymark Stone", hint: "Open the road map · travel freely to every region", destination: "waymark", journalEntry: "You climbed to the Waymark Stone and saw the whole country.") { s in s.mark("waymark_found") },
                Choice(title: "Enter the walled port of Greywater", hint: "A town of factions, fights, and better steel", destination: "greywater", journalEntry: "You came to Greywater.") { _ in },
                Choice(title: "Visit the Lantern Market", hint: "Trade silver for survival gear", destination: "market") { _ in },
                Choice(title: "Face the thing in the dunes", hint: "Protect the people on the road", destination: "beast") { _ in },
                Choice(title: "Check the sea caves", hint: "Find a hidden route and people stranded by the tide", destination: "seaCaves", journalEntry: "You left the road to search the sea caves.") { _ in },
                Choice(title: "Tend the bowls and go on to the lighthouse", hint: "Arrive late, but leave no fire dark", destination: "lighthouse") { $0.renown += 2 }
            ]),
        StoryScene(
            id: "seaCaves", chapter: "CHAPTER III · A LIGHT KEPT", title: "The cave of borrowed fire",
            body: "The caves shelter a handful of families and a cracked signal lamp. Their fuel is nearly gone. A narrow shaft leads directly to the lighthouse cliff, if you are willing to leave before helping.",
            ambience: "Tide booming in stone", choices: [
                Choice(title: "Give the families a ration", hint: "Spend 1 supply, gain 3 renown and a cliff guide", destination: "caveRefuge", requirement: Need.supplies(1), journalEntry: "You shared a ration in the sea caves.") { s in s.supplies -= 1; s.renown += 3; s.mark("caves_fed") },
                Choice(title: "Take the cliff shaft alone", hint: "Arrive with strength, but leave their lamp fading", destination: "caveRefuge", journalEntry: "You took the fastest path to the lighthouse.") { $0.resolve += 1 }
            ]),
        StoryScene(
            id: "caveRefuge", chapter: "CHAPTER III · A LIGHT KEPT", title: "The refuge ledger",
            body: "Before you leave the caves, their oldest resident opens a ledger of everyone who came through during the Quiet. The final page lists three ships still expected from the storm. She asks whether you will promise the lighthouse to them.",
            ambience: "Pages turning beside a weak lamp", choices: [
                Choice(title: "Add the ships to your promise", hint: "Gain 2 renown; the coast ending becomes more meaningful", destination: "lighthouse", journalEntry: "You carried the missing ships in your promise.") { s in s.renown += 2; s.inventory.append("Refuge ledger") },
                Choice(title: "Promise only to bring dawn", hint: "Gain 2 resolve; keep your vow narrow", destination: "lighthouse", journalEntry: "You made a smaller promise at the refuge.") { $0.resolve += 2 }
            ]),
        StoryScene(
            id: "market", chapter: "CHAPTER III · A LIGHT KEPT", title: "The Lantern Market",
            body: "Under patched sails, the market sells what the coast can spare: sharpened salvage, boiled leather, medicine, and charms made from things people refuse to name. The armorer watches the storm from behind a rack of rust-bright weapons. Her purse hangs loose at her belt.",
            ambience: "Coins on a wooden counter", choices: [
                Shop.buy("Pilgrim’s cudgel", returnTo: "market"),
                Shop.buy("Harpoon spear", returnTo: "market"),
                Shop.buy("Bellhammer", returnTo: "market"),
                Shop.buy("Tideglass sabre", returnTo: "market"),
                Shop.buy("Boiled leather jerkin", returnTo: "market"),
                Shop.buy("Oilskin lamellar", returnTo: "market"),
                Shop.salves(1, price: 2, returnTo: "market"),
                Shop.supplies(2, price: 3, returnTo: "market"),
                Choice(title: "Lift the armorer’s purse", hint: "Gain 8 silver · she will not trade with you again soon", destination: "coastRoad", requirement: Need.origin("cutpurse", "Cutpurse"), check: StatCheck(.finesse, 5), journalEntry: "You robbed the Lantern Market’s armorer.") { s in s.silver += 8; s.mark("robbed_armorer") },
                Choice(title: "Trade stories with the armorer", hint: "Learn the dunes’ weakness", destination: "beast") { $0.renown += 1 },
                Choice(title: "Play knives with the sailors", hint: "A wager on a steady hand", destination: "wager") { _ in },
                Choice(title: "Leave the market", hint: "Return to the coast road", destination: "coastRoad") { _ in }
            ]),
        StoryScene(
            id: "beast", chapter: "CHAPTER III · A LIGHT KEPT", title: "The saltback",
            body: "The thing in the dunes is an old saltback: boar-shaped, barnacled, and blind from the storm. It has overturned a child’s fire bowl and is rooting toward the road. The armorer’s words return to you: its plated shoulder is not its heart.",
            ambience: "Sand scraping on shell", choices: [
                Choice(title: "Draw your weapon and strike low", hint: "Enter combat; weapon and armour matter", destination: "saltbackBattle", journalEntry: "You faced the saltback in the dunes.") { _ in },
                Choice(title: "Throw a ration away from the road", hint: "Spend 1 supply and keep everyone safe", destination: "armorer", requirement: Need.supplies(1)) { s in s.spendSupplies(1); s.renown += 2 },
                Choice(title: "Call the roadkeepers together", hint: "Rally them to drive it off together", destination: "armorer", check: StatCheck(.presence, 4), journalEntry: "The roadkeepers drove the saltback off together.") { s in s.resolve += 1; s.renown += 2 }
            ]),
        StoryScene(id: "saltbackBattle", chapter: "ENCOUNTER · DUNES", title: "The saltback charges", body: "Its plated shoulder lowers. There is no safe line to the road until the creature yields.", ambience: "Shell scraping over sand", choices: []),
        StoryScene(
            id: "armorer", chapter: "CHAPTER III · A LIGHT KEPT", title: "A debt of iron",
            body: "When the saltback is gone, the roadkeepers gather its scattered bowls. The old armorer presses a small brass scale into your palm. “The beacon needs more than brave hands,” she says. “It needs someone who knows what they owe.”",
            ambience: "Hammer against anvil", choices: [
                Choice(title: "Accept the armorer’s scale", hint: "Gain a relic for the flame chamber", destination: "coastRoad") { s in s.inventory.append("Brass balance"); s.resolve += 1 },
                Choice(title: "Give the scale to the child", hint: "Leave proof that the road was defended", destination: "coastRoad") { $0.renown += 2 }
            ]),
        StoryScene(
            id: "wager", chapter: "CHAPTER III · A LIGHT KEPT", title: "Knives in a saucer",
            body: "Three sailors make a circle around a cracked saucer. The game is simple: flick your knife, keep your nerve, and do not blink when the table shudders beneath the storm.",
            ambience: "Laughter under canvas", choices: [
                Choice(title: "Show them a steady hand", hint: "Win 5 silver", destination: "market", requirement: Need.notFlag("wager_won", "The sailors will not play you again"), check: StatCheck(.finesse, 5), journalEntry: "You won at knives.") { s in s.silver += 5; s.mark("wager_won") },
                Choice(title: "Call it a foolish game", hint: "Leave with your coins and your pride", destination: "market") { $0.resolve += 1 }
            ]),
        StoryScene(
            id: "lighthouse", chapter: "CHAPTER III · A LIGHT KEPT", title: "The last beacon",
            body: "At the cliff’s edge, the lighthouse lens waits beneath a veil of soot. The keeper was right: the flame is gone. From the top of the tower comes a sound you feel in your teeth more than hear, like a bell rung underwater.\n\nBelow, a wrecked signal tower and a smuggler’s camp offer two dangerous ways to bring the light back. Whatever you choose here, the climb will not wait for you twice.",
            ambience: "Storm at the glass", choices: [
                Choice(title: "Search the fallen signal tower", hint: "Recover a lost relay from the cliffs", destination: "tower") { $0.resolve += 1 },
                Choice(title: "Parley with the smugglers", hint: "Trade words instead of steel", destination: "smugglers") { $0.renown += 1 },
                Choice(title: "Descend into the sea vault", hint: "Spend 1 supply for a sure path", destination: "vault", requirement: Need.supplies(1)) { $0.supplies -= 1 },
                Choice(title: "Climb to the lens gallery", hint: "Risk the height to learn how the beacon works", destination: "gallery") { _ in },
                Choice(title: "Signal the Ash Union crews", hint: "Union dockers haul oil up the cliff · gain 2 supplies and 2 renown", destination: "stair", requirement: Need.flag("sided_union", "Requires the Ash Union’s favour"), journalEntry: "The Ash Union hauled oil up the cliff for you.") { s in s.supplies += 2; s.renown += 2 },
                Choice(title: "Let the Tithe Wardens take the cliff path", hint: "A Warden column escorts you to the stair · gain 2 resolve", destination: "stair", requirement: Need.flag("sided_wardens", "Requires the Tithe Wardens’ favour"), journalEntry: "Tithe Wardens marched you to the stair.") { $0.resolve += 2 },
                Choice(title: "Bring the miners’ coal up the cliff", hint: "Iron Hollow carts arrive · gain 3 supplies", destination: "stair", requirement: Need.flag("miners_free", "Requires the free miners of Iron Hollow"), journalEntry: "Iron Hollow’s free miners brought coal for the beacon.") { s in s.supplies += 3 },
                Choice(title: "Return to the Waymark Stone", hint: "You are not ready. The beacon will wait", destination: "waymark") { _ in }
            ]),
        StoryScene(
            id: "gallery", chapter: "CHAPTER III · A LIGHT KEPT", title: "The lens gallery",
            body: "Above the storm, the great lens hangs in its brass cradle. Its shutters can split a signal into many small beams, but each beam needs a hand on a different wheel.",
            ambience: "Wind through brass teeth", choices: [
                Choice(title: "Map the shutter positions", hint: "Gain 2 resolve in the lens workshop", destination: "lensWorkshop") { $0.resolve += 2 },
                Choice(title: "Leave a marker for the coastfolk", hint: "Gain 2 renown and call for help", destination: "lensWorkshop") { $0.renown += 2 }
            ]),
        StoryScene(
            id: "tower", chapter: "CHAPTER III · A LIGHT KEPT", title: "The voice in the wires",
            body: "The fallen tower is still alive beneath the salt. A voice crackles from its copper throat: a cartographer trapped beyond the stormline. She can guide you to the flame chamber if you leave the relay awake.",
            ambience: "Static under rain", choices: [
                Choice(title: "Leave the relay awake", hint: "Keep the cartographer’s signal alive", destination: "relayRoom") { $0.renown += 2 },
                Choice(title: "Take its copper heart", hint: "Carry power for the lighthouse", destination: "relayRoom") { $0.supplies += 1 },
                Choice(title: "Drive off the wire wraith", hint: "Fight for a rare trinket", destination: "wireWraithBattle", journalEntry: "You stood between the wire wraith and the relay.") { _ in }
            ]),
        StoryScene(id: "wireWraithBattle", chapter: "ENCOUNTER · FALLEN TOWER", title: "The wire wraith", body: "The static gathers into a person-shaped knot of copper wire. It speaks in the voices of people who never made it home.", ambience: "Static making a name", choices: []),
        StoryScene(
            id: "smugglers", chapter: "CHAPTER III · A LIGHT KEPT", title: "The red-sailed captain",
            body: "Captain Iven listens without laughing. His crew stole lamp oil to keep refugees warm in the caves. He offers it all, but only if you promise the beam will lead no warships to their shore.",
            ambience: "Canvas snapping", choices: [
                Choice(title: "Give the captain your word", hint: "Win a difficult ally and hear the crew’s story", destination: "captainsLog") { s in s.resolve += 1; s.renown += 1 },
                Choice(title: "Demand the oil for the coast", hint: "Choose duty over trust and face the crew", destination: "captainsLog") { $0.supplies += 2 },
                Choice(title: "Swear a binding oath on the tide", hint: "The crew will follow you anywhere · gain 3 renown", destination: "captainsLog", requirement: Need.origin("oathspeaker", "Oathspeaker"), journalEntry: "You swore an oathspeaker’s binding on the tide.") { s in s.renown += 3; s.mark("iven_sworn") },
                Choice(title: "Call Iven’s bluff about the oil", hint: "Take the oil and keep your word free", destination: "captainsLog", check: StatCheck(.presence, 6), journalEntry: "Iven laughed and handed over the oil.") { s in s.supplies += 2; s.renown += 1 }
            ]),
        StoryScene(
            id: "vault", chapter: "CHAPTER III · A LIGHT KEPT", title: "A door beneath the tide",
            body: "The sea vault opens only during the pull of the moon. Inside, old beacon mirrors hang above a flooded stair. In their faces you see every road you chose not to take.",
            ambience: "Tide against stone", choices: [
                Choice(title: "Carry a mirror to the lens", hint: "Strengthen the beacon in the mirror hall", destination: "mirrorHall") { $0.resolve += 2 },
                Choice(title: "Study the reflected roads", hint: "Learn what the Quiet has hidden in the mirror hall", destination: "mirrorHall") { s in s.renown += 1; s.mark("knows_quiet") }
            ]),
        StoryScene(
            id: "lensWorkshop", chapter: "CHAPTER III · A LIGHT KEPT", title: "The lens workshop",
            body: "Behind the gallery, the lighthouse’s old tools lie arranged as if their keeper stepped out moments ago. Two brass keys hang by the door: one opens the shutters together, the other leaves them free to turn separately.",
            ambience: "Brass settling after thunder", choices: [
                Choice(title: "Keep the shutters together", hint: "Gain 2 resolve for a decisive beam", destination: "stair", journalEntry: "You prepared the lens for one decisive light.") { $0.resolve += 2 },
                Choice(title: "Free the shutters", hint: "Gain 2 renown for a light shared widely", destination: "stair", journalEntry: "You prepared the lens to share its light.") { $0.renown += 2 }
            ]),
        StoryScene(
            id: "relayRoom", chapter: "CHAPTER III · A LIGHT KEPT", title: "The room beneath the wires",
            body: "The cartographer’s voice directs you into a relay room cut into the cliff. Every wire leads somewhere: villages, boats, watchposts, and one dead end marked only with the name of the keeper who vanished here.",
            ambience: "Static braided with wind", choices: [
                Choice(title: "Send a warning along every wire", hint: "Gain 3 renown, but spend 1 supply", destination: "stair", requirement: Need.supplies(1), journalEntry: "You warned every listening post of the coming light.") { s in s.supplies -= 1; s.renown += 3 },
                Choice(title: "Follow the keeper’s dead line", hint: "Gain the keeper’s private signal and 2 resolve", destination: "stair", journalEntry: "You followed the vanished keeper’s line.") { s in s.resolve += 2; s.inventory.append("Keeper’s signal"); s.mark("knows_ysolde") }
            ]),
        StoryScene(
            id: "captainsLog", chapter: "CHAPTER III · A LIGHT KEPT", title: "The captain’s log",
            body: "Iven shows you the logbook: every stolen barrel of oil has a name beside it, every name a person the crew kept alive. Your choice has already changed the room. Now the crew wait to see what kind of keeper you will be.",
            ambience: "Rain on red canvas", choices: [
                Choice(title: "Invite the crew to tend the beacon", hint: "Gain 3 renown and a future crew", destination: "stair", journalEntry: "You invited the red-sailed crew into the beacon’s work.") { s in s.renown += 3; s.inventory.append("Red-sailed promise"); s.mark("iven_ally") },
                Choice(title: "Ask them for a final crossing", hint: "Gain 2 supplies and accept their distance", destination: "stair", journalEntry: "You asked the red-sailed crew for one final crossing.") { s in s.supplies += 2; s.resolve += 1; s.mark("iven_distant") }
            ]),
        StoryScene(
            id: "mirrorHall", chapter: "CHAPTER III · A LIGHT KEPT", title: "The hall of untaken roads",
            body: "The mirrors show not what would have been easy, but what was left behind. In one, the silent inn is warm. In another, the reef is crowded with lamps. The last mirror shows you at the lens with both hands empty.",
            ambience: "Tide breathing beneath glass", choices: [
                Choice(title: "Break the last mirror", hint: "Lose 1 health; gain 3 resolve and clarity", destination: "stair", journalEntry: "You broke the mirror that asked you to regret.") { s in s.hurt(1); s.resolve += 3 },
                Choice(title: "Carry its reflection", hint: "Gain 3 renown; remember every road in the final choice", destination: "stair", journalEntry: "You carried the untaken roads with you.") { s in s.renown += 3; s.inventory.append("Tide mirror") }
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
                Choice(title: "Convince Corwin to come for the cause", hint: "Corwin joins you for free", destination: "tavern", requirement: { s in s.travelsWith("Corwin") ? "Corwin already travels with you" : nil }, check: StatCheck(.presence, 5), journalEntry: "Corwin Hale joined you for nothing but the cause.") { s in s.recruit("Corwin") },
                Choice(title: "Buy the dockers a round", hint: "Spend 2 silver; learn where the tithe oil goes", destination: "tavern", requirement: { s in
                    if s.has("rumor_oil") { return "You already know the rumour" }
                    return s.silver >= 2 ? nil : "Need 2 silver"
                }, journalEntry: "The dockers told you the tithe oil feeds Union families.") { s in s.silver -= 2; s.mark("rumor_oil"); s.renown += 1 },
                Choice(title: "Ask the barkeep about the old roads", hint: "Learn the way to the Highmoor barrows", destination: "tavern", requirement: Need.notFlag("knows_barrows", "You already know the way"), journalEntry: "The barkeep drew you the road to the Highmoor barrows.") { s in s.mark("knows_barrows") },
                Choice(title: "Sleep upstairs", hint: "Spend 3 silver; restore all health", destination: "tavern", requirement: Need.silver(3)) { s in s.silver -= 3; s.health = s.maxHealth },
                Choice(title: "Back to the streets", hint: "Leave the tavern", destination: "greywater") { _ in }
            ]),
        StoryScene(
            id: "titheHall", chapter: "GREYWATER · THE WALLED PORT", title: "The Tithe Hall",
            body: "Warden-Captain Oriel Sand receives you under a ceiling of hanging lamps, every one lit. Oil is being stolen from the tithe stores, she says. A barrel a night. She wants a name, and she does not care how you get it.\n\n“Bring me the thief,” she says, “and the Wardens will remember you at the lighthouse.”",
            ambience: "A hundred lamps hissing", choices: [
                Choice(title: "Take the Wardens’ commission", hint: "Gain 3 silver in advance · find the oil thief at the docks", destination: "docks", requirement: Need.notFlag("tithe_quest", "You already took the commission"), journalEntry: "You took Warden-Captain Sand’s commission.") { s in s.silver += 3; s.mark("tithe_quest") },
                Choice(title: "Ask why the Wardens hoard oil while the docks freeze", hint: "Gain 1 resolve · Sand marks you as trouble", destination: "greywater", requirement: Need.notFlag("warden_suspicious", "Sand already distrusts you")) { s in s.resolve += 1; s.mark("warden_suspicious") },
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
                }, journalEntry: "You gave Marrow Tuck to the Tithe Wardens.") { s in s.silver += 12; s.mark("sided_wardens"); s.inventory.append("Warden’s seal"); s.renown = max(0, s.renown - 2) },
                Choice(title: "Protect the Union and lie to the Wardens", hint: "Gain 3 renown and the Union’s favour", destination: "docks", requirement: { s in
                    if s.has("sided_wardens") || s.has("sided_union") || s.has("both_cheated") || s.has("feud_burned") { return "Greywater’s feud is settled" }
                    return s.has("tithe_quest") || s.has("rumor_oil") ? nil : "Learn where the oil goes first"
                }, journalEntry: "You sided with the Ash Union against the Wardens.") { s in s.renown += 3; s.mark("sided_union"); s.inventory.append("Union passkey") },
                Choice(title: "Sell both sides the same lie", hint: "Collect 16 silver from both and make enemies of neither, for now", destination: "docks", requirement: { s in
                    if s.has("sided_wardens") || s.has("sided_union") || s.has("both_cheated") || s.has("feud_burned") { return "Greywater’s feud is settled" }
                    return s.has("tithe_quest") ? nil : "Take the Wardens’ commission first"
                }, check: StatCheck(.wits, 6), journalEntry: "You sold the Wardens and the Union the same lie, and got paid twice.") { s in s.silver += 16; s.mark("both_cheated") },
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
                Choice(title: "Leave the forge", hint: "Back to the streets", destination: "greywater") { _ in }
            ])
    ]

    // MARK: Finale

    static let finale: [StoryScene] = [
        StoryScene(
            id: "stair", chapter: "CHAPTER IV · THE CHOICE OF LIGHT", title: "The hundred-step stair",
            body: "The stair to the flame chamber winds up the inside of the tower. Every step is hung with bells, hundreds of them, taken from villages up and down the coast. None of them ring. The air is so still you can hear your own blood.\n\nAt the top, someone is waiting.",
            ambience: "A silence with weight", choices: [
                Choice(title: "Climb to the top", hint: "Meet what waits at the flame chamber door", destination: "bellwright") { _ in },
                Choice(title: "Use a field salve before you climb", hint: "Restore 4 health", destination: "stair", requirement: Need.item("Field salve")) { s in s.removeItem("Field salve"); s.heal(4) }
            ]),
        StoryScene(
            id: "bellwright", chapter: "CHAPTER IV · THE CHOICE OF LIGHT", title: "The Bellwright",
            body: "She is old and very tall and wears a coat of bell-tongues sewn edge to edge. Ysolde Marr, the lost keeper. Her mouth does not move when she speaks; the bells on the stair speak for her, a hundred voices at once.\n\n“Every bell rang the night the Quiet came,” she says. “Every bell called it closer. I took their voices and it went back to sleep. Light the lamp and you will wake it. Go home.”",
            ambience: "A hundred silent bells", choices: [
                Choice(title: "Draw steel", hint: "Fight the Bellwright for the flame chamber", destination: "bellwrightBattle", journalEntry: "You drew steel on the Bellwright.") { _ in },
                Choice(title: "Ring the keeper’s bell", hint: "Her own bell, the one she could not silence · breaks her hold without a fight", destination: "flame", requirement: Need.item("Keeper’s bell"), journalEntry: "You rang Ysolde Marr’s own bell and broke the silence.") { s in s.mark("bellwright_freed"); s.resolve += 3; s.gainXP(10) },
                Choice(title: "Tell her what you know of the Quiet", hint: "Persuade her to let the bells go", destination: "flame", requirement: { s in
                    s.has("knows_quiet") || s.has("knows_ysolde") ? nil : "Learn about Ysolde or the Quiet on the road"
                }, check: StatCheck(.presence, 6), journalEntry: "You convinced Ysolde Marr to give the bells back their voices.") { s in s.mark("bellwright_ally"); s.renown += 3; s.gainXP(10) },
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
            body: "The chamber wakes around you. One small fire is enough for one purpose. Beyond the glass: the coast, the inland roads, the hills where the barrows sleep, and far out at sea a single answering lamp.\n\nEverything you did on the road is in this room with you.",
            ambience: "A furnace breathing", choices: [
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
        StoryScene(id: "darkEnd", chapter: "EPILOGUE", title: "The dark you chose", body: "You go back down the hundred-step stair and out into the rain without lighting anything. Ysolde watches you go. The coast stays dark. Nothing wakes beneath the sea. Years later, people will argue about whether you were a coward or the only one who listened. You never tell them which.", ambience: "Rain, and nothing else", choices: [])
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
        Encounter(id: "wireWraithBattle", name: "Wire wraith", subtitle: "A storm of copper and borrowed voices", health: 16, defense: 2, moves: [
            EnemyMove(name: "Lash", telegraph: "Copper wire uncoils toward you.", damage: 4, kind: .strike),
            EnemyMove(name: "Borrowed voice", telegraph: "It starts speaking in your mother’s voice.", damage: 4, kind: .drain),
            EnemyMove(name: "Arc", telegraph: "Every wire in the room hums and brightens.", damage: 8, kind: .heavy)
        ], rewardSilver: 8, rewardItem: "Wraith filament", rewardXP: 12, victoryDestination: "relayRoom", escapeDestination: "tower"),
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
            lines.append("Mara Venn went back down into the quarry to write down what she heard there, and the tags stopped multiplying.")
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
        if s.has("hart_spared") {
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
        if s.travelsWith("Nessa") {
            lines.append("Nessa finally saw the lighthouse lit. She did not cry. She wrote down the name of every person who came to see it.")
        }
        if lines.isEmpty {
            lines.append("The road forgets most travellers. It will not forget you.")
        }
        return lines
    }
}
