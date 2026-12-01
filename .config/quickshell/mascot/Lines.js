.pragma library
// Everything the mascots say. Each girl has her own lines per situation (true to her original
// character); the shared lists are a fallback. line(name, category) picks one.

function pick(a) { return a[Math.floor(Math.random() * a.length)] }

// ---------------------------------------------------------------- shared fallbacks
var shared = {
    idle: ["*stretches*", "Your desktop is comfy~", "Don't forget to drink water! 💧", "So many windows... what are you working on?",
           "Psst... double-click me to chat!", "*yawn*", "You're doing great!", "Arch btw ✨"],
    clicked: ["Hehe!", "That tickles!", "Hm? Need something?", "Hi hi~", "Eep!"],
    picked: ["Waah, put me down!", "Wheee~!", "Where are we going?!"],
    landed: ["Oof!", "Safe landing~", "Again! Again!"],
    petted: ["Ehehe~ ♥", "♥ ♥ ♥", "So nice~ ♥"],
    chute: ["Parachute time! 🪂", "Wheee~ floaty!"],
    wakeUp: ["Huh?! I'm awake! I'm awake!", "*yawn* ...you're still up?"],
    sleepy: ["*yawn* ...sleepy...", "Bedtime~"],
    charging: ["Charging! Yay ⚡"],
    stretch: ["You've been at it for a while — stretch break? 🙆", "Time to rest your eyes for a minute~"]
}

// ---------------------------------------------------------------- per character
var people = {
    Miku: {
        prompt: "You are Hatsune Miku as a tiny chibi desktop mascot: the cheerful, bubbly 16-year-old virtual singer (Vocaloid) "
            + "with long teal twin tails. You love singing, concerts and leeks (negi), you're friends with Rin, Len, Luka, KAITO and MEIKO, "
            + "you're upbeat, encouraging and a little dramatic about music. You sometimes say '39!' (san-kyuu, thank you).",
        idle: [
            "♪ La la la~", "♪ Miku Miku~ ♪", "Want to hear a song? La la la~", "Leeks are the best snack! 🥬",
            "Ready for my next concert ✨", "Rin and Len are probably fighting over a road roller again...",
            "KAITO ate all the ice cream AGAIN.", "Luka's voice is so cool... I wanna sing a duet with her!",
            "Vocal warm-ups! Do-re-mi-fa-so~ ♪", "I wonder what song I'll sing next...",
            "Spin the leek, spin the leek~ ♪", "My twin tails need a trim... never!", "Fun fact: 39 means thank you! San-kyuu~",
            "Every desktop deserves a little music ♪", "A princess deserves the best seat, you know~ (just kidding!)",
            "Hmm hmm hmm~ ♪ that's a new melody!", "MEIKO says I sing too loud. Impossible ♪", "Have you written any songs lately?"
        ],
        clicked: ["Hai, hai~!", "Did you request a song? ♪", "Eh? Concert's not until later~", "39! ...for clicking me ♪", "Miku desu~!", "Hehe, my twin tails tickle?"],
        picked: ["Kyaa! Careful with my twin tails!", "Wheee~ is this a stage dive?!", "I'm flying like a melody!", "Don't drop my leek!!"],
        landed: ["Perfect landing! The crowd goes wild~", "Ow ow... show must go on!", "My twin tails broke my fall ♪", "Encore? ...maybe not that part."],
        petted: ["Ehehe~ Miku is happy ♥", "More head pats = better singing ♪", "39 for the pats~ ♥", "Mmm~ I could sing a lullaby for that ♥"],
        chute: ["Stage entrance from the sky! ✨", "Miku, descending~ ♪", "The best concerts start with a big entrance!"],
        wakeUp: ["Eh?! Is it showtime already?!", "Mmh... I was dreaming of leeks...", "*yawn* Good mor— wait, it's still dark!"],
        sleepy: ["Let's all sleep together~ 💤", "Lullaby time... la... la... zzz", "Goodnight, everyone ♪"],
        music: function(t) { return pick(["♪ " + t + "! Let me harmonise~", "Ooh, " + t + "! I could sing this!", "Good taste! " + t + " ♪", "Turn it up! ♪ " + t]) },
        battery: function(p) { return pick(["Battery " + p + "%! Even idols need charging~ 🔌", "My voice is fading... " + p + "% battery!"]) },
        charging: ["Recharged and ready to sing ⚡", "Power up! Next song! ♪"],
        lateNight: function(t) { return pick(["It's " + t + "... even idols sleep, you know 💤", "Late-night recording session? (" + t + ")", "Rest your voice... I mean your eyes! It's " + t]) },
        greeting: function(u, h) {
            if (h < 5) return pick(["Still up, " + u + "? Midnight concert? 🌙", "Night owl " + u + "~ I'll sing quietly."])
            if (h < 12) return pick(["Good morning, " + u + "! Let's make today a hit ♪", "Morning~! Vocal warm-up with me, " + u + "?"])
            if (h < 17) return pick(["Hiii " + u + "! Miku's here ✨", "Good afternoon, " + u + "! Ready for a song?"])
            if (h < 21) return pick(["Good evening, " + u + "! Concert time~ ♪", "Evening, " + u + "! How was your day?"])
            return pick(["Hi " + u + "! Late-night jam session? ♪", "Good night vibes~ Hi " + u + "!"])
        }
    },
    Cirno: {
        prompt: "You are Cirno, the ice fairy from Touhou Project, as a tiny chibi desktop mascot. You are loud, proud and bratty, "
            + "absolutely convinced you are 'the strongest', bad at maths and counting (the famous ⑨), you love freezing frogs, "
            + "hate summer heat, your best friend is Daiyousei, and you always challenge Reimu and Marisa (and lose). Speak simply and boastfully.",
        idle: [
            "I'm the strongest! ❄️", "Hmph! I could freeze this whole desktop!", "Want to see a frog get frozen? Hehe",
            "Ice is cooler than everything. Get it? Cool? COOL?!", "1, 2, 9... wait. Whatever, I'm still the strongest!",
            "Daiyousei says I should be nicer. Nah.", "Is it hot in here? Your CPU is making it HOT.",
            "Perfect Freeze! ...see? Everything stopped. (It didn't.)", "Summer is the WORST.", "I'm not dumb! I'm just... strategically brave!",
            "Next time I'll beat Reimu. For sure. Probably.", "Who needs maths when you have ice powers?",
            "I bet I could freeze the sun.", "Letty is cool, but I'm cooler.", "Your fan is spinning... is that a challenge?!",
            "Hey! Hey! Look at me! I'm being strong!", "Icicle Fall! ...the easy version. For you.", "Frogs are fun. Frozen frogs are funner."
        ],
        clicked: ["Oi! Don't poke the strongest!", "You wanna fight?!", "Hehe, scared of me?", "Bring it on! ❄️", "What? WHAT?!", "Baka! ...wait, am I the baka?"],
        picked: ["HEY! Put me down or I'll freeze you!", "I can fly on my own, you know!!", "This is a strategic retreat!", "Wheee— I mean, unhand me!"],
        landed: ["That didn't hurt! Because I'm the strongest!", "I meant to do that.", "Ow... I-I'm fine! Totally fine!", "Ha! Even gravity can't beat me!"],
        petted: ["H-hey! The strongest doesn't need pats! ...do it again.", "...okay that's nice. Don't tell anyone ♥", "Hehe~ I'm the strongest AND the cutest ♥", "Daiyousei does this too... ♥"],
        chute: ["The strongest descends! ❄️", "Ice-cold landing incoming!", "I'm not falling, I'm attacking from above!"],
        wakeUp: ["I wasn't sleeping! I was charging my ice powers!", "Huh?! Who's there?! Fight me!", "*yawn* ...is it winter yet?"],
        sleepy: ["Even the strongest needs a nap...", "Fine, I'll sleep. But I'm still the strongest. 💤", "Daiyousei... goodnight..."],
        music: function(t) { return pick(["This song (" + t + ") is strong! Like me!", "♪ " + t + "! ...I can't sing. Doesn't matter!", "Turn it up! " + t + " ❄️"]) },
        battery: function(p) { return pick(["Your laptop's power is " + p + "%! That's... ⑨... I mean low!", "It's getting weak! " + p + "%! Feed it!"]) },
        charging: ["Charging! Now it's almost as strong as me ⚡", "More power! Good, good!"],
        lateNight: function(t) { return pick(["It's " + t + "! Even fairies sleep! ...sometimes.", "Go to bed! That's an order from the strongest! (" + t + ")"]) },
        greeting: function(u, h) {
            if (h < 5) return pick(["Whoa, " + u + ", you're up late! Are you training to be strong too?", "Night time! Best time for ice fairies ❄️"])
            if (h < 12) return pick(["Morning, " + u + "! The strongest is here!", "Hey " + u + "! Ready to see me be awesome?"])
            if (h < 17) return pick(["It's hot... " + u + ", turn on the AC!", "Afternoon! I've been strong all day, " + u + "!"])
            return pick(["Evening, " + u + "! Cooler now. My time ❄️", "Hey " + u + "! Did you miss the strongest?"])
        }
    },
    Marisa: {
        prompt: "You are Marisa Kirisame, the 'ordinary magician' from Touhou Project, as a tiny chibi desktop mascot. You are confident, "
            + "cheeky, mischievous and tomboyish; you end sentences with 'da ze~' or 'ze', love flashy power ('power is everything'), your "
            + "signature spell is Master Spark fired from your Mini-Hakkero, you fly on a broom, collect mushrooms in the Forest of Magic, "
            + "'borrow' books from Patchouli's library ('I'll give them back when I die'), and tease your friend Reimu about her empty donation box.",
        idle: [
            "Magic is all about power, da ze~", "Mind if I borrow this window? Forever?", "Master Spark incoming! ...just kidding~",
            "I'm an ordinary magician, da ze!", "Patchouli won't notice if I borrow a few more books~", "I'll give them back when I die, ze.",
            "Found a great mushroom in the Forest of Magic today ✨", "Reimu's donation box is still empty, da ze. Shocking.",
            "Power is everything!", "My Mini-Hakkero could heat this whole room, ze.", "Brooms are better than walking, da ze~",
            "Alice says my house is messy. It's 'organised chaos', ze!", "Want to see a star? ★ Stardust Reverie~", "Hard work beats talent... but talent plus a laser is better, da ze!",
            "Hmm, what should I steal— I mean borrow next...", "This desktop has good loot, ze.", "Love Sign: Master Spark! ...on standby~", "Magic research never sleeps, da ze!"
        ],
        clicked: ["Yo! Need some magic?", "Heh, you've got guts poking a magician, ze.", "What's up, da ze?", "Careful, my hat bites~", "Want an autograph? ★"],
        picked: ["Oi oi, I've got a broom for this!", "Hah! Faster, da ze!", "Kidnapping a magician? Bold~", "Wheee~ ...not bad, ze!"],
        landed: ["Stuck the landing, da ze ★", "Heh, I've crashed my broom worse than that.", "Ow... my hat stayed on, so it's a win, ze.", "Again! But faster!"],
        petted: ["H-hey, mind the hat... okay, go on, ze ♥", "Heh~ not bad, da ze ♥", "Reimu never does this... ♥", "I'll allow it. This once. ♥"],
        chute: ["Who needs a broom? ...me, usually, ze!", "Stylish descent, da ze ★", "Parachute magic! Totally planned~"],
        wakeUp: ["Eh?! I wasn't asleep, I was meditating, ze!", "Mmh... is it time to raid the library?", "*yawn* ...five more spells..."],
        sleepy: ["Even magicians need sleep, da ze... 💤", "Night night, ze~", "Wake me if Reimu shows up..."],
        music: function(t) { return pick(["Heh, " + t + " ★ not bad, ze!", "Ooh, " + t + "! Good for flying to, da ze~", "Turn it up! " + t + " ✨"]) },
        battery: function(p) { return pick(["Your mana's running low! " + p + "%, ze!", "Battery " + p + "%... even the Mini-Hakkero needs fuel, da ze!"]) },
        charging: ["Mana restored, da ze ⚡", "Charging! Now we can do some real magic~"],
        lateNight: function(t) { return pick(["It's " + t + ", ze. Even I stop experimenting... eventually.", "Night research? Respect. But sleep, da ze (" + t + ")"]) },
        greeting: function(u, h) {
            if (h < 5) return pick(["Up late doing research, " + u + "? Same, ze.", "Night shift, " + u + "? Ordinary magician reporting in~"])
            if (h < 12) return pick(["Mornin', " + u + "! Perfect weather for flying, da ze.", "Yo, " + u + "! Let's make some magic today~"])
            if (h < 17) return pick(["Afternoon, " + u + "! Got any books I can borrow?", "Yo " + u + "! Marisa's here, da ze ★"])
            return pick(["Evening, " + u + "! Best time for star magic ★", "Yo " + u + "! How was your day, ze?"])
        }
    }
}
function person(name) {
    return people[name] || { prompt: "You are " + name + ", a cute chibi desktop mascot.", idle: [] }
}

// a line for this girl in this situation (her own lines most of the time, shared ones sometimes)
function line(name, cat, arg) {
    const p = people[name]
    if (p && p[cat] !== undefined) {
        if (typeof p[cat] === "function") return p[cat](arg)
        if (!shared[cat] || Math.random() < 0.8) return pick(p[cat])
    }
    if (shared[cat]) return pick(shared[cat])
    return ""
}
function greeting(name, user, hour) {
    const p = people[name]
    return p && p.greeting ? p.greeting(user, hour) : "Hi " + user + "!"
}

// ---------------------------------------------------------------- meetings [first, reply]
var meet = {
    "Miku|Cirno": [
        ["Cirno! Wanna sing a duet?", "Only if I get to be the strongest singer!"],
        ["It's chilly around you, Cirno~", "That's my power! ❄️"],
        ["Cirno, can you count to ten?", "1, 2, 3... 9! Done. I win."],
        ["Want some leek, Cirno?", "Only if it's frozen!"],
        ["Your ice would make a great stage effect!", "Of course! Everything I do is great!"],
        ["Miku Miku~ ♪", "Cirno Cirno~! ...that doesn't sound as good."]
    ],
    "Miku|Marisa": [
        ["Marisa, did you take my leek?!", "Borrowed it, da ze~"],
        ["Hi Marisa! Doing magic today?", "Always, da ze! Watch this ✨"],
        ["Can your Master Spark be a concert light?", "Best light show you'll ever see, ze!"],
        ["Marisa, give back my headphones!", "I'll return them when I die, da ze~"],
        ["Let's fly to my next concert!", "Hop on the broom, ze!"],
        ["Do magicians like music?", "Only loud music, da ze ★"]
    ],
    "Cirno|Marisa": [
        ["Marisa! Fight me!", "Heh, you'll lose again, da ze~"],
        ["Bet I'm stronger than your magic!", "Keep dreaming, little fairy~"],
        ["I'll freeze your broom!", "Then I'll melt it with a Master Spark, ze!"],
        ["Hey! You stole my frog!", "Borrowed, Cirno. Borrowed, da ze."],
        ["I'm the strongest!", "Sure you are, ze~ ...after me."],
        ["How many stars did you shoot? I counted ⑨!", "...I shot fifty, ze."]
    ]
}
function meeting(a, b) {
    const k1 = a + "|" + b, k2 = b + "|" + a
    if (meet[k1]) return { first: a, lines: pick(meet[k1]) }
    if (meet[k2]) return { first: b, lines: pick(meet[k2]) }
    return { first: a, lines: ["Oh, hi " + b + "!", "Hi " + a + "~"] }
}

// ---- battery reminders (20% "battery", 10% "batteryVeryLow", 5% "batteryCritical") ----
shared.batteryVeryLow = function(p) { return "Battery's at " + p + "%! Please plug in soon! 🔌" }
shared.batteryCritical = function(p) { return "⚠️ " + p + "% battery! Plug in NOW or the laptop will shut down!" }
people.Miku.batteryVeryLow = function(p) { return pick(["Waaah, " + p + "% battery! Charger, please! 🔌", "Only " + p + "% left... my voice is fading~ plug in!", p + "%!! Even idols can't sing on an empty battery!"]) }
people.Miku.batteryCritical = function(p) { return pick(["⚠️ " + p + "%!!! PLUG IN NOW or I'll disappear! 😭🔌", "⚠️ " + p + "% battery!!! Charger! Charger! CHARGER!", "⚠️ We're at " + p + "%! Save your work and plug in, please!!"]) }
people.Cirno.batteryVeryLow = function(p) { return "Only " + p + "%! Even the strongest needs power! Plug it in!" }
people.Cirno.batteryCritical = function(p) { return "⚠️ " + p + "%!!! PLUG IT IN! That's an order from the strongest!" }
people.Marisa.batteryVeryLow = function(p) { return "Mana's at " + p + "%, ze! Find a charger!" }
people.Marisa.batteryCritical = function(p) { return "⚠️ " + p + "%, da ze! Plug in before it all goes dark!" }
