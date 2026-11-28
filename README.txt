Snowballer - a Snowball button that only throws while you are in the air.

WHAT IT DOES
  A small Snowball icon (shown in raids by default). On the ground it is
  locked and a click does nothing; the moment you are in the air the same
  click throws a Snowball at yourself. Right-click takes the snow off.
  Spam-click it during Maexxna's Web Wrap and you drop instead of flying
  to the wall.

  Settings: /snowballer opens a window with everything (enable, raids only,
  the icon, its size, moving it, the mouse button).

  Optional: a mouse button that does the same anywhere over the world,
  with nothing to aim at: /snow button BUTTON4 (BUTTON3, BUTTON4 or
  BUTTON5, with modifiers in front: SHIFT-BUTTON4). Only that exact
  combination becomes the snowball; the button's other combinations
  (Shift-, Ctrl-, Alt-) keep doing what your Key Bindings say.

WHY ONLY A MOUSE BUTTON (and not a key or a macro)
  The game runs a keyboard key or a macro line straight away, without
  looking at the screen. A mouse press is first offered to whatever is
  under the cursor, and that is the only place an addon can stand in the
  way on the ground. So: icon or mouse button = air only;
  "/click SnowballerButton" in a macro = throws wherever you are.

ONLY WHILE TARGETING
  Type mob names in the window (Maexxna, Loatheb ...) and the button is
  up only while one of them is your target. This is decided out of
  combat (the game lets no addon show or hide a secure button in a
  fight): target Maexxna before the pull and the button is up for the
  whole fight; the next change of target after the fight takes it down.

COMMANDS   /snowballer  (or /snow) opens the settings window; with words:
  /snow on | off          turn it on or off
  /snow raids on | off    show it only in raids (default on)
  /snow icon on | off     show the icon (off: only the mouse button throws)
  /snow size 45           icon size (24-200)
  /snow targets Maexxna, Loatheb   only while targeting; /snow targets off
  /snow font Skurri       the count's font (any LibSharedMedia font)
  /snow chat on | off     the explanations in chat (off by default)
  /snow button BUTTON4    the air-only mouse button; /snow button off
  /snow move              drag the icon; /snow move again to lock it
  /snow reset             icon back to its default spot

LIMITS (the game's)
  The mouse press must land on the world: over a window, the window eats
  it. While you hold the right mouse button to steer, the UI gets no
  mouse at all, so a press then throws on the ground too. BUTTON6 and up
  (MMO mice) cannot be gated.
