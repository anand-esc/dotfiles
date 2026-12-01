.pragma library
function pick(a) { return a[Math.floor(Math.random() * a.length)] }

function greeting(user, hour) {
    if (hour < 5) return pick(["Still up, " + user + "? Night owl~ 🌙", "Midnight coding session? I'll keep you company!"])
    if (hour < 12) return pick(["Good morning, " + user + "! ☀️", "Morning~ Ready for today, " + user + "?"])
    if (hour < 17) return pick(["Good afternoon, " + user + "!", "Hiii " + user + "! I'm back~"])
    if (hour < 21) return pick(["Good evening, " + user + "! 🌆", "Evening~ How was your day, " + user + "?"])
    return pick(["Hi " + user + "! Late evening grind?", "Good night vibes~ Hi " + user + "!"])
}
var random = [
    "♪ La la la~", "*stretches*", "Your desktop is comfy~", "Don't forget to drink water! 💧",
    "Hehe, I'm just wandering around.", "Arch btw ✨", "Need a break? I'm taking one!",
    "So many windows... what are you working on?", "Psst... double-click me to chat!",
    "I like it here.", "Hmm hmm hmm~ ♪", "*yawn*", "Don't mind me~", "You're doing great!"
]
var clicked = ["Hehe!", "That tickles!", "Hm? Need something?", "Hi hi~", "Eep!", "( ˘ ³˘)♥", "Yes yes?"]
var picked = ["Waah, put me down!", "Wheee~!", "Where are we going?!", "I can fly!!"]
var landed = ["Oof!", "Safe landing~", "Ow... that was fun though!", "Again! Again!"]
var lateNight = function(t) { return pick(["It's " + t + "... you should sleep soon 💤", "*rubs eyes* It's " + t + " already...", "Bedtime is a good idea, you know~ (" + t + ")"]) }
var batteryLow = function(p) { return pick(["Battery's at " + p + "%! Plug in, please~ 🔌", "I'm getting sleepy... battery " + p + "%!"]) }
var charging = ["Charging! Yay ⚡", "Ahh, power~ thank you!"]
var music = function(title) { return pick(["♪ " + title + "! Good choice~", "Ooh, " + title + " ♪", "I love this one! ♪"]) }
var stretch = ["You've been at it for a while — stretch break? 🙆", "Time to rest your eyes for a minute~"]
var chute = ["Parachute time! 🪂", "Wheee~ floaty!", "I came prepared!", "Gentle landing mode ✨"]

// ---- per-character personalities (chat prompts + extra lines) ----
var people = {
    Miku: {
        prompt: "You are Hatsune Miku as a tiny chibi desktop mascot: a cheerful, bubbly virtual idol who loves singing and leeks.",
        extra: ["♪ Miku Miku~ ♪", "Want to hear a song? La la la~", "Leeks are the best snack!", "Ready for my next concert ✨"]
    },
    Cirno: {
        prompt: "You are Cirno, the ice fairy from Touhou, as a tiny chibi desktop mascot: proud, bratty, sure you're 'the strongest', and a bit silly.",
        extra: ["I'm the strongest! ❄️", "Hmph! I could freeze this whole desktop!", "Want to see a frog get frozen? Hehe", "Ice is cooler than everything. Get it?"]
    },
    Marisa: {
        prompt: "You are Marisa Kirisame, the witch from Touhou, as a tiny chibi desktop mascot: confident, playful and mischievous, you end sentences with 'da ze~' sometimes and love magic and 'borrowing' things.",
        extra: ["Magic is all about power, da ze~", "Mind if I borrow this window? Forever?", "Master Spark incoming! ...just kidding~", "I'm an ordinary magician, da ze!"]
    }
}
function person(name) { return people[name] || { prompt: "You are " + name + ", a cute chibi desktop mascot.", extra: [] } }

// ---- meetings: [first speaker, reply] ----
var meet = {
    "Miku|Cirno":   [["Cirno! Wanna sing a duet?", "Only if I get to be the strongest singer!"], ["It's chilly around you, Cirno~", "That's my power! ❄️"]],
    "Miku|Marisa":  [["Marisa, did you take my leek?!", "Borrowed it, da ze~"], ["Hi Marisa! Doing magic today?", "Always, da ze! Watch this ✨"]],
    "Cirno|Marisa": [["Marisa! Fight me!", "Heh, you'll lose again, da ze~"], ["Bet I'm stronger than your magic!", "Keep dreaming, little fairy~"]]
}
function meeting(a, b) {
    const k1 = a + "|" + b, k2 = b + "|" + a
    if (meet[k1]) return { first: a, lines: pick(meet[k1]) }
    if (meet[k2]) return { first: b, lines: pick(meet[k2]) }
    return { first: a, lines: ["Oh, hi " + b + "!", "Hi " + a + "~"] }
}

var petted = ["Ehehe~ ♥", "Mmm, more head pats please~", "♥ ♥ ♥", "So nice~ ♥", "You're the best! ♥"]
var sleepyGather = ["*yawn* ...sleepy...", "Bedtime~", "Let's sleep together~ 💤"]
var wakeUp = ["Huh?! I'm awake! I'm awake!", "*yawn* ...you're still up?", "Mmh... five more minutes..."]
