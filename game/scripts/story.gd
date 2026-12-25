class_name Story
extends RefCounted
## Every line of Ashes of the Inner Dark. [method dialogue] turns a list of [speaker, text] pairs into
## an MDSDialogueData ("Wren" lines are the player's, shown on the right with her portrait).

const PIP_INTRO := [
	[
		["Pip", "Oh! You're awake. You're really here!"],
		["Wren", "...Where is here?"],
		["Pip", "The Inner Dark. Your dark. Every lane and every lamp down here is you."],
		["Pip", "Seven lanterns used to burn in your heart. Seven demons grew in the dark and put them out."],
		["Wren", "Then let them stay out."],
		["Pip", "Ha! You don't mean that. You came down here holding a lantern, didn't you?"],
		["Pip", "The first demon is Dread. It waits at the end of the Cinder Lanes. Follow the ash, and rest at the benches. They remember you."],
	],
	[
		["Pip", "Murkhollow. Don't listen to the whispers. They all sound like you, but they never finish a sentence."],
		["Wren", "What are they saying?"],
		["Pip", "'Are you sure?' Over and over and over. Murmur grows fat on it."],
	],
	[
		["Pip", "This was the chapel. You used to sing here, remember? Now it's all thorns."],
		["Wren", "I stopped singing."],
		["Pip", "Wrath didn't stop. He's been shouting this whole time."],
	],
	[
		["Pip", "Shh. It's so quiet here. Everything you never said out loud sank to the bottom."],
		["Wren", "...Mother used to sing by the well."],
		["Pip", "She still does. Down here she never stops."],
	],
	[
		["Pip", "Mirrorglass. I don't like it here. Every mirror shows you from your worst side."],
		["Wren", "Maybe it shows the truth."],
		["Pip", "That's exactly what Vesper wants you to think."],
	],
	[
		["Pip", "The Archives. Every 'what if' you ever thought is filed here. Some shelves go on forever."],
		["Wren", "What if I'd lit the lamp. What if I'd walked him home."],
		["Pip", "See? You're adding to it right now!"],
	],
	[
		["Pip", "This is the bottom. The Hollow Heart."],
		["Pip", "Wren... the last one. It's going to look like you."],
		["Wren", "I know."],
		["Pip", "It's going to sound like you, too."],
		["Wren", "I know, Pip. Stay close."],
	],
]

const PIP_TALK := [
	[["Pip", "Dread smells fear. So maybe don't run? Unless you're running AT it. That's allowed."],
		["Pip", "Press UP at a bench to rest. Resting heals you and saves your way."]],
	[["Pip", "If a ledge is too high, take a second breath. You've got more in you than you think."]],
	[["Pip", "Thorns hurt, but walls are just walls. Bounce between them!"],
		["Pip", "And hit the eyes in the walls first. They never blink at the right time."]],
	[["Pip", "Some gaps are too wide to jump. Hold JUMP while you fall, and let your cloak carry you."]],
	[["Pip", "Mirrored walls are only reflections. Hit them hard enough and they shatter."]],
	[["Pip", "See the glowing rings? Press GRAPPLE near one and the roots will pull you to it."]],
	[["Pip", "The way down is through the floor. Hold DOWN and DASH in the air to fall like a star."]],
]

const BRANNOC := [
	[["Brannoc", "Ha. Wren of Mill Lane, as I live and don't breathe."],
		["Brannoc", "I've oil and odds and ends, if you've ash shards to trade. A lamp doesn't ask whether it deserves to burn."]],
	[["Brannoc", "Back again. Good. Lamps only go out when nobody comes back to tend them."]],
	[["Brannoc", "You've got thorns in your cloak, girl. Wear them. They mean you went through."]],
	[["Brannoc", "Wet feet? Grief does that. Buy some oil and keep your wick dry."]],
	[["Brannoc", "Don't look at the mirrors too long. They charge by the minute."]],
	[["Brannoc", "I filed a 'what if' once. Then I lit the lamp anyway. That's the whole trick."]],
	[["Brannoc", "Last stop before the bottom. Whatever's down there, you're bigger than it. I taught you to be."]],
]

## [threshold tablet, shrine tablet] per level: [title, text].
const LORE := [
	[["The Lamp on Mill Lane", "Her post was the last lamp on Mill Lane. On the night of the Burning it stood cold. She had been afraid of the dark lane, so the dark lane was all anyone had."],
		["Ember Step", "Brannoc's first lesson: 'When the fire comes, you don't back away. You step through it, quick, before it knows you're there.'"]],
	[["The Letters Never Sent", "She wrote to the fire watch, to the mayor, to Tamsin's teacher. She never sent a single letter. What if it was wrong? What if it was cruel? What if it was true?"],
		["Second Breath", "When you think you've jumped as high as you can, breathe. Then jump again."]],
	[["The Fire Watch", "She screamed at the fire watch until her voice gave out. She screamed at the mayor, and at the rain that came too late. Then, alone, she screamed at herself, and never stopped."],
		["Thornclimb", "Even thorns can be climbed, if you stop fighting them and start using them."]],
	[["The Empty Chair", "For a year the family set four places at the table. Nobody could bear to be the one who took his chair away."],
		["Mourning Veil", "Grief is heavy. But held the right way, a heavy cloak can catch the wind."]],
	[["The Whispered Name", "At the market they lowered their voices when she passed. 'That's the lamplighter.' She stopped going to the market. Then she stopped going anywhere."],
		["Shatterlight", "Some walls are only reflections. Strike them with your whole heart and they break."]],
	[["Index Card #7,342,118", "WHAT IF she had lit the lamp? OUTCOME: unknown. WHAT IF she had walked him home? OUTCOME: unknown. WHAT IF... (the card continues on the back, then on another card, and another)"],
		["Rootline", "You can't change where the roots go. But you can hold on to them and pull yourself forward."]],
	[["The Night Itself", "Tamsin had gone to the mill to fetch flour. The lane was dark. He was nine years old. That is all. That is all it ever was."],
		["Heartfall", "Sometimes the only way out is down, through the floor of your own heart. Hold DOWN and DASH in the air."]],
]

const BOSS_INTRO := [
	[["Dread", "Little lamplighter. I know your smell. Smoke, and running feet."],
		["Dread", "You ran from Mill Lane. You ran from the fire. You run from his name every day."],
		["Wren", "I'm not running now."],
		["Dread", "Then come closer... and see how big I really am."]],
	[["Murmur", "Are you sure you can... / sure you should... / sure it wasn't..."],
		["Murmur", "ARE YOU EVER SURE?"],
		["Wren", "No. I'm not sure."],
		["Murmur", "Then turn back, turn back, turn back..."],
		["Wren", "I don't need to be sure to keep going."]],
	[["Wrath", "THEY were late! THE RAIN was late! Someone has to PAY for it!"],
		["Wren", "Someone did. Everyone did."],
		["Wrath", "Then it was YOU. It was always YOU. I'll cut it out of you!"]],
	[["Lament", "My child... you came home. Stay. Stay down here with me, where nothing ever changes."],
		["Wren", "Mother?"],
		["Lament", "Not your mother. Your mourning. Close your eyes. Sink. It's warm down here."],
		["Wren", "It isn't warm. It's just still."]],
	[["Vesper", "Look at you. The lamplighter who let the lamps go dark. Shall I show you what they see?"],
		["Wren", "You only show me what I'm afraid they see."],
		["Vesper", "And what's the difference, darling?"]],
	[["The Archivist", "Ah. Patron Wren. Your file is the largest in the collection. Seven million alternatives, and counting."],
		["Wren", "Close the file."],
		["The Archivist", "Close it? But in one of them, he LIVES!"],
		["Wren", "And in all of them, I'm still here. Close it."]],
	[["The Hollow", "Hello, me."],
		["Wren", "Hello."],
		["The Hollow", "Everything that burned is ours. The lamp, the lane, the boy. Lie down. Let the dark keep us."],
		["Wren", "I've been lying down for seven years."],
		["The Hollow", "Then lie down for eight."]],
]

const BOSS_DEFEAT := [
	[["Dread", "You... stood. Why did you stand?"],
		["Wren", "Because you were never as big as the dark around you."],
		["Dread", "Then I was only... a dog barking at a shadow."]],
	[["Murmur", "...she doesn't... need to be sure..."],
		["Murmur", "...then what... were we for...?"],
		["Wren", "You were for keeping me safe. You just kept me too safe."]],
	[["Wrath", "I only wanted it... to be someone's fault."],
		["Wren", "I know. A fault would have been easier than an accident."]],
	[["Lament", "If you leave... you'll forget him."],
		["Wren", "No. I'll carry him. I just won't drown in him."],
		["Lament", "...Then carry me too. Gently."]],
	[["Vesper", "Without me... who will make you small enough to hide?"],
		["Wren", "No one. I'm done hiding."],
		["Vesper", "How... unbecoming. How... brave."]],
	[["The Archivist", "Unfiled... unindexed... What will I DO with myself?"],
		["Wren", "Rest. You've read enough."]],
	[["The Hollow", "Go on, then. Finish it. Put out the last of me."],
		["Wren", "No."],
		["The Hollow", "...No?"],
		["Wren", "You're not a demon. You're just me. The part that thought it deserved to burn."],
		["Wren", "I forgive you. I forgive us."],
		["The Hollow", "...Oh. ...It's warm."]],
]

const DAWN := [
	["Pip", "You did it. All seven lanterns. Can you feel how warm it is?"],
	["Wren", "Pip... who are you, really?"],
	["Pip", "Can't you tell? I'm the part of you that never stopped loving him."],
	["Pip", "He laughed like this, didn't he? Hehe!"],
	["Wren", "...Yes. Exactly like that."],
	["Pip", "Then keep me. Keep the laugh. And wake up, Wren. It's morning."],
]

const ABILITIES := [
	["dash", "Ember Step", "Press DASH to burst forward along the ground, quick enough to cross fire."],
	["double_jump", "Second Breath", "Press JUMP again in the air to jump a second time."],
	["wall_jump", "Thornclimb", "Slide down walls and press JUMP to leap off them. Bounce between walls to climb."],
	["glide", "Mourning Veil", "Hold JUMP while falling to drift on your cloak across wide chasms."],
	["super_attack", "Shatterlight", "Your blade now shatters mirrored walls."],
	["grapple", "Rootline", "Press GRAPPLE near a glowing ring to pull yourself to it."],
	["ground_pound", "Heartfall", "Hold DOWN and press DASH in the air to slam down and break cracked floors."],
]

static func dialogue(lines: Array, id := "") -> MDSDialogueData:
	var d := MDSDialogueData.new()
	d.id = id
	var out: Array[MDSDialogueLine] = []
	for pair in lines:
		var l := MDSDialogueLine.new()
		l.speaker = str(pair[0])
		l.text = str(pair[1])
		l.from_player = l.speaker == "Wren"
		out.append(l)
	d.lines = out
	return d
