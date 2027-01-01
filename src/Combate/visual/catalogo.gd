# Gerado por tools/atlas.py
extends RefCounted
const CLASSES = {
  "fencer": {
    "attack": [
      1,
      10
    ],
    "ms": [
      50,
      50,
      50,
      50,
      50,
      50,
      50,
      50,
      50,
      50
    ],
    "total_ms": 500,
    "style": "melee",
    "duration": 0.5,
    "contact": 0.52,
    "death_time": 0.48,
    "guard": [
      11,
      2
    ],
    "death": [
      13,
      5
    ],
    "idle": [
      18,
      2
    ],
    "walk": 20
  },
  "bowman": {
    "attack": [
      1,
      5
    ],
    "ms": [
      75,
      75,
      100,
      130,
      65
    ],
    "total_ms": 445,
    "style": "bow",
    "duration": 0.55,
    "contact": 0.55,
    "death_time": 0.48,
    "guard": [
      6,
      1
    ],
    "idle": [
      7,
      2
    ],
    "up": [
      9,
      4
    ],
    "walk": 13
  },
  "spearman": {
    "attack": [
      1,
      4
    ],
    "ms": [
      100,
      75,
      100,
      125
    ],
    "total_ms": 400,
    "style": "spear",
    "duration": 0.49,
    "contact": 0.52,
    "death_time": 0.48,
    "guard": [
      5,
      1
    ],
    "throw": [
      6,
      3
    ],
    "death": [
      9,
      4
    ],
    "idle": [
      13,
      7
    ],
    "up": [
      20,
      3
    ],
    "north": [
      23,
      12
    ],
    "south": [
      35,
      2
    ],
    "walk": 37
  },
  "cavalryman": {
    "attack": [
      1,
      6
    ],
    "ms": [
      80,
      70,
      100,
      100,
      150,
      150
    ],
    "total_ms": 650,
    "style": "melee",
    "duration": 0.65,
    "contact": 0.56,
    "death_time": 0.48,
    "guard": [
      7,
      2
    ],
    "idle": [
      9,
      3
    ],
    "walk": 12
  },
  "mage": {
    "attack": [
      1,
      2
    ],
    "ms": [
      240,
      250
    ],
    "total_ms": 490,
    "style": "magic",
    "duration": 0.66,
    "contact": 0.57,
    "death_time": 0.85,
    "guard": [
      3,
      1
    ],
    "death": [
      4,
      16
    ],
    "idle": [
      20,
      2
    ],
    "walk": 22
  },
  "healer": {
    "attack": [
      1,
      3
    ],
    "ms": [
      130,
      170,
      180
    ],
    "total_ms": 480,
    "style": "magic",
    "duration": 0.66,
    "contact": 0.57,
    "death_time": 0.48,
    "guard": [
      4,
      1
    ],
    "death": [
      5,
      4
    ],
    "idle": [
      9,
      18
    ],
    "walk": 27
  },
  "guardian": {
    "attack": [
      1,
      6
    ],
    "ms": [
      85,
      100,
      125,
      50,
      50,
      50
    ],
    "total_ms": 460,
    "style": "melee",
    "duration": 0.58,
    "contact": 0.54,
    "death_time": 0.48,
    "guard": [
      7,
      2
    ],
    "walk": 9
  },
  "heavyinfantry": {
    "attack": [
      1,
      15
    ],
    "ms": [
      70,
      70,
      70,
      70,
      70,
      50,
      50,
      50,
      50,
      100,
      75,
      50,
      50,
      50,
      50
    ],
    "total_ms": 925,
    "style": "melee",
    "duration": 0.93,
    "contact": 0.58,
    "death_time": 0.48,
    "guard": [
      16,
      2
    ],
    "idle": [
      18,
      2
    ],
    "walk": 20
  },
  "sergeant": {
    "attack": [
      1,
      4
    ],
    "ms": [
      75,
      150,
      100,
      75
    ],
    "total_ms": 400,
    "style": "melee",
    "duration": 0.46,
    "contact": 0.54,
    "death_time": 0.48,
    "guard": [
      5,
      2
    ],
    "idle": [
      7,
      2
    ],
    "walk": 9
  },
  "horseman": {
    "attack": [
      1,
      12
    ],
    "ms": [
      100,
      100,
      100,
      70,
      70,
      70,
      70,
      70,
      70,
      70,
      70,
      70
    ],
    "total_ms": 930,
    "style": "melee",
    "duration": 0.93,
    "contact": 0.58,
    "death_time": 0.48,
    "guard": [
      13,
      2
    ],
    "death": [
      15,
      5
    ],
    "idle": [
      20,
      5
    ],
    "up": [
      25,
      12
    ],
    "north": [
      37,
      12
    ],
    "south": [
      49,
      12
    ],
    "walk": 61
  }
}
const ART = {"green0": [0, 0, 72, 72], "green1": [144, 0, 72, 72], "green2": [288, 0, 72, 72], "green3": [432, 0, 72, 72], "dry0": [576, 0, 72, 72], "dry1": [720, 0, 72, 72], "dry2": [864, 0, 72, 72], "dry3": [1008, 0, 72, 72], "hill0": [1152, 0, 72, 72], "hill1": [1296, 0, 72, 72], "hill2": [0, 144, 72, 72], "hill3": [144, 144, 72, 72], "soil0": [288, 144, 72, 72], "soil1": [432, 144, 72, 72], "soil2": [576, 144, 72, 72], "soil3": [720, 144, 72, 72], "pine0": [864, 144, 58, 63], "pine1": [1008, 144, 64, 81], "pine2": [1152, 144, 58, 63], "pine3": [1296, 144, 58, 63], "flowers0": [0, 288, 66, 72], "flowers1": [144, 288, 66, 72], "flowers2": [288, 288, 69, 72], "flowers3": [432, 288, 71, 72], "stones0": [576, 288, 53, 56], "stones1": [720, 288, 48, 64], "stones2": [864, 288, 52, 59], "stones3": [1008, 288, 52, 55], "desert-plant-small": [1152, 288, 45, 44], "fence-ne": [1296, 288, 33, 27], "farm-veg-spring": [0, 432, 72, 72], "rails-n-s": [144, 432, 31, 72], "keep-convex-tl": [288, 432, 35, 81], "keep-convex-tr": [432, 432, 39, 86], "castle-convex-l": [576, 432, 49, 74], "castle-convex-r": [720, 432, 46, 75], "keep-tile": [864, 432, 72, 72], "castle-tile": [1008, 432, 72, 72], "human": [1152, 432, 68, 63], "human-city": [1296, 432, 67, 64], "mine-abandoned": [0, 576, 63, 66], "rock1": [144, 576, 58, 63], "rock2": [288, 576, 61, 43], "rock3": [432, 576, 47, 54], "rock4": [576, 576, 54, 56], "castle-ruins": [720, 576, 57, 47], "temple-cracked1": [864, 576, 62, 70], "circle-magic-glow": [1008, 576, 137, 144], "tent-fancy-red": [1152, 576, 66, 72], "tent-shop-weapons": [1296, 576, 63, 52], "dwarven-doors-closed": [0, 720, 62, 57], "hammer": [144, 720, 30, 30], "anvil": [288, 720, 33, 21], "gold-coins-large": [432, 720, 64, 53], "straw-bale1": [576, 720, 55, 50], "dummy": [720, 720, 37, 49], "ball-blue": [864, 720, 40, 40], "armor": [1008, 720, 42, 39], "box": [1152, 720, 58, 47], "slab1": [1296, 720, 64, 35], "spear-n": [0, 864, 5, 33], "missile-n": [144, 864, 7, 25], "fireball-n": [288, 864, 88, 87], "whitemissile-n": [432, 864, 85, 65], "illuminates-aura": [576, 864, 140, 144], "flag-1": [720, 864, 20, 48], "flag-2": [864, 864, 20, 50], "flag-3": [1008, 864, 20, 48], "flag-4": [1152, 864, 20, 48], "fireball-impact-1": [1296, 864, 88, 81], "fireball-impact-2": [0, 1008, 88, 81], "fireball-impact-3": [144, 1008, 88, 81], "fireball-impact-4": [288, 1008, 88, 81], "fireball-impact-5": [432, 1008, 89, 92], "fireball-impact-6": [576, 1008, 89, 93], "fireball-impact-7": [720, 1008, 89, 96], "fireball-impact-8": [864, 1008, 89, 97], "fireball-impact-9": [1008, 1008, 88, 94], "fireball-impact-10": [1152, 1008, 84, 99], "fireball-impact-11": [1296, 1008, 71, 95], "fireball-impact-12": [0, 1152, 71, 87], "fireball-impact-13": [144, 1152, 73, 75], "fireball-impact-14": [288, 1152, 78, 74], "fireball-impact-15": [432, 1152, 78, 72], "fireball-impact-16": [576, 1152, 71, 72], "whitemissile-impact-1": [720, 1152, 75, 75], "whitemissile-impact-2": [864, 1152, 75, 75], "whitemissile-impact-3": [1008, 1152, 75, 75], "whitemissile-impact-4": [1152, 1152, 65, 65], "whitemissile-impact-5": [1296, 1152, 53, 61], "whitemissile-impact-6": [0, 1296, 59, 64], "whitemissile-impact-7": [144, 1296, 56, 62], "whitemissile-impact-8": [288, 1296, 64, 70], "halo1": [432, 1296, 83, 74], "halo2": [576, 1296, 83, 66], "halo3": [720, 1296, 83, 75], "halo4": [864, 1296, 83, 68], "halo5": [1008, 1296, 83, 75], "halo6": [1152, 1296, 83, 66], "ring": [1296, 1296, 48, 24], "shadow": [0, 1440, 48, 24], "grid": [144, 1440, 50, 44]}
