<img src="docs/PotPls.png" alt="PotPls" width="112">

# PotPls

A tiny WoW Forever addon that asks groupmates to trade Major Mana Potions and Major Healing Potions when they loot them.

> Bob picked up [Major Mana Potion], pls trade

The item is clickable in chat. PotPls ignores your own loot and stays quiet when you're solo. It sends one request per matching loot message, including stacks. It uses **/say** inside instances and **/party** or **/raid** outdoors. Only the player asking for potions needs to install it.

## Install

1. Download **PotPls.zip** from [Releases](https://github.com/LucasKarlsten/PotPls/releases/latest).
2. Extract it into your WoW Forever client's `Interface/AddOns/` folder.
3. Check that the path is `Interface/AddOns/PotPls/PotPls.toc`. Restart WoW and enable PotPls in the AddOns menu.

## Customize your message

Right-click the minimap potion and choose **Edit Message**. Edit the current text and check the local preview. Click **Save** or press Enter to keep it. **Restore Default** changes the draft until you save. Cancel or Escape discards your edits.

Alternatively, type this in WoW chat to save a message for the current character and see a local preview.

```
/potpls msg Hey {name}, could I get {item} please?
```

Use `{name}` for the player and `{item}` for the clickable potion. Both are optional. Leave out /s. The same wording is used for say, party and raid. Saving does not send anything to the group.

- `/potpls msg` shows your current template.
- `/potpls test healing` previews a healing potion locally when tracking is enabled.
- `/potpls reset` restores the default message without changing your other settings.

Keep it short. If the full item link would exceed the chat limit, PotPls uses the plain item name. If that still won't fit, it skips the request and warns you locally.

## Minimap button

Left-click the potion to switch trade requests on or off. A full-color icon means **ON**. A dim gray icon means **OFF**. Hover to check the current status. The button stays visible either way. Requests start enabled and your choice is saved per character.

If you use a minimap button manager, look for PotPls in its menu. No extra libraries are required.

For a manual install from the source archive, copy only the inner `PotPls` folder into `AddOns`.

## Recent drops

Right-click the minimap button and choose **Show History** or **Hide History**, or type `/potpls history` to show or hide the window. It opens automatically on the first qualifying drop unless you hide it. Drag the title to move it. PotPls remembers your position and visibility per character.

The newest three drops appear first with the player's name, the potion and local time. Click a row to inspect the item. Leaving the group or reloading the UI clears the list. Switching PotPls off pauses both tracking and requests.

## Try it solo

| Command | Result |
| --- | --- |
| `/potpls status` | Print version and ON/OFF state. |
| `/potpls test mana` | Preview a Major Mana Potion drop. |
| `/potpls test healing` | Preview a Major Healing Potion drop. |

Enable PotPls first. Test drops use the loot parser with a simulated player and print the request only to you. The preview has its own three rows. Close it and use `/potpls history` to see real drops again. A real drop also ends the preview.

## Verify

Run `lua tests/loot.lua` from the repository root to simulate loot events. The tests mock the game API. To check in game, group up in a dungeon and have another player loot a qualifying potion. Look for a single /say message with their name and the item link. Loot one yourself and check that PotPls stays quiet.
