# PotPls

A tiny WoW Forever addon that asks groupmates to trade Major Mana Potions and Major Healing Potions when they loot them.

> Bob picked up [Major Mana Potion], pls trade

The item is clickable in chat. PotPls ignores your own loot and stays quiet when you're solo. It sends one request per matching loot message, including stacks. It uses **/say** inside instances and **/party** or **/raid** outdoors. Only the player asking for potions needs to install it.

## Install

1. Download **PotPls.zip** from [Releases](https://github.com/LucasKarlsten/PotPls/releases/latest).
2. Extract it into your WoW Forever client's `Interface/AddOns/` folder.
3. Check that the path is `Interface/AddOns/PotPls/PotPls.toc`. Restart WoW and enable PotPls in the AddOns menu.

## Minimap button

Left-click the potion to switch trade requests on or off. A full-color icon means **ON**. A dim gray icon means **OFF**. Hover to check the current status. The button stays visible either way. Requests start enabled and your choice is saved per character.

If you use a minimap button manager, look for PotPls in its menu. No extra libraries are required.

For a manual install from the source archive, copy only the inner `PotPls` folder into `AddOns`.

## Verify

Run `lua tests/loot.lua` from the repository root to simulate loot events. The tests mock the game API. To check in game, group up in a dungeon and have another player loot a qualifying potion. Look for a single /say message with their name and the item link. Loot one yourself and check that PotPls stays quiet.
