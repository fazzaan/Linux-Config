#!/usr/bin/env fish
# Autoconnect direct ethernet cable

function direct-ethernet --description "Configure Ethernet DHCP with automatic link-local fallback"
    echo "[1/5] Detecting ethernet interfaces..."
    nmcli -t -f DEVICE,TYPE,STATE dev
    set -l IFACE (nmcli -t -f DEVICE,TYPE dev | awk -F: '$2=="ethernet"{print $1; exit}')
    if test -z "$IFACE"
        echo "ERROR: No ethernet interface found."
        return 1
    end
    echo "-> Selected interface: $IFACE"

    echo "[2/5] Current profiles on system:"
    nmcli -t -f NAME,DEVICE,TYPE con show

    # 1. DHCP profile (tries first, times out fast after 5s if no router is present)
    set -l DHCP_CON "wired-dhcp"
    echo "[3/5] Configuring DHCP profile '$DHCP_CON'..."
    if nmcli -t -f NAME con show | grep -qx "$DHCP_CON"
        echo "-> Profile '$DHCP_CON' exists, modifying..."
        sudo nmcli con mod "$DHCP_CON" \
            ifname "$IFACE" \
            ipv4.method auto \
            ipv4.dhcp-timeout 3 \
            ipv4.may-fail no \
            connection.autoconnect yes \
            connection.autoconnect-priority 100 \
            connection.autoconnect-retries 1
        or echo "ERROR: failed to modify '$DHCP_CON' (exit $status)"
    else
        echo "-> Profile '$DHCP_CON' not found, creating..."
        sudo nmcli con add type ethernet ifname "$IFACE" con-name "$DHCP_CON" \
            ipv4.method auto \
            ipv4.dhcp-timeout 3 \
            ipv4.may-fail no \
            connection.autoconnect yes \
            connection.autoconnect-priority 100 \
            connection.autoconnect-retries 1
        or echo "ERROR: failed to create '$DHCP_CON' (exit $status)"
    end

    # 2. Link-local fallback profile (kicks in automatically when DHCP fails)
    set -l LL_CON "direct-link"
    echo "[4/5] Configuring link-local fallback profile '$LL_CON'..."
    if nmcli -t -f NAME con show | grep -qx "$LL_CON"
        echo "-> Profile '$LL_CON' exists, modifying..."
        sudo nmcli con mod "$LL_CON" \
            ifname "$IFACE" \
            ipv4.method link-local \
            ipv6.method link-local \
            connection.autoconnect yes \
            connection.autoconnect-priority 50
        or echo "ERROR: failed to modify '$LL_CON' (exit $status)"
    else
        echo "-> Profile '$LL_CON' not found, creating..."
        sudo nmcli con add type ethernet ifname "$IFACE" con-name "$LL_CON" \
            ipv4.method link-local \
            ipv6.method link-local \
            connection.autoconnect yes \
            connection.autoconnect-priority 50
        or echo "ERROR: failed to create '$LL_CON' (exit $status)"
    end


    # Trigger immediately: try DHCP first, fall back to link-local on failure
    echo "[5/5] Activating '$DHCP_CON' on '$IFACE'..."
    if not sudo nmcli con up "$DHCP_CON"
        echo "-> DHCP failed or timed out, activating '$LL_CON'..."
        sudo nmcli con up "$LL_CON"
    end

    echo "=== Final state for $IFACE ==="
    nmcli dev show "$IFACE" | grep -E "GENERAL.STATE|GENERAL.CONNECTION|IP4.ADDRESS|IP6.ADDRESS"
end
