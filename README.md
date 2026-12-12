# Opcow's Bag Space

A small movable window for WoW: Forever showing how many free slots your bags have, and how many
you carry of the items you pick.

## Free slots

- The number turns yellow at 5 free slots or less, and red when your bags are full.
- Only general bags count. Profession bags (herb, soul, quiver ...) only take some items, so they're
  shown in the tooltip instead. `/obs special` counts them too.

## Items

- **Drop an item on the window** to count it: its icon and how many are in your bags show next to
  the free slots. The count turns red at 0. The tooltip also shows the total with your bank, when
  the bank holds more.
- **Right-click an item's icon** to stop counting it. It asks first.
- Each character has its own list.

## Using it

- **Drag** to move, **Shift-click** to lock or unlock, **click** to open your bags.
- `/obs lock | unlock` locks or unlocks moving.
- `/obs scale <0.5-3>` sets the size.
- `/obs warn <n>` sets when the number turns yellow.
- `/obs special` counts profession bags too, or stops.
- `/obs show | hide` shows or hides the window.
- `/obs reset` puts it back where it started, at its normal size.
