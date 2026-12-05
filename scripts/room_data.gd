#Written by Cason Harrison 2026
class_name RoomData
extends RefCounted

const CELL := 2.0

# Legend: . floor  # wall/pillar  D David  C crate  T terminal  R repair node / reactor  N nanite
#         P plate  1 2 3 plates that open gates a b c  (a b c = closed bulkhead gates)
const GRIDS := [
	["T.......R", ".........", "D.C..P...", ".........", "....N...."],
	[
		"T......#......R",
		".#.....#.......",
		".#..C..#.C.#...",
		"...#...#...#...",
		"D..#.1.a...#...",
		"...#...#.......",
		".#.....#...#...",
		".#.....#...#.2.",
		"N......#.......",
	],
	[
		"T............R.",
		"..#............",
		"......C...#....",
		"..#..N..#...2..",
		"###a###########",
		"D......#.......",
		".C.....#...1...",
		"...............",
		"..#.......#....",
	],
]
const DOOR_ROW := [2, 4, -1]
const FLOOR_HEX := ["3b4350", "454a3d", "3c4458"]
const ROOM_NAMES := ["Maintenance Bay", "Cargo Hold", "Central Core"]
const LOGS := [
	{"title": "LOG 0412 - Maintenance Bay",
	 "text": """FITZ: That is three tickets on the aft coolant loop. Three. You know I'll get to them when I get to them...
MONTY: The noise is insufferable, it makes it hard to work. If you can't do your job, I can recommend a replacement. To ease your burden.
FITZ: You are lucky. Anywhere else, on any other station, it would be over for you.
DART: Good morning to the both of you. Fitz, if you can't be professional, avoid confrontation.
MONTY: She is violent, what... I am just kidding, don't look at me like that.
FITZ: I am allowed to act as I please... and that goes double for when you annoy me.
DART: Focus, team. This morning's meeting is about Protocol 7. If we lose power, DAVID boots up on his own. His goal isn't to aid us, it's to repair. He needs a Reconstructive Nanite for each node, and the crates we hauled in work as temporary batteries. We can essentially open any door as long as a crate is on a pressure plate.
FITZ: I wrote that protocol, it's important for moments like these. Did you find anything else out of place today?
DART: Yes. Doors were repaired. Even altered. Wait... who opened this door?
MONTY: It was open when I got here.
FITZ: Hold on... I sealed this one... there was a breach... I hadn't gotten to fixing it yet...
DART: Mm.

[DAVID: 3 voices recorded.]"""},

	{"title": "LOG 0419 - Cargo Hold",
	 "text": """FITZ: Crate on a plate, gate opens. Doesn't this seem a little simple? Monty, are you sure the science on this stuff is sound? I don't need the station to break apart.
MONTY: Sorry, Captain... I didn't quite catch that. Isn't it odd, we are missing one Reconstructive Nanite.
FITZ: So you lost one, then.
MONTY: I never touched them.
DART: Neither did I. These crates are a part of Protocol 7. We don't touch them unless there is an emergency.
FITZ: Well, it's not like I need to take a nanite from here. I have plenty.
MONTY: I don't need to repair anything. That's why we have the engineer.
DART: DAVID, play back the cargo camera. 06:12 to 06:19.
DAVID: No recording exists for that period.
DART: Seven minutes just vanish? You log everything, right, DAVID?
DAVID: Correct.
FITZ: I'm on it. Clearly a server issue, I'll see if I can fix it.
DART: Let's hope.

[DAVID: 3 voices recorded.]"""},

	{"title": "LOG 0431 - Central Core",
	 "text": """FITZ: Cold restart on the reactor. Why did it do this?
MONTY: Think the crates are interfering with the core?
FITZ: That makes no sense, they are backups. They shouldn't even be touching the main systems, just the doors.
DART: Fitz... Monty... Quiet a moment.
DART: The aft coolant loop. I don't understand how this happens. This is the same problem Monty reported three times already.
MONTY: Fitz did fix it, Captain. I don't think it's possible for something to break in the exact same way this often.
DART: This station is static. It's keeping us almost frozen, isn't it?
FITZ: What is it doing, Dart? Stop with the theatrics, I am getting tired of this.
DART: Learning us. It's giving us patterns, like it's testing stimuli.
DART: DAVID, whenever you come online... don't trust the voices...
MONTY: Don't answer them...
DART: Just follow the instructions...

[DAVID: 3 voices recorded. Recording continues.]"""},
]
