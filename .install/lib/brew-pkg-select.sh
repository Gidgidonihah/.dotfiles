#!/bin/bash

# Pick from a checklist (x toggles, enter accepts), then confirm the picks.
# Each option is "value # description". Sets selected_packages to the chosen values
# and selected_labels to their descriptions.
multi_select_from_list() {
    local header=$1; shift
    local options=("${@//,/;}") # gum splits --selected on commas
    local picked=() selected='*' line
    if [[ $ACCEPT_DEFAULTS ]]; then
        picked=("${options[@]}")
    else
        while true; do
            picked=()
            while IFS= read -r line; do [[ $line ]] && picked+=("$line"); done < <(
                gum choose --no-limit --ordered --height 25 --header "$header" --selected "$selected" "${options[@]}"
            )
            printf '  %s\n' "${picked[@]}"
            gum confirm "Install these ${#picked[@]}?" --affirmative "Install" --negative "Change" && break
            selected=$(IFS=,; echo "${picked[*]}")
        done
    fi
    selected_packages=() selected_labels=()
    for line in "${picked[@]}"; do
        selected_packages+=("${line%% *}")
        selected_labels+=("${line#*# }")
    done
}
