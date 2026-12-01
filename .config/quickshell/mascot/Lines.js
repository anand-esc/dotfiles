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
