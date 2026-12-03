import Foundation

// Act II · The Waking, second half: the errands between the council and the spring tide,
// the eve of the siege, and the siege itself. The first half lives in Narrative.swift.

extension Story {

    /// Ysolde is alive and on your side.
    static func ysoldeHelps(_ s: GameState) -> Bool {
        (s.has("bellwright_ally") || s.has("bellwright_freed")) && !s.has("bellwright_slain")
    }

    static let actTwoMore: [StoryScene] = [

        // MARK: Ysolde

        StoryScene(
            id: "a2Ysolde", chapter: "ACT II · THE WAKING", title: "The keeper’s count",
            body: "Ysolde sits at the foot of the lens with the abbey ledgers open around her. She has counted every wreck on the Teeth for thirty years, and she has started a new column.\n\n“It is not angry at us,” she says. “It is angry at the light. Every turn of the beam is a hand on its shoulder, shaking it. Twelve nights, and it will be awake enough to stand.”",
            ambience: "Pages turning by lamplight", choices: [
                Choice(title: "Ask what it is", hint: "She has read every account there is", destination: "a2Ysolde", requirement: Need.notFlag("heard_sleeper", "She has told you"), journalEntry: "Ysolde told you the sleeper is older than the coast, and that it only wants the sea quiet.") { s in s.mark("heard_sleeper"); s.mark("knows_quiet"); s.gainXP(3) },
                Choice(title: "Ask her to stand on the headland with you", hint: "She knows the note better than anyone alive", destination: "a2Council", requirement: Need.notFlag("ysolde_stays", "She has agreed"), check: StatCheck(.presence, 5), journalEntry: "Ysolde agreed to stand the vigil with you.") { s in s.mark("ysolde_stays"); s.resolve += 2 },
                Choice(title: "Tell her the beam was right", hint: "Gain 1 resolve · she does not agree", destination: "a2Council") { $0.resolve += 1 }
            ]),

        // MARK: Muster errands

        StoryScene(
            id: "a2Greywater", chapter: "ACT II · THE WAKING", title: "Two halves of a town",
            body: "Greywater has not stopped arguing because the sea rose. The Wardens hold the Tithe Hall and the lamps. The Union holds the docks and the boats. Each will send people to Cape Sorrow if the other sends more.\n\nIn the square between them, somebody has chalked the twelve nights on the paving and is crossing them off.",
            ambience: "Two crowds not looking at each other", choices: [
                Choice(title: "Stand on the fountain and shame them both", hint: "One town, one column", destination: "a2Muster", requirement: Need.notFlag("a2_ally_greywater", "Greywater is marching"), check: StatCheck(.presence, 6), journalEntry: "You stood on the Greywater fountain and shamed both halves of the town into one column.") { s in s.mark("a2_ally_greywater"); s.renown += 2 },
                Choice(title: "Bring Corwin to speak for the Wardens", hint: "A cleared name carries weight · needs Corwin vindicated", destination: "a2Muster", requirement: Need.all(Need.notFlag("a2_ally_greywater", "Greywater is marching"), { s in s.has("corwin_vindicated") || s.has("corwin_duel_won") ? nil : "Corwin’s name must be cleared" }), journalEntry: "Corwin Hale spoke in the square, and both halves listened.") { s in s.mark("a2_ally_greywater"); s.bond("Corwin", 2) },
                Choice(title: "Read Sand’s ledger aloud in the square", hint: "Needs the tithe ledger · the Wardens lose their captain, the town gains a column", destination: "a2Muster", requirement: Need.all(Need.notFlag("a2_ally_greywater", "Greywater is marching"), Need.item("Tithe ledger")), journalEntry: "You read the tithe ledger to Greywater. The Wardens marched under their sergeants instead.") { s in s.mark("a2_ally_greywater"); s.shiftRep(.wardens, -2); s.shiftRep(.union, 2) },
                Choice(title: "Leave them to it", hint: "Back to the muster", destination: "a2Muster") { _ in }
            ]),
        StoryScene(
            id: "a2Boats", chapter: "ACT II · THE WAKING", title: "Every boat on the coast",
            body: "The hounds come over land. Nobody has thought about the sea side of the headland, where the cliff drops straight into deep water and a boat could hold the cove with lamps and boathooks.\n\nIven’s red sails are tied up in the cove. The stilt-village fishers have pulled their boats up into the reeds. Neither will put out with the Teeth this high.",
            ambience: "Hulls knocking at a mooring", choices: [
                Choice(title: "Call on Iven’s crew", hint: "Needs Iven’s crew standing 2", destination: "a2Muster", requirement: Need.all(Need.notFlag("a2_ally_boats", "The boats are out"), Need.rep(.crew, 2)), journalEntry: "Captain Iven put out under red sails to hold the cove.") { s in s.mark("a2_ally_boats") },
                Choice(title: "Remind the fishers of their oath", hint: "Needs the fishers’ oath", destination: "a2Muster", requirement: Need.all(Need.notFlag("a2_ally_boats", "The boats are out"), Need.flag("fishers_sworn", "Swear the fishers’ oath in Act I")), journalEntry: "The stilt-village fishers kept the oath you swore on their behalf.") { s in s.mark("a2_ally_boats"); s.renown += 2 },
                Choice(title: "Pay for the boats", hint: "Spend 15 silver", destination: "a2Muster", requirement: Need.all(Need.notFlag("a2_ally_boats", "The boats are out"), Need.silver(15))) { s in s.silver -= 15; s.mark("a2_ally_boats") },
                Choice(title: "Leave the cove", hint: "Back to the muster", destination: "a2Muster") { _ in }
            ]),
        StoryScene(
            id: "a2Hollow", chapter: "ACT II · THE WAKING", title: "Miners with picks",
            body: "Abel Rook meets you at the shaft head with a lamp on his hat. Iron Hollow is two days from the sea and has never cared about bells. It cares about debts.\n\n“A man who swings a pick for twelve hours can swing it at a hound,” Rook says. “The question is whether Iron Hollow owes you anything.”",
            ambience: "A winch creaking", choices: [
                Choice(title: "Call in what Iron Hollow owes you", hint: "Needs the miners freed, their compact sworn, or Dask’s book burned", destination: "a2Muster", requirement: Need.all(Need.notFlag("a2_ally_hollow", "The miners are marching"), { s in
                    s.has("miners_free") || s.has("miners_compact") || s.has("debts_burned") || s.has("dask_crossed") ? nil : "Iron Hollow owes you nothing yet"
                }), journalEntry: "Abel Rook marched Iron Hollow to the sea.") { s in s.mark("a2_ally_hollow") },
                Choice(title: "Pay a day’s wages to every man", hint: "Spend 18 silver", destination: "a2Muster", requirement: Need.all(Need.notFlag("a2_ally_hollow", "The miners are marching"), Need.silver(18), Need.notFlag("dask_contract", "They remember the contract you signed"))) { s in s.silver -= 18; s.mark("a2_ally_hollow") },
                Choice(title: "Leave the shaft head", hint: "Back to the muster", destination: "a2Muster") { _ in }
            ]),
        StoryScene(
            id: "a2Refugees", chapter: "ACT II · THE WAKING", title: "The fire-tenders",
            body: "The coast road is lined with families who fled the flats. They have kept the small fires burning for eighty nights. They are tired and hungry and they have nowhere else to run.\n\nHessa Crane, who once hid in Bram’s cellar, is organising the fire line with a ladle in her hand. She sees you and puts it down.",
            ambience: "Small fires in a long line", choices: [
                Choice(title: "Ask Hessa to bring the fire line", hint: "Needs to have shared Bram’s cellar with her", destination: "a2Muster", requirement: Need.all(Need.notFlag("a2_ally_refugees", "The fire line is coming"), Need.flag("cellar_shared", "Hessa does not know you")), journalEntry: "Hessa Crane brought the coast road’s fire line to Cape Sorrow.") { s in s.mark("a2_ally_refugees") },
                Choice(title: "Feed them first, then ask", hint: "Spend 2 supplies", destination: "a2Muster", requirement: Need.all(Need.notFlag("a2_ally_refugees", "The fire line is coming"), Need.supplies(2)), journalEntry: "You fed the fire-tenders, and they came.") { s in s.spendSupplies(2); s.mark("a2_ally_refugees") },
                Choice(title: "Leave them their fires", hint: "Back to the muster", destination: "a2Muster") { _ in }
            ]),

        // MARK: The causeway

        StoryScene(
            id: "a2Causeway", chapter: "ACT II · THE WAKING", title: "The causeway",
            body: "The abbey causeway used to clear at every low tide. Since the Teeth rose, it clears for half an hour at most, and the water comes back over it faster than a person can run. Two pilgrims drowned on it last week.\n\nThe abbey is a mile out. The tide is turning now.",
            ambience: "Water hissing over stone", choices: [
                Choice(title: "Time the crossing to the minute", hint: "Read the water · arrive soaked but alive", destination: "a2Abbey", check: StatCheck(.wits, 5)) { $0.hurt(1) },
                Choice(title: "Ask Iven’s crew to row you", hint: "Needs Iven’s crew standing 2", destination: "a2Abbey", requirement: Need.rep(.crew, 2)) { _ in },
                Choice(title: "Wait for the next low water", hint: "Lose a night", destination: "a2Abbey") { $0.passNight() },
                Choice(title: "Run it now, against the tide", hint: "The tide is already coming in · two pilgrims drowned last week", destination: "deathCauseway") { _ in },
                Choice(title: "Turn back", hint: "Back to the council", destination: "a2Council") { _ in }
            ]),
        StoryScene(id: "deathCauseway", chapter: "DEATH", title: "Halfway to the abbey",
                   body: "You are halfway when the water reaches your knees, and two-thirds when it reaches your waist. The causeway stones are slick with new weed. When the first real wave comes over, there is nothing to hold. The sisters find your pack on the abbey steps at the next low water. The bell is still in it.",
                   ambience: "The causeway going under", choices: []),

        // MARK: The Tidebound

        StoryScene(
            id: "a2Tidebound", chapter: "ACT II · THE WAKING", title: "Fires on the beach",
            body: "Below the headland, forty people have made camp on the shingle facing the Teeth. They wear sea-grey and keep no lamps. Every evening they wade into the surf to their knees and stand there, silent, until dark.\n\nThey call themselves the Tidebound. Their leader is a lean man in an abbey habit with the hood cut off. His name is Brother Cail.",
            ambience: "Forty people not speaking", choices: [
                Choice(title: "Hear what Cail has to say", hint: "He has been waiting for you", destination: "a2Cail") { _ in },
                Choice(title: "Leave them to the surf", hint: "Back to the council", destination: "a2Council") { s in s.mark("cult_ignored") }
            ]),
        StoryScene(
            id: "a2Cail", chapter: "ACT II · THE WAKING", title: "Brother Cail",
            body: "“The Wardens tithe the fishers’ catch to buy oil for their lamps,” Cail says. “The abbey takes a tithe of the Wardens’ oil to light its altars. Every light on this coast is paid for by somebody who goes without.\n\n“The thing under the Teeth does not tithe. It does not take sides. It wants the coast dark and quiet, and I think it is right.”\n\nHis people are watching you. Some of them are children.",
            ambience: "Surf on shingle", choices: [
                Choice(title: "Argue him down in front of his people", hint: "Break the Tidebound with words", destination: "a2CailAfter", requirement: Need.noneOf(["cult_dispersed", "cult_slain"], "Cail is answered"), check: StatCheck(.presence, 6), journalEntry: "You argued Brother Cail down in front of the Tidebound.") { s in s.mark("cult_dispersed"); s.renown += 2 },
                Choice(title: "Speak for the abbey he left", hint: "Needs Undertow abbey standing 3", destination: "a2CailAfter", requirement: Need.all(Need.noneOf(["cult_dispersed", "cult_slain"], "Cail is answered"), Need.rep(.abbey, 3)), journalEntry: "You spoke for the abbey, and Cail’s people went home.") { s in s.mark("cult_dispersed"); s.shiftRep(.abbey, 1) },
                Choice(title: "Draw on him", hint: "Fight Cail and his faithful", destination: "cultBattle", journalEntry: "You drew steel on the Tidebound.") { _ in },
                Choice(title: "Walk away", hint: "He will not stay on the beach", destination: "a2Council") { s in s.mark("cult_ignored") }
            ]),
        StoryScene(id: "cultBattle", chapter: "ENCOUNTER · THE SHINGLE", title: "The Tidebound",
                   body: "Cail does not run. Six of his faithful step between you and him with gutting knives and boathooks.",
                   ambience: "Feet on wet shingle", choices: []),
        StoryScene(
            id: "a2CailAfter", chapter: "ACT II · THE WAKING", title: "The beach empties",
            body: "By evening the shingle is bare except for cold fire-rings and footprints going inland. A few of the Tidebound walk up to Cape Sorrow with their heads down and ask if they can carry oil.\n\nCail is not among them. Whether he walked inland or into the sea, nobody saw.",
            ambience: "An empty beach", choices: [
                Choice(title: "Take the penitents up to the lamp", hint: "Back to the council", destination: "a2Council") { s in s.gainXP(6); s.resolve += 1 }
            ]),

        // MARK: Emberwick

        StoryScene(
            id: "a2Emberwick", chapter: "ACT II · THE WAKING", title: "Emberwick under the hounds",
            body: "The hounds have come up the Cinder Road in daylight and ringed Emberwick. The Black Shutter’s shutters are nailed closed. You can see Bram Hesk on the roof with a boathook and a bucket of embers.\n\nThe pack is thinner on the river side. The village has maybe a night left.",
            ambience: "Hounds circling a shuttered town", choices: [
                Choice(title: "Break the ring", hint: "Fight the pack on the Cinder Road", destination: "emberBattle", journalEntry: "You went back to Emberwick to break the hound ring.") { _ in },
                Choice(title: "Lead everyone out along the river side", hint: "Spend 2 supplies · the village is lost, its people are not", destination: "a2Council", requirement: Need.supplies(2), check: StatCheck(.finesse, 5), journalEntry: "You led Emberwick out along the river while the hounds watched the road.") { s in s.spendSupplies(2); s.mark("a2_ember_evacuated"); s.passNight() },
                Choice(title: "Leave Emberwick to hold on its own", hint: "Back to the council", destination: "a2Council") { s in s.mark("a2_ember_lost") }
            ]),
        StoryScene(id: "emberBattle", chapter: "ENCOUNTER · THE CINDER ROAD", title: "The ring around Emberwick",
                   body: "The ring turns to face you all at once.",
                   ambience: "Embers in a hundred coats", choices: []),
        StoryScene(
            id: "a2EmberAfter", chapter: "ACT II · THE WAKING", title: "Bram’s roof",
            body: "Bram climbs down off the roof when the last hound is gone. He is burned along one arm and grinning like a man who did not expect to see the morning.\n\n“You again,” he says. “I owe you a bowl of stew and a great deal more than that. The shutters of Emberwick are yours. Say where.”",
            ambience: "Shutters coming down", choices: [
                Choice(title: "Cape Sorrow, on the spring tide", hint: "Emberwick joins the muster", destination: "a2Council", journalEntry: "Bram Hesk and the people of Emberwick swore to come to Cape Sorrow.") { s in s.mark("a2_ember_saved"); s.renown += 2 }
            ]),

        // MARK: The bared reef

        StoryScene(
            id: "a2Wreck", chapter: "ACT II · THE WAKING", title: "Wrecks on the Teeth",
            body: "At the bottom of each tide the reef stands bare, and three hundred years of wrecks stand on it like furniture in an empty room. The nearest is the Hesper, a bell-ship that went down in a festival storm. Her bell is still in its yoke.\n\nFurther out, past the last wreck, the black ridge rises and falls. It is breathing.",
            ambience: "Water draining off old timber", choices: [
                Choice(title: "Cut the Hesper’s bell from its yoke", hint: "Good bronze for Hollin · lose 2 health hauling it", destination: "a2Council", requirement: Need.notFlag("wreck_bell", "You have the Hesper’s bell"), check: StatCheck(.might, 5), journalEntry: "You hauled the Hesper’s bell off the Teeth.") { s in s.hurt(2); s.inventory.append("Hesper’s bell"); s.mark("wreck_bell"); s.passNight() },
                Choice(title: "Search the captain’s cabin", hint: "Gain 14 silver", destination: "a2Council", requirement: Need.notFlag("wreck_searched", "Nothing left aboard")) { s in s.silver += 14; s.mark("wreck_searched"); s.passNight() },
                Choice(title: "Walk out past the last wreck", hint: "Toward the breathing ridge · the tide turns soon", destination: "deathTeeth") { _ in },
                Choice(title: "Climb back before the tide", hint: "Back to the council", destination: "a2Council") { _ in }
            ]),

        // MARK: The eve

        StoryScene(
            id: "a2Eve", chapter: "ACT II · THE WAKING", title: "The last night",
            body: "The spring tide comes at noon tomorrow. Tonight the headland is full of small fires and low voices. Somebody is sharpening a scythe. Somebody else is teaching a child the sleeping hymn, getting it slightly wrong.\n\nThe beam turns overhead. Each time it passes over the Teeth, the sea shivers.",
            ambience: "Low voices and a turning light", choices: [
                Choice(title: "Sit with Nessa", hint: "She is up in the lamp room", destination: "a2EveNessa", requirement: Need.all(Need.loyal("Nessa", 0), Need.notFlag("eve_nessa", "You have spoken"))) { s in s.mark("eve_nessa") },
                Choice(title: "Find Corwin", hint: "He is on the stair, alone", destination: "a2EveCorwin", requirement: Need.all(Need.loyal("Corwin", 0), Need.notFlag("eve_corwin", "You have spoken"))) { s in s.mark("eve_corwin") },
                Choice(title: "Walk the cliff with Kesh", hint: "She is watching the sea", destination: "a2EveKesh", requirement: Need.all(Need.loyal("Kesh", 0), Need.notFlag("eve_kesh", "You have spoken"))) { s in s.mark("eve_kesh") },
                Choice(title: "Sleep", hint: "Gain 4 health · the tide will not wait", destination: "a2Siege", journalEntry: "You slept a few hours on the eve of the spring tide.") { $0.heal(4) },
                Choice(title: "Keep watch all night", hint: "Gain 3 resolve", destination: "a2Siege", journalEntry: "You kept watch through the last night.") { $0.resolve += 3 }
            ]),
        StoryScene(
            id: "a2EveNessa", chapter: "ACT II · THE WAKING", title: "Nessa in the lamp room",
            body: "Nessa is polishing a lens that does not need polishing. “When I was small,” she says, “I thought the beam was for the ships. Ysolde said no. She said it was for the people on shore, so they would know someone was awake.”\n\nShe puts the cloth down. “Whatever happens tomorrow, I want to be the one who keeps it turning.”",
            ambience: "A cloth on glass", choices: [
                Choice(title: "Give her the lamp room", hint: "She keeps the beam turning in the siege", destination: "a2Eve", journalEntry: "Nessa will keep the beam turning tomorrow.") { s in s.mark("nessa_lamp"); s.bond("Nessa", 2) },
                Choice(title: "Ask her to stay by you instead", hint: "She will · gain 2 resolve", destination: "a2Eve") { s in s.resolve += 2; s.bond("Nessa", -1) }
            ]),
        StoryScene(
            id: "a2EveCorwin", chapter: "ACT II · THE WAKING", title: "Corwin on the stair",
            body: "Corwin is sitting on the forty-first step, oiling a sword that is already oiled. “I was a Warden for eleven years,” he says. “I lit the lamps every night. I never asked who paid for the oil.”\n\nHe looks down the stair, measuring it. “Three abreast, at the turn. A man could hold that for an hour, if he did not much mind the hour after.”",
            ambience: "Oil on steel", choices: [
                Choice(title: "Let him hold the turn of the stair", hint: "He takes the worst of the siege", destination: "a2Eve", journalEntry: "Corwin Hale will hold the turn of the stair.") { s in s.mark("corwin_stair"); s.bond("Corwin", 2) },
                Choice(title: "Tell him he is coming up to the lamp with you", hint: "He will argue, then agree · gain 2 resolve", destination: "a2Eve") { s in s.resolve += 2; s.bond("Corwin", 1) }
            ]),
        StoryScene(
            id: "a2EveKesh", chapter: "ACT II · THE WAKING", title: "Kesh on the cliff",
            body: "Kesh is lying flat on the cliff edge, watching hounds come up out of the surf in ones and twos. She has counted four hundred since dusk.\n\n“If the thing sleeps,” she says, “do they?”\n\nYou do not know. Neither does she. She strings her bow anyway.",
            ambience: "Surf far below", choices: [
                Choice(title: "Ask her to shoot from the gallery", hint: "Her arrows will thin the stair", destination: "a2Eve", journalEntry: "Kesh will shoot from the lens gallery tomorrow.") { s in s.mark("kesh_gallery"); s.bond("Kesh", 2) },
                Choice(title: "Lie on the cliff and count with her", hint: "Gain 2 resolve", destination: "a2Eve") { s in s.resolve += 2; s.bond("Kesh", 1) }
            ]),

        // MARK: The siege

        StoryScene(
            id: "a2Breach", chapter: "ACT II · THE WAKING", title: "The keeper’s cottage",
            body: "From the third landing you see it: hounds over the garden wall of the keeper’s cottage, where the children were sent to wait out the tide. Somebody has barred the door. Somebody is screaming behind it.\n\nThe lamp room is above you. The cottage is below. You will not get to both before the sea turns.",
            ambience: "Claws on a door", choices: [
                Choice(title: "Go back down for the children", hint: "Lose 4 health · they live", destination: "a2Lens", journalEntry: "You went back down for the children in the keeper’s cottage.") { s in s.hurt(4); s.mark("a2_children_saved"); s.renown += 3 },
                Choice(title: "Send your people down", hint: "Needs the muster · your allies go, you climb", destination: "a2Lens", requirement: Need.flag("a2_muster", "Nobody to send"), journalEntry: "Your people cleared the keeper’s cottage.") { s in s.mark("a2_children_saved") },
                Choice(title: "Keep climbing", hint: "The lamp first", destination: "a2Lens", journalEntry: "You kept climbing.") { s in s.mark("a2_cottage_lost") }
            ]),
        StoryScene(
            id: "a2Lens", chapter: "ACT II · THE WAKING", title: "The cracked lens",
            body: "When the reef heaves, the whole tower rings like a struck bell, and the great lens cracks from rim to centre. The beam splits into six weak fingers of light.\n\nWithout a full beam, nothing on the headland will see the bell-ringer. Including the hounds, who will go for whoever is loudest.",
            ambience: "Glass ticking as it cools", choices: [
                Choice(title: "Reset the shutters from Ysolde’s figures", hint: "Needs Ysolde’s finished sums from the lens workshop", destination: "a2LampGate", requirement: Need.flag("lens_reckoned", "Finish Ysolde’s calculation in Act I"), journalEntry: "You reset the shutters from Ysolde’s figures. The beam came back whole.") { s in s.mark("beam_whole") },
                Choice(title: "Let Ysolde mend it", hint: "She knows this lens better than her own face", destination: "a2LampGate", requirement: { s in Story.ysoldeHelps(s) && s.has("ysolde_stays") ? nil : "Ysolde must stand the vigil with you" }) { s in s.mark("beam_whole") },
                Choice(title: "Work it out under pressure", hint: "Angles and brass, with the tower shaking", destination: "a2LampGate", check: StatCheck(.wits, 6)) { s in s.mark("beam_whole") },
                Choice(title: "Feed the lamp from the oil-room and burn it brighter", hint: "Needs the oil-room key · a cracked beam, but a fierce one", destination: "a2LampGate", requirement: Need.item("Oil-room key")) { s in s.mark("beam_whole") },
                Choice(title: "Light it as it is", hint: "Six weak beams · the hounds will find the ringer", destination: "a2LampGate") { s in s.mark("beam_weak") }
            ]),
        StoryScene(
            id: "a2LampGate", chapter: "ACT II · THE WAKING", title: "The last stair",
            body: "Above the lens gallery, the last iron stair climbs to the lamp room. The trapdoor at the top is open. It should not be.",
            ambience: "An open trapdoor", choices: [
                Choice(title: "Climb into the lamp room", hint: "Nothing waits there", destination: "a2Lamp", requirement: { s in
                    s.has("cult_dispersed") || s.has("cult_slain") || s.has("cail_stopped") ? nil : "Someone is in the lamp room"
                }) { _ in },
                Choice(title: "Climb into the lamp room", hint: "Someone is already up there", destination: "a2Saboteur", requirement: { s in
                    s.has("cult_dispersed") || s.has("cult_slain") || s.has("cail_stopped") ? "Nobody is there" : nil
                }) { _ in }
            ]),
        StoryScene(
            id: "a2Saboteur", chapter: "ACT II · THE WAKING", title: "Cail at the lamp",
            body: "Brother Cail, the Tidebound’s leader in his cut-down abbey habit, stands by the lamp with a sledge in his hands. He has already broken two of the brass shutter arms. The bell, wherever you left it, is the next thing he means to break.\n\n“Let it sleep in the dark,” he says, “or let it wake in the dark. But not in the light. Never again in the light.”",
            ambience: "Brass ringing under a hammer", choices: [
                Choice(title: "You were warned he was coming", hint: "The market children saw him on the stair · stop him before he swings", destination: "a2Lamp", requirement: Need.flag("market_eyes", "Nobody warned you"), journalEntry: "The market children warned you, and you took Cail’s sledge before he swung.") { s in s.mark("cail_stopped") },
                Choice(title: "Talk the sledge out of his hands", hint: "He is shaking", destination: "a2Lamp", check: StatCheck(.presence, 7), journalEntry: "You talked Brother Cail out of the lamp room.") { s in s.mark("cail_stopped") },
                Choice(title: "Take it from him", hint: "Fight Cail in the lamp room", destination: "cailBattle") { _ in }
            ]),
        StoryScene(id: "cailBattle", chapter: "ENCOUNTER · THE LAMP ROOM", title: "Brother Cail",
                   body: "He swings the sledge at you instead of the lamp.",
                   ambience: "A sledge in a small room", choices: [])
    ]

    static let actTwoMoreEndings: [StoryScene] = [
        StoryScene(id: "a2KeeperEnd", chapter: "EPILOGUE", title: "The keeper rows out",
                   body: "Ysolde takes the bell out of your hands before you can stop her. “I silenced the coast,” she says. “I can do this.” She rows out to the Teeth alone and stands on its spine and rings the sleeping hymn until the sea comes back over her.\n\nIt sleeps. She does not come back. They hang her coat of bell-tongues in the lamp room, and every one of them rings now.",
                   ambience: "One bell, then the sea", choices: [])
    ]

    static let actTwoEncounters: [Encounter] = [
        Encounter(id: "emberBattle", name: "The Emberwick ring", subtitle: "A pack in daylight", health: 22, defense: 2, moves: [
            EnemyMove(name: "Closing ring", telegraph: "The ring tightens a step.", damage: 5, kind: .strike),
            EnemyMove(name: "Silent howl", telegraph: "Every head goes back at once.", damage: 4, kind: .drain),
            EnemyMove(name: "Rush", telegraph: "The biggest of them lowers its head and gathers.", damage: 10, kind: .heavy)
        ], rewardSilver: 3, rewardItem: nil, rewardXP: 16, victoryDestination: "a2EmberAfter", escapeDestination: "a2Council", victoryFlag: "ember_ring_broken"),
        Encounter(id: "cultBattle", name: "The Tidebound", subtitle: "Brother Cail and six of his faithful", health: 20, defense: 2, moves: [
            EnemyMove(name: "Gutting knives", telegraph: "Three of them come in low together.", damage: 5, kind: .strike),
            EnemyMove(name: "Boathook wall", telegraph: "They lock boathooks and hold.", damage: 0, kind: .guarded),
            EnemyMove(name: "Cail’s sermon", telegraph: "Cail starts to speak, and you find it hard to stop listening.", damage: 4, kind: .drain),
            EnemyMove(name: "Drag down", telegraph: "Hooks reach for your ankles.", damage: 8, kind: .heavy)
        ], rewardSilver: 6, rewardItem: nil, rewardXP: 16, victoryDestination: "a2CailAfter", escapeDestination: "a2Council", victoryFlag: "cult_slain"),
        Encounter(id: "cailBattle", name: "Brother Cail", subtitle: "A sledge, and nothing left to lose", health: 18, defense: 2, moves: [
            EnemyMove(name: "Sledge swing", telegraph: "He draws the sledge back over his shoulder.", damage: 9, kind: .heavy),
            EnemyMove(name: "Shoulder", telegraph: "He drops his weight and comes in close.", damage: 4, kind: .strike),
            EnemyMove(name: "Prayer", telegraph: "He stops, closes his eyes and prays.", damage: 0, kind: .guarded)
        ], rewardSilver: 0, rewardItem: nil, rewardXP: 18, victoryDestination: "a2Lamp", escapeDestination: "a2Lamp", victoryFlag: "cail_stopped")
    ]
}
