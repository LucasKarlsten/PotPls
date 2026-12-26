# PotPls on CurseForge

**Game** World of Warcraft · **Class** Addons · **Category** Loot · **Version** Forever

## Summary

Ask groupmates to trade Major Mana and Major Healing Potions as they drop, and see who looted the last three.

## Description

Running low on mana halfway through a dungeon? PotPls spots Major Mana Potions and Major Healing Potions in your group's loot messages and asks the player who picked one up for a trade.

> Bob picked up [Major Mana Potion], pls trade

PotPls sends one message per matching drop, including stacks. It uses /say inside instances and party or raid chat outdoors. Your own drops are ignored. Only the player requesting potions needs to install PotPls. Trades are always manual.

- Left-click the minimap potion to pause or resume tracking and chat requests. Both start enabled.
- Right-click to show or hide the last three drops. Click a row to inspect the potion.
- Drag the title to move the window. Your settings are saved per character. Leaving the group or reloading clears the list.
- Try `/potpls test mana` or `/potpls test healing` while solo. The preview is visible only to you.

No additional libraries required. The project logo is an AI-generated illustration.

## Publisher setup

1. [Create a project](https://authors.curseforge.com/#/projects/create/choose-game) named PotPls. Use the summary and description above. Choose a license and upload the [project logo](PotPls.png). Link the GitHub repository and its issue tracker.
2. Save the numeric project ID as the [Actions variable](https://github.com/LucasKarlsten/PotPls/settings/variables/actions) `CURSEFORGE_PROJECT_ID`. Store the author's [upload token](https://support.curseforge.com/support/solutions/articles/9000197321-curseforge-upload-api) as the [Actions secret](https://github.com/LucasKarlsten/PotPls/settings/secrets/actions) `CURSEFORGE_API_TOKEN`.
3. If you already uploaded the current ZIP manually, skip this step. Otherwise open [Release PotPls](https://github.com/LucasKarlsten/PotPls/actions/workflows/release.yml), select Run workflow on main and check the option to submit the existing release once. Verify the file and project status in the author portal. Complete any remaining submission steps there.
4. Future version bumps in PotPls.toc on main publish the GitHub release and submit its ZIP for moderation. An existing tag is skipped by default. Before retrying a failed upload, check the portal for a pending file to avoid duplicates.
