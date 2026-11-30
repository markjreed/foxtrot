#!/usr/bin/env bash
# look for mismatches between the language data files
main() {
    local -A simple full 
    local suffix name
    while read suffix name; do
        simple[$suffix]=$name
    done < <(jq -r 'to_entries[]|[.key,.value]|@tsv' languages.json)
    while read suffix name; do 
        full[$suffix]=$name
        if [[ ! -v simple[$suffix] ]]; then
            echo "$name ($suffix) in language-metadata.json but not languages.json"
        fi
    done < <(jq -r '[.[]][]|[.suffix,.name]|@tsv' <language-metadata.json)
    for suffix in "${!simple[@]}"; do
        name=${simple[$suffix]}
        if [[ ! -v full[$suffix] ]]; then
            cat <<-EOF
			  "$suffix": {
			      "id": "$suffix",
			      "name": "$name",
			      "suffix": "$suffix",
			      "compile": null,
			      "run": "null"
			    },
			EOF
        fi
    done
}

main "$@"
