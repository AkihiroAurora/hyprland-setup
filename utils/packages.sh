#!/bin/bash

source "$SCRIPT_DIR/utils/display.sh"

is_installed() {
    pacman -Qi "$1" &>/dev/null
}

install_packages() {
    local packages=("$@")
    local to_install=()
    local pkg

    if [ ${#packages[@]} -eq 0 ]; then
        print_warning "install_packages called with no packages"
        return 0
    fi

    for pkg in "${packages[@]}"; do
        if is_installed "$pkg"; then
            print_info "$pkg already present"
        else
            to_install+=("$pkg")
        fi
    done

    if [ ${#to_install[@]} -eq 0 ]; then
        print_info "everything in this list is already installed"
        return 0
    fi

    print_info "installing: ${to_install[*]}"

    # paru handles AUR packages too, so prefer it when it's around
    if command -v paru &>/dev/null; then
        if ! paru -S --noconfirm --needed "${to_install[@]}"; then
            print_error "paru failed on: ${to_install[*]}"
            return 1
        fi
    else
        if ! sudo pacman -S --noconfirm --needed "${to_install[@]}"; then
            print_error "pacman failed on: ${to_install[*]}"
            return 1
        fi
    fi

    print_success "packages installed"
}

install_all_packages() {
    local all_packages=(
        "${CORE_SYSTEM[@]}"
        "${HYPRLAND_DESKTOP[@]}"
        "${APPLICATIONS[@]}"
        "${DEVELOPMENT[@]}"
        "${INTERNET[@]}"
        "${APPEARANCE[@]}"
    )

    install_packages "${all_packages[@]}"
}
