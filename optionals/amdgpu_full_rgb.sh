#!/bin/bash

source "$SCRIPT_DIR/utils/display.sh"

fix_amdgpu_rgb() {
    local connector="${1:-}"
    local prop="Broadcast RGB"
    local service_file="/etc/systemd/system/amdgpu-fix-rgb.service"

    if ! command -v modetest &>/dev/null; then
        print_error "modetest not found — install the 'libdrm' package"
        return 1
    fi

    # Auto-detect the connected HDMI connector id if not supplied.
    if [[ -z "$connector" ]]; then
        connector=$(modetest -M amdgpu -c 2>/dev/null |
            awk '/connected/ && /HDMI/ {print $1; exit}')
        if [[ -z "$connector" ]]; then
            print_error "no connected HDMI connector found — pass the id manually"
            return 1
        fi
    fi

    print_info "using connector id $connector (property: $prop)"

    sudo tee "$service_file" >/dev/null <<EOF
[Unit]
Description=Force Full RGB range on AMDGPU HDMI output
After=plymouth-quit.service
Before=display-manager.service

[Service]
Type=oneshot
ExecStart=/usr/bin/modetest -M amdgpu -w ${connector}:"${prop}":1
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF

    sudo systemctl daemon-reload
    sudo systemctl enable --now amdgpu-fix-rgb.service

    print_success "installed amdgpu-fix-rgb.service"
    return 0
}
