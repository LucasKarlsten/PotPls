# PotPls on CurseForge

**Game** World of Warcraft · **Class** Addons · **Category** Chat & Communication · **Version** Forever

## Summary

Ask groupmates to trade Major Mana and Major Healing Potions as they drop, and see who looted the last three.

## Description

Running low on mana halfway through a dungeon? PotPls spots Major Mana Potions and Major Healing Potions in your group's loot messages and asks the player who picked one up for a trade.

> Bob picked up [Major Mana Potion], pls trade

PotPls sends one message per matching drop, including stacks. It uses /say inside instances and party or raid chat outdoors. Your own drops are ignored. Only the player requesting potions needs to install PotPls. Trades are always manual.

- Left-click the minimap potion to pause or resume tracking and chat requests. Both start enabled.
- Right-click to edit your message with a local preview or show and hide the last three drops. Click a row to inspect the potion.
- Drag the title to move the window. Your settings are saved per character. Leaving the group or reloading clears the list.
- Try `/potpls test mana` or `/potpls test healing` while solo. The preview is visible only to you.

No additional libraries required. The project logo is an AI-generated illustration.

## Publishing updates

[PotPls project 1906333](https://authors.curseforge.com/#/projects/1906333/files) received v1.2.0 manually. Do not resubmit it.

- Bump the version in PotPls.toc on main to publish a new GitHub release. The workflow verifies the published files against the checkout and submits the ZIP to CurseForge for moderation.
- To check the version lookup when the current release already exists, run [Release PotPls](https://github.com/LucasKarlsten/PotPls/actions/workflows/release.yml) on main with the submission checkbox off. This checks the versions API only. It does not verify upload permissions.
- Only check the submission box to recover a missing upload. First check the author portal for pending files.
- Keep CURSEFORGE_PROJECT_ID in Actions variables and CURSEFORGE_API_TOKEN in repository secrets. Rotate the token from the author portal if necessary.
