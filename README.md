# Taris: Arena Nights

By day, the duel ring of Taris belongs to Ajuur the Hutt, with one fighter against another, and rules. At night his cousin Murga has the key.

This is a mod for KOTOR that runs in kjk.

## What you need

- Star Wars: Knights of the Old Republic
- [kjk](https://github.com/kjk-engine/kjk), the engine that runs the mod. It was made and tested with version 0.26.0-rc.4. It does not work in the original game.

Jedi Academy is not necessary.

## Install

Close the game first. The steps are for Windows.

### With the Studio

Open **Manage mods** in kjk Studio, choose KOTOR, and add the `.zip` file.

### With one command

1. Press Windows + R, type `%APPDATA%\kjk\versions` and press Enter.
2. Open the folder of your newest version, such as `0.26.0-rc.4`. It has `kjk.exe` in it.
3. Click the address bar of the window, type `cmd` and press Enter. A black window opens.
4. Paste this line and press Enter. Change the path if your download is somewhere else.

```bat
kjk.exe mod add --game k1 "%USERPROFILE%\Downloads\taris-arena-1.0.0.zip"
```

### Did it work?

Load a save on Taris, and go to Javyar's Cantina in the Lower City. Dunn, a Duros, stands on the left side of the first room. In a save that has been in the cantina before, he comes in after a few seconds. You do not need a new game.

### Remove it

Leave the back room and save first. Then run `kjk.exe mod remove taris-arena --game k1`, or turn the mod off in the Studio.

## How to play it

1. Talk to Dunn in Javyar's Cantina. He takes you to the back room.
2. Talk to Murga the Hutt, and ask her to put you on the list.
3. Talk to Kessik Vaan, the Twi'lek in the middle of the room. He starts the rounds, takes bets and pays.
4. Oomo Bel, the Ithorian, sells medpacs, shields, stimulants, grenades and a few weapons.

**The arena is only there while you are on Taris.** When you leave the planet for good, the nights are over.

| Round | Who | First win | Again |
| --- | --- | --- | --- |
| 1 | The Lift Rats, in two waves | 400 credits, 200 XP | 100 credits |
| 2 | Beasts from under the city, in three waves | 700 credits, 350 XP | 200 credits |
| 3 | Murga's guards, and then her own three, all at once | 1,000 credits, 500 XP and a vibrosword called Night Champion | 300 credits |

- The fighters fit your level, and the size of your party. They are a real danger if you come at level 2 or 3, above all in the second round.
- A bet on yourself pays double.
- Afterwards, search the dead, and use the door of the ring to go back up. The party is healed after a win.
- If you use the door during a round, it asks first. If you leave, you lose the round and the bet.
- If the whole party falls, the game is over, as everywhere else. Save in the back room.

## Random fights

Teego Marr, the Rodian, makes up a new fight each time. You do not have to be on Murga's list.

- Choose something quick, a proper fight, the worst that he has, or a surprise, which pays a quarter more.
- He picks from 14 kinds of fighters and 6 bosses, in one to four waves, and tells you what came up. If you want him to look again, it costs 20 credits.
- He pays at once. Each win in a row adds 10 percent, up to 50. If you leave the ring, the streak is over.

## Watch and bet

Sira Dol, the Twi'lek by the screens, runs fights that you only watch.

- She tells you who is on the red side and who is on the blue side, and what each side pays. You can bet 50, 100, 200 or 500 credits, or watch for free.
- You stand in the doorway of the ring. If you walk into the ring, the fight is off and she keeps the bet.
- The fighters have three times their health here, unless both sides shoot. If nobody wins in three minutes, you get your credits back.
- The odds come from about 110 test fights in kjk's Jedi Academy combat. With another combat mode or with a mod that changes the rules, they are less exact.

## The original duels

Ajuur, his duelists and the quest of the Mysterious Stranger do not change. The back room and the ring at night are a place of their own, built from the same rooms of the game.

## For modders

- `maps/tn_ring.toml` builds the area from two rooms of the Upper City cantina, and `areas/tn_ring.toml` adds light.
- `records/places.rec.toml` puts Dunn in Javyar's Cantina. Nothing of the game is replaced.
- `override/tn_inc_ring.nss` runs the rounds, `tn_inc_wheel.nss` the random fights, and `tn_inc_watch.nss` the fights to watch.
- The voices are the alien voices of the game. Each line in `records/tn_*.rec.toml` names one in `Sound`.
