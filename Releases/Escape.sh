#!/bin/sh
printf '\033c\033]0;%s\a' Mini Man Prelude
base_path="$(dirname "$(realpath "$0")")"
"$base_path/Escape.x86_64" "$@"
