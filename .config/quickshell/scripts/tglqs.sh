#!/usr/bin/env bash

################
### tglqs.sh ###
################

CURRENT_THEME=$(cat "$XDG_CONFIG_HOME/themes/current_theme")
qs kill -c "$CURRENT_THEME" || qs -c "$CURRENT_THEME" -d
