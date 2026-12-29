#!/bin/bash

source "$SCRIPT_DIR/utils/display.sh"

configure_equibop_proxy() {
    local pkg="equibop-bin"
    local flags_file="$HOME/.config/equibop-flags.conf"
    local proxy_flag='--proxy-server=127.0.0.1:2080;127.0.0.1:10808'

    if ! pacman -Qi "$pkg" &>/dev/null; then
        print_error "equibop isn't installed"
        return 1
    fi

    if ! grep -qxF "$proxy_flag" "$flags_file" 2>/dev/null; then
        echo "$proxy_flag" >>"$flags_file"
    fi

    print_success "equibop proxy configured"
    return 0
}
