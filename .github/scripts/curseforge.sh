#!/usr/bin/env bash
set -euo pipefail

[[ "$PROJECT_ID" =~ ^[1-9][0-9]*$ ]] || { echo "Invalid CurseForge project ID"; exit 1; }
: "${CF_TOKEN:?Set the CURSEFORGE_API_TOKEN repository secret}"
manifest=$(unzip -p PotPls.zip PotPls/PotPls.toc)
version=$(sed -n 's/^## Version: //p' <<< "$manifest")
interface=$(sed -n 's/^## Interface: //p' <<< "$manifest")
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && "$interface" =~ ^[1-9][0-9]{4,5}$ ]]
game="$((interface / 10000)).$((interface / 100 % 100)).$((interface % 100))"
api=https://wow.curseforge.com/api
request() {
    curl --silent --show-error --fail --max-time 90 --header "X-Api-Token: $CF_TOKEN" "$@"
}
versions=$(request "$api/game/versions")
id=$(jq -er --arg game "$game" '
    [.[] | select(.name == $game) | .id] |
    if length == 1 and (.[0] | type) == "number" then .[0]
    else error("Expected one CurseForge game version matching " + $game) end
' <<< "$versions")
if [[ "${1:-}" == "--check" ]]; then
    echo "Resolved WoW $game to CurseForge version $id. No upload requested."
    exit 0
fi
metadata=$(jq -cn --argjson id "$id" --arg version "$version" '{
    gameVersions: [$id], releaseType: "release", displayName: ("PotPls v" + $version),
    changelogType: "markdown",
    changelog: ("[PotPls v" + $version + "](https://github.com/LucasKarlsten/PotPls/releases/tag/v" + $version + ")")
}')
echo "Submitting PotPls $version for WoW $game"
request --form-string "metadata=$metadata" --form "file=@PotPls.zip;filename=PotPls-$version.zip;type=application/zip" \
    "$api/projects/$PROJECT_ID/upload-file" | jq -er '.id | numbers | "Submitted CurseForge file \(.)"'
