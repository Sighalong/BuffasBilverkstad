# How the bugs were found

What goes wrong when unpatched ScummVM 2026.4.0 runs *Mulle Meck bygger bilar*, why, and how each patch fixes it.
Numbers are patch numbers (`patches/NNN-*.patch`); [PATCHES.md](PATCHES.md) lists every patch in one line.

## The disc

The CD (114 MB) is a hybrid disc mastered with Toast 3.0.5:

- an Apple partition map with a classic **HFS** volume for Mac OS. Modern macOS can't mount it.
- an **ISO 9660** volume with the Windows version, which is the one used here. `bsdtar` reads it directly.

The Windows side holds `DATA/` (the `MULLE32.EXE` projector, the `DATA.CST` save cast, `FILEIO.X32`), `MOVIES/`
(`00.CXT` with the shared scripts, `LBSTART.DXR`, and the scenes `02`-`94`) and `XTRAS/` (KeyPoll, PrintOMatic).

ScummVM knows the game as `garygadget1-win-sv` (Director 6, `MULLE32.EXE`, 1512594 bytes).

**FileIO.** The projector calls `new(xtra("fileio"))` to look for the CD. On the disc `FILEIO.X32` is in `DATA/`; the
original installer put it with the other Xtras. That's why the game folder needs a copy of it in `XTRAS/`.

## The scenes

| Movie | Scene | Movie | Scene |
|---|---|---|---|
| LBSTART | publisher logo | 08 | diploma |
| 10 | name screen and intro | 12 | credits |
| 03 | garage | 13 | file window of the album (opens in its own window) |
| 02 | junkyard | 18 | quit window |
| 04 | yard | 82-92, 94 | places reached by car |
| 05 | driving | 93 | visit with a part as the gift |
| 06 | photo album (save and load cars) | | |

The game keeps all progress in text members of the cast `data` (`DATA.CST`). On a real Windows PC, Director wrote
the cast file itself; here patch 003 writes the members to `mulle-data.sav` in ScummVM's save folder.

## Early fixes

| Patch | What you saw | Cause | Fix |
|---|---|---|---|
| 001 | `count(VOID)` on the name screen | `sendSprite` right after `go(#next)` hit an empty channel | `Score::applyPendingJump()`, called from `b_sendSprite` |
| 001 | `Could not evaluate initializer params` | `createScriptInstance` called `execute()` while another handler was running, which ran the outer handler too | `execute(callFrame)` plus a relative stack check (lingo-events.cpp) |
| 001 | `getAt` out of bounds, `STUB: scriptInstanceList` | `the scriptInstanceList of sprite` wasn't implemented | Implemented get/set (lingo-the.cpp) |
| 001 | `init` called with no `me` during beginSprite | beginSprite was sent channel by channel, before higher channels had instances | Create all instances first, then send beginSprite (lingo-events.cpp) |
| 001 | `new(#field, castLib "data")` went to behavior 49's `on new` | D6 score-script handlers were registered as globals | Only register them as globals for D<6 (lingo-bytecode.cpp) |
| 001 | `Call to undefined handler 'new'` | No `new(#type, castLib)` builtin | `LB::b_new` clones an existing member of that type |
| 001 | New player name rejected, then an assertion crash | The duplicated member had no CastMemberInfo, so the name couldn't be set; `deleteAt(list, 0)` asserted | Always create the info record; `deleteAt` raises a Lingo error instead |
| 001 | Game freezes after you enter a name (endless recursion) | `on save me` calls `save(castLib "data")`, and ScummVM routed that to the object's own `save` | `LC::call`: for D5+, a builtin wins over the caller's own same-named handler unless an object is passed first (lingo-code.cpp) |
| 001 | Empty-stack assertion when leaving the name screen | `go("IntroStart")` inside a `sendSprite` chain froze the Lingo state from a nested `execute()`, so the outer `sendSprite` popped from an empty stack | A nested `execute(targetFrame)` runs to completion, and only the outermost one freezes (lingo.cpp) |
| 001 | Empty-stack assertion when leaving the name screen (the real cause) | `func_goto` killed the old frame's behaviors synchronously, including the one running the handler, and their endSprite froze the wrong state | Skip that early kill for D6+, since `Score::update()` kills them before the jump anyway (lingo-funcs.cpp) |
| 001 | Crash on entering the garage (03.DXR) | A behavior script with its own `on new me, x` (DrawCar) was queued by `LC::call` but never run before its result was popped | Run the queued frame with `execute(newFrame)` in `createScriptInstance` (lingo-events.cpp) |
| 001 | Custom cursor invisible or frozen | D6 enterFrame/exitFrame were never sent to sprite behaviors, so cursor sprite 115 never followed the mouse | `broadcastEvent` for enter/exitFrame in D6, with per-channel sprite handlers in `queueEvent` (score.cpp, lingo-events.cpp) |
| 001 | The custom cursor never changes shape | Any D6 sprite with a behavior counted as a mouse target, so the cursor sprite under the pointer swallowed every mouseEnter | `Sprite::respondsToMouse`: only behaviors with mouse handlers count (sprite.cpp) |
| 001 | `the dragging/active/... of sprite n` returned VOID | SPRITEREF props only resolved built-in sprite fields | D6: fall back to the first behavior instance with that property, for get and set (lingo-the.cpp) |
| 001 | Junkyard (02) crash on changing pile | `getPos(point, x)` was rejected, but Director treats points and rects as lists | `b_getPos` accepts POINT/RECT (lingo-builtins.cpp) |
| 005 | Dropped part stays frozen at the drop point (drawn twice) | `the spriteNum of me` read the movie's *current* sprite, so the drag report (called from the ScreenObject loop) set member "Dummy" on sprite 0 | Store `spriteNum` on each behavior instance at creation (lingo-events.cpp) |
| 009 | Garage parts never snap onto the car | `the rect of member` / `the regPoint of member` returned bitmap paint-space values (rect(158,245,...), point(320,240)). D5+ uses rect(0,0,w,h) and a regPoint relative to the top-left, so every snap area was offset | Convert in BitmapCastMember get/setField for D5+ (castmember/bitmap.cpp) |
| 011 | Junkyard: every pile shows the same items, door animation dead | A new sprite span that looks like the old one (all "Dummy") wasn't reloaded, so after the old span's behaviors were killed, none were created for piles 2-6 | `createScriptInstances` picks up the new span's range/behaviors from frame data and drops the old span's Lingo overrides (lingo-events.cpp) |
| 013 | Dragging a name to the toilet doesn't delete it | D6 `mouseUpOutSide` was only sent on the *next* mouse press elsewhere, and releasing gave a plain mouseUp | On release outside the clicked sprite, send `mouseUpOutSide` to it instead of mouseUp (events.cpp) |
| 015 | Junkyard crash (pop assertion) during the exitFrame broadcast | Nested sendSprite → callBehaviorHandler popped a result the handler never left | Compare stack depth before/after and return VOID instead of popping (lingo-builtins.cpp). |
| 017 | Junkyard drops into the Lingo debugger ("sendSprite popped extra 1 values") | `execute()` polls events every 100 ops; a mouse move ran mouseEnter/Leave nested inside a running handler, and that nested execute() also ran the outer frames | Hover enter/leave from mouse moves go through `processInputEvent`, which queues them while Lingo runs (events.cpp) |
| 018 | Door to the yard (04.DXR) hangs | 04 has two movie scripts with `on startMovie`; the hash-map order picked member 212 (`startMovie(gDir)`), which calls itself forever | The lowest member number wins, like the cast-window order (lingo-events.cpp, lingo-bytecode.cpp) |
| 018 | Garage: a part only lands after a second click, which then pops up "NOT FOUND!" | Patch 013 sent only mouseUpOutSide when you release away from the clicked sprite, so the mouseUpScript (`virtualMouseUp`, which ends the drag) never ran | Also queue the primary mouseUp handler (events.cpp, `Movie::queuePrimaryInputEvent`) |
| 020 | Crash while driving out from the postbox (05.DXR) | `duplicate(point)` was rejected (only lists were allowed), and Datum::clone shared the point's storage | duplicate and clone accept POINT/RECT and deep-copy them (lingo-builtins.cpp, lingo.cpp) |
| 021 | Mulle's intro speech stops after "Hej mitt namn..." | The Sound object's `purge` stops a sound once `the ticks` pass 90 + size*60/11025, but `the size of member` for sndH/sndS sounds was the CASt record size (~1 KB), so speech was cut after ~1.6 s | The size is the sample data size (castmember/sound.cpp) |
| 024 | Can't type a name when saving a car (06.DXR) | `checkText` reads `the text of member "SavedCarName"` right after keyDown and writes it back, but the member was only synced from the edit widget on the next redraw, so each key was overwritten | `the text` of an editable member first syncs from its widget unless Lingo changed it since (castmember/text.cpp) |
| 027 | Driving (05.DXR) is a fully white screen; only sound and throttle work | Channel 118 holds a stage-sized white shape (member 73, score stretch flag set). startMovie sets it to "Dummy" (an empty bitmap), but Channel::setCast kept the stretched 657x485 size, so Dummy was drawn as a white rectangle over everything | Shapes are sized by the score, so swapping a shape for a non-shape takes the new member's size (channel.cpp). |
| 028 | The logo movie skips itself on a stray mouseUp | A Button Up with no Button Down in the game window (e.g. the launch/focus click) was delivered as mouseUp | Ignore a release with no press (events.cpp) |
| 031 | Driving ignores roads and never switches to the next map at the edge | The topology fields (30tNNNv0 and -2, 316 bytes per row, values 240 and up are blocked) hold NUL bytes, and Stxt used readString(0, strLen), which stops at the first NUL, so the rest read as 0 (free terrain) | Read exactly strLen bytes (stxt.cpp). |
| 032 | The car won't accelerate on the road (once 031 was in) | Road cells are 0 bytes; String::encodeUTF8 appended each character as a C string, so U+0000 vanished and every later topology index shifted (roads read 240 = blocked). The per-NUL "Adding \\0 to String" warning then stalled the game | Encode byte by byte, silence that warning (common/str-enc.cpp, common/str-base.cpp). |
| 043 | Driving is wonky and never changes to the next map at the screen edge | `listP` returned false for points; the driving code uses `if listp(temp)` on checkBorders' point result and `if not listp(theCoordinate)` in quickCheck, so map borders were ignored and collision checks used the wrong coordinate | listP is true for POINT/RECT in D5+ (lingo-builtins.cpp). |
| 044 | Crash (SIGABRT, rect.h isValidRect) in the garage during prepareFrame | `inside()` built a Common::Rect from an inverted rect (scripts shrink snap rects by 25 px, which can invert them) | inside/intersect compare the coordinates directly and treat inverted rects as empty (lingo-builtins.cpp) |

## Saving

- **003** writes the members of the `data` cast to `mulle-data.sav` and puts them back when the cast is loaded,
  including members made while playing (`User<N>DB`).
- **081** keeps the cast in memory from movie to movie. Before, each movie change read the file again and lost
  everything since the last save.
- **050** runs the game's own save when the window is closed. The game only saved at login, when a car was saved and
  in the credits.
- **045, 091** keep erased players erased. ScummVM erased a member only when a sprite showing it was redrawn.
- **089** loads each member before writing it. Members that no scene had used yet, such as the race records, were
  saved as empty text, and then replaced the text from the disc.

## Sound

- **062**: cue point names are Pascal strings, so `"Mulle"` was compared with `"\x05Mulle"` and speech animation
  missed its cues.
- **060**: a frame's sound starts after its palette fade, which blocks.
- **069, 078, 084**: in Director 6 a score sound plays to its end, a finished puppet sound hands the channel back to
  the score, and a looping sound counts as busy. Together these stop conversations from being cut.
- **073**: the engine start in the yard plays while the next movie loads. From a hard disk loading takes no time, so
  the movie change waits for the sound (at most 2.5 s).
- **074**: a palette fade to the colours already on screen took 8 s. It is skipped.

## Sprites that stay or go

The longest hunt: Mulle's car stayed on top of the ignition picture after some places.

- Changes made by Lingo last only until the sprite's span ends. **083** and **087** end them when the channel is
  empty or enters another span.
- **090**: only some changes were cleared. A change to `locH`, `blend` or `rect` kept the sprite alive.
- **092**, the real cause: an empty channel kept the span of the sprite before it, so 083 and 090 never ran there.
- **079**: starting a movie at a label made behaviors from frame 1's sprites and kept them. The head in the junkyard
  used the wrong pictures.
- **085**: the last entry of the score's list of sprite details was never read. It holds the settings of an animation
  behavior in 82, 84, 85 and 87, which then had no frames to show.

## The photo album

Three bugs in a row kept saved cars from being used:

- **095**: the album picks its mode in `prepareMovie` from `the frameLabel`. After `go("load", "06")` the engine still
  reported frame 1, labelled *Save*, so the page for loading ran in save mode. Importing a file wrote the current car
  over it.
- **096**: loading a car takes its parts out of the junkyard, and the script reads from `the result` whether
  `deleteProp` found the part. The engine never answered, so every car ended in an error box.
- **093**: opening the file window a second time ran `stopMovie` from the closed window's movie, which ended the
  album's own director object and stopped the game.

## Text and typing

- **054**: text fields accepted only ASCII, so Å, Ä and Ö couldn't be typed.
- **055, 061, 066, 070**: a field made editable while on screen takes the keyboard, and typing isn't lost to scripts
  that don't handle the key.
- **031, 032**: the driving maps keep their roads in text members that contain NUL bytes. Anything that treated them as
  C strings cut or shifted the map.

## Things that look like bugs but aren't

- The logo and the name screen wait for their music. A click skips them.
- `Read past dataStream ... bitmap` in the log comes from 1-bit cursor pictures whose record ends one byte early.
- Scenes entered directly with `MULLE_EVAL` and no world object run in the game's own test mode and loop to `start`.
  Set `enteredObject(the world of gMulleGlobals, <id>)` first to run them as in the game.

## How the places were tested

Each place was entered from the driving scene with its real object, once for each outcome it has, in a run without a
window. The log and stage pictures were checked for errors, for the right outcome, and for the return to driving.
This finds errors and hangs. It doesn't replace playing.
