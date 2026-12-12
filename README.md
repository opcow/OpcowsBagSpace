# Opcow's Bag Space

A small movable window for WoW: Forever showing how many free slots your bags have, and how many
you carry of the items you pick.

## Free slots

- The number turns yellow at 5 free slots or less, and red when your bags are full.
- Profession bags (herb, enchanting, soul, quiver ...) only take some items, so their free slots get
  their own icon and number next to it, with the same colours. `/obs special` adds them to the main
  number instead.

## Items

- **Drop an item on the window** to count it: its icon and how many are in your bags show next to
  the free slots. The count turns red at 0. The tooltip also shows the total with your bank, when
  the bank holds more.
- **Drag an item's icon** along the row to change its place. A gold line shows where it will go.
- **Right-click an item's icon** to stop counting it. It asks first.
- Each character has its own list.

## Using it

- **Drag** the bag icon or number to move, **Shift-click** to lock or unlock (items can still be
  reordered while locked), **click** to open your bags.
- `/obs lock | unlock` locks or unlocks moving.
- `/obs scale <0.5-3>` sets the size.
- `/obs warn <n>` sets when the number turns yellow.
- `/obs special` adds profession bags to the main number, or shows them on their own again.
- `/obs show | hide` shows or hides the window.
- `/obs reset` puts it back where it started, at its normal size.
