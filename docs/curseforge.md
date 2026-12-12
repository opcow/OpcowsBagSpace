# Opcow's Bag Space

**A movable count of your free bag slots for WoW: Forever, plus how many you carry of any item you drop on it.**

## Free slots

- **Always in view.** A bag icon and the number of free slots in your bags, wherever you put it.
- **Colours.** The number turns yellow at 5 free slots or less, and red when your bags are full.
- **Profession bags.** Herb, enchanting, soul and quiver bags only take some items, so their free slots get their own icon (your bag's own) and number. `/obs special` adds them to the main number instead.
- **The tooltip** shows free and total slots for both.

## Items

- **Drop an item on the window** to count it. Its icon and how many are in your bags show next to the free slots, and the count turns red at 0.
- **Bank too.** An item's tooltip shows the total with your bank when the bank holds more.
- **Drag an item's icon** to change its place in the row. A gold line shows where it will go.
- **Right-click an item's icon** to stop counting it. It asks first.
- Each character has its own list.

## Placing it

- **Drag** the bag icon or number to move the window.
- **Shift-click** to lock or unlock it. Items can still be reordered while it's locked.
- **Click** to open your bags.

## Commands

- `/obs lock`, `/obs unlock` lock or unlock the window.
- `/obs scale <0.5-3>` sets the size.
- `/obs warn <n>` sets when the number turns yellow.
- `/obs special` adds profession bags to the main number, or shows them on their own again.
- `/obs show`, `/obs hide` show or hide the window.
- `/obs reset` puts it back where it started, at its normal size.
