#!/usr/bin/env bash
#
# Checks the project rules that the compiler does not check: layer imports and translations.
# Run by the verify skill and by CI, on macOS and Linux. Needs jq. Changes no files.

set -euo pipefail

cd "$(dirname "$0")/.."

app="MediDog"
domain="AppCore/Sources/AppDomain"
catalog="$app/Localizable.xcstrings"
# The source language is included, since the keys are names and not the text itself.
languages="en sv"

failed=0

# Prints the result of one check. Every line in the findings is a failure.
report() {
    local check="$1" findings="$2"
    if [[ -z "$findings" ]]; then
        echo "passed: $check"
    else
        echo "FAILED: $check"
        echo "$findings"
        failed=1
    fi
}

# Like grep, but only a real error is a failure, not that nothing was found.
search() {
    grep "$@" || [[ $? -eq 1 ]]
}

# A check of something that does not exist would pass, so stop instead.
for path in "$app/App" "$domain" "$catalog"; do
    if [[ ! -e "$path" ]]; then
        echo "FAILED: $path is missing. Update scripts/check-project.sh if it has moved."
        exit 1
    fi
done

import='^[[:space:]]*(@[a-z_]+ )?import +'

found=$(search -rnE --include='*.swift' "${import}AppData" "$app" | search -v "^$app/App/")
report "only App imports AppData" "$found"

found=$(search -rnE --include='*.swift' "${import}(SwiftData|CoreData)" "$app" "$domain")
report "only AppData imports SwiftData" "$found"

found=$(search -rnE --include='*.swift' "$import" "$domain" \
    | search -vE 'import +Foundation[[:space:]]*$')
report "AppDomain imports only Foundation" "$found"

for language in $languages; do
    found=$(jq -r --arg lang "$language" '
        .strings | to_entries[]
        | select(.key != "" and .value.shouldTranslate != false)
        | .value.localizations[$lang] as $l
        | select($l == null or ([$l | .. | .stringUnit? // empty | .state]
            | length == 0 or any(. != "translated")))
        | .key' "$catalog")
    report "every text is translated ($language)" "$found"
done

exit "$failed"
