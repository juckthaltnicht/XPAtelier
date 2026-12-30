-- Ready-made looks. Everything a theme does not name goes back to the default.
local _, ns = ...

ns.THEMES = {
	{ id = "aurora", look = { glow = 8, glowColor = "8a5cff80", shine = 30 } },
	{ id = "classic", look = { shape = "square", rounding = 0, fill = "satin", fill1 = "4a45c8ff", fill2 = "a855f7ff", sheen = 0, bg = "3a3452c0", border = 0, shadow = 0, flow = 0, spark = 0, quest = "e08a00ff" } },
	{ id = "minimal", look = { rounding = 100, fill = "flat", fill1 = "f2f4f8ff", fill2 = "f2f4f8ff", quest = "8f9bb3ff", rested = "ffffff33", bg = "0e1016a6", border = 0, sheen = 0, shadow = 6, shadowAlpha = 45, flow = 0, spark = 0, textColor = "ffffffff" } },
	{ id = "dragon", look = { shape = "cut", rounding = 60, fill = "scales", fill1 = "c81e2eff", fill2 = "ff9a2eff", quest = "ffd34aff", rested = "ff6a3d59", bg = "1c0b0ce6", border = 3, borderColor = "c98a2eff", glow = 9, glowColor = "ff5a1e8c", figL = "a:dragon", figLMove = "breathe", particle = "dot", particleColor = "ffd27acc", particles = 14, sheen = 25, flow = 0 } },
	{ id = "frost", look = { fill = "crystal", fill1 = "3aa0ffff", fill2 = "b8f4ffff", quest = "ffffffd9", rested = "5a7dff80", bg = "0a1a2ee0", border = 2, borderColor = "bfeaffff", glow = 10, glowColor = "6fd0ff8c", particle = "snow", particleColor = "ffffffd9", particles = 12, particleSpeed = 25, flow = 0, shine = 35, rounding = 100, figL = "a:gem", figLMove = "bob" } },
	{ id = "slime", look = { fill = "liquid", fill1 = "2ecc71ff", fill2 = "b6ff5cff", quest = "ffe14aff", rested = "38d9c980", bg = "0c1f14e0", borderColor = "1f5a37ff", border = 3, figRun = "a:slime", figRunMove = "jump", particle = "bubble", particleColor = "eaffd9b3", sheen = 60, flow = 45 } },
	{ id = "royal", look = { shape = "scoop", rounding = 60, fill = "metal", fill1 = "b8862bff", fill2 = "ffe59aff", quest = "e04b5aff", rested = "5a8cff80", bg = "1a1420e6", border = 3, borderColor = "ffe08aff", sheen = 40, shine = 55, flow = 0, figL = "a:wing", figLSize = 84, figLMove = "wiggle", figR = "a:wing", figRSize = 84, figRMove = "wiggle", glow = 6, glowColor = "ffd86a66" } },
	{ id = "neon", look = { rounding = 100, fill = "flat", fill1 = "00e5ffff", fill2 = "ff2bd6ff", quest = "faff00ff", rested = "7a5cff80", bg = "05060ccc", border = 2, borderColor = "ff2bd6ff", glow = 18, glowColor = "ff2bd6cc", pulse = 55, sheen = 0, flow = 0, shine = 40, spark = 100 } },
	{ id = "storm", look = { shape = "point", rounding = 100, fill = "plasma", fill1 = "2a4bffff", fill2 = "9ad8ffff", quest = "ffd23fff", rested = "8a7dff80", bg = "080c1ee6", border = 2, borderColor = "5f7dffff", glow = 12, glowColor = "4a7dff99", pulse = 40, flow = 60, figRun = "a:bolt", figRunMove = "wiggle", sheen = 15 } },
	{ id = "night", look = { fill = "stars", fill1 = "2b2a72ff", fill2 = "9a6bffff", quest = "ffd98aff", rested = "6a8cff73", bg = "080816e6", border = 2, borderColor = "4a479eff", figL = "a:moon", figLMove = "bob", particle = "spark4", particleColor = "fff3c4e6", particles = 12, particleSpeed = 15, flow = 15, sheen = 15, glow = 8, glowColor = "6a5cff66" } },
	{ id = "candy", look = { fill = "stripes", fill1 = "ff5c9eff", fill2 = "ffb3d1ff", quest = "8ae6ffff", rested = "c79bff8c", bg = "3a1530d9", border = 3, borderColor = "ffffffff", figL = "a:heart", figLMove = "breathe", figR = "a:cat", figRMove = "bob", figRFlip = false, particle = "heart", particleColor = "ffffff99", particles = 8, particleSpeed = 25, flow = 40, sheen = 65 } },
	{ id = "forest", look = { shape = "scoop", rounding = 50, fill = "clouds", fill1 = "2f7d3aff", fill2 = "a7d65cff", quest = "f2b84bff", rested = "4fb3a680", bg = "14190ee6", border = 3, borderColor = "7a5a35ff", figL = "a:owl", figLMove = "wiggle", figR = "a:mushroom", figRMove = "breathe", figRFlip = false, particle = "leaf", particleColor = "d9ff9ecc", particles = 9, particleSpeed = 30, flow = 15, sheen = 20 } },
	{ id = "shadow", look = { shape = "cut", rounding = 100, fill = "clouds", fill1 = "3a1466ff", fill2 = "b23bffff", quest = "63ffa8ff", rested = "7a3bff73", bg = "09050fe6", border = 2, borderColor = "6d2bb0ff", glow = 14, glowColor = "8a2be299", pulse = 50, figL = "a:skull", figLMove = "bob", figRun = "a:ghost", figRunMove = "bob", flow = 35, sheen = 10 } },
	{ id = "engine", look = { shape = "cut", rounding = 40, fill = "carbon", fill1 = "ff7a1aff", fill2 = "ffc24aff", quest = "4adfffff", rested = "a0a8b880", bg = "15171ce6", border = 4, borderColor = "7d8694ff", ticks = 20, sheen = 20, flow = 0, shine = 25 } },
	{ id = "arcade", look = { shape = "square", rounding = 0, fill = "pixel", fill1 = "ff2e63ff", fill2 = "ffd23fff", quest = "08d9d6ff", rested = "8a7dff8c", bg = "10101cff", border = 3, borderColor = "f2f2f2ff", shadow = 0, sheen = 0, flow = 20, spark = 0, figRun = "a:frog", figRunMove = "jump", ticks = 10 } },
	{ id = "rainbow", look = { fill = "gloss", fill1 = "ff4d6dff", fill2 = "ffb84dff", rainbow = 45, quest = "ffffffcc", bg = "121218e0", border = 2, borderColor = "ffffffe6", figRun = "a:star", figRunMove = "spin", particle = "spark4", particles = 10, sheen = 40, flow = 0, glow = 10, glowColor = "ffffff59" } },
}

-- Colour pairs: from, to, completed quests, rested, background
ns.PALETTES = {
	{ "5b5cffff", "d65cffff", "ff9a1fff", "3f8cff8c", "12101cd9" }, { "3aa0ffff", "8ff0ffff", "ffd23fff", "6a7dff80", "0a1a2ee0" },
	{ "17b978ff", "a7ff83ff", "ffe14aff", "38c9d980", "0c1f18e0" }, { "c81e2eff", "ff9a2eff", "ffe27aff", "ff6a3d59", "1c0b0ce6" },
	{ "ff5c9eff", "ffc0a0ff", "8ae6ffff", "c79bff8c", "2c1426d9" }, { "b8862bff", "ffe59aff", "e04b5aff", "5a8cff80", "1a1420e6" },
	{ "00e5ffff", "ff2bd6ff", "faff00ff", "7a5cff80", "05060ccc" }, { "3a1466ff", "b23bffff", "63ffa8ff", "7a3bff73", "09050fe6" },
	{ "0f4c81ff", "2ec4b6ff", "ff9f1cff", "8ab6ff73", "071824e0" }, { "e0e6f0ff", "ffffffff", "8f9bb3ff", "ffffff33", "0e1016a6" },
	{ "ff512fff", "f09819ff", "4adfffff", "ffb08a66", "1c100ce0" }, { "6a3093ff", "ff6fd8ff", "ffd23fff", "7a8cff80", "160a1ee0" },
}
