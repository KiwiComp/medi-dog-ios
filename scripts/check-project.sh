#!/usr/bin/env bash
#
# Checks the project rules that the compiler does not check: what each layer imports and uses, APIs
# that the project does not use, and translations. Run by the verify skill, by CI and by the Stop hook
# in .claude/settings.json, on macOS and Linux. Needs jq. Changes no files.
#
# The checks search the text. A comment that names a forbidden type, such as Router, therefore also
# fails, and a type that is used without its name is not found.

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
for path in "$app"/{App,Common,Features,Navigation,UI} "$domain" "$catalog" \
    "${app}Tests" "${app}UITests" AppCore/Tests; do
    if [[ ! -e "$path" ]]; then
        echo "FAILED: $path is missing. Update scripts/check-project.sh if it has moved."
        exit 1
    fi
done

# Also finds `internal import SwiftData` and `import class SwiftData.ModelContext`.
import='^[[:space:]]*(@[A-Za-z_]+ +)*((public|package|internal|fileprivate|private) +)?import +'
import+='((struct|class|enum|protocol|func|var|let|typealias) +)?'

found=$(search -rnE --include='*.swift' "${import}AppData" "$app" | search -v "^$app/App/")
report "only App imports AppData" "$found"

found=$(search -rnE --include='*.swift' "${import}(SwiftData|CoreData)" "$app" "$domain")
report "only AppData imports SwiftData" "$found"

found=$(search -rnE --include='*.swift' "$import" "$domain" \
    | search -vE 'import +Foundation[[:space:]]*$')
report "AppDomain imports only Foundation" "$found"

found=$(search -rnE --include='*ViewModel.swift' "$import" "$app/Features" \
    | search -vE 'import +(Foundation|Observation|AppDomain)[[:space:]]*$')
report "a ViewModel imports only Foundation, Observation and AppDomain" "$found"

found=$(search -rnE --include='*.swift' "$import" "$app/Navigation" \
    | search -vE 'import +(Foundation|Observation)[[:space:]]*$')
report "Navigation imports only Foundation and Observation" "$found"

found=$(search -rnE --include='*.swift' "$import" "$app/Common" \
    | search -vE 'import +Foundation[[:space:]]*$')
report "Common imports only Foundation" "$found"

found=$(search -rnwE --include='*.swift' 'Router|Destination|AppTab' \
    "$app/Features" "$app/UI" "$app/Common")
report "only App and Navigation use Router, Destination and AppTab" "$found"

found=$(search -rnE --include='*Screen.swift' 'ViewModel|Repository' "$app/Features")
report "a Screen has no ViewModel or repository" "$found"

# Private types are left out, since two features may use the same name for them.
found=$(for feature in "$app"/Features/*/; do
    search -rhoE --include='*.swift' \
        '^(@[A-Za-z]+ )*(final )?(class|struct|enum|actor|protocol) [A-Z][A-Za-z0-9]*' "$feature" \
        | awk '{ print $NF }' | sort -u | while read -r type; do
            search -rnw --include='*.swift' "$type" \
                "$app/Features" "$app/UI" "$app/Common" "$app/Navigation" \
                | search -vF "$feature"
        done
done)
report "a feature is used only by itself and App" "$found"

found=$(search -rnwE --include='*.swift' \
    'ObservableObject|@Published|@StateObject|@ObservedObject|@EnvironmentObject' "$app")
report "nothing older than Observation is used" "$found"

found=$(search -rnwE --include='*.swift' 'NavigationView|NavigationLink' "$app")
report "NavigationView and NavigationLink are not used" "$found"

found=$(search -rnE --include='*.swift' "${import}XCTest" "${app}Tests" AppCore/Tests)
report "only UI tests use XCTest" "$found"

# TestStore opens one store at a time, since Core Data can crash when several are opened at once.
found=$(search -rnE --include='*.swift' '\b(ModelContainer|DataLayer)(\.init)? *\(' AppCore/Tests \
    | search -v '/TestStore\.swift:')
report "only TestStore opens a store in the tests" "$found"

found=$(search -rnE --include='*.swift' '\bu?sleep *\(' \
    "${app}Tests" "${app}UITests" AppCore/Tests)
report "no test waits with sleep" "$found"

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
