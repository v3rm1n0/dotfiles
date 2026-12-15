#!/usr/bin/env bash
# Regenerate hosts/Desktop/kernel.config: localmodconfig of the pinned
# nixpkgs linux_zen against the modules this machine uses.
# Usage: regen-kernel-config.sh [modprobed.db | lsmod-file]
set -euo pipefail

root=$(git -C "$(dirname "$(readlink -f "$0")")" rev-parse --show-toplevel)
out=$root/hosts/Desktop/kernel.config
db=${1:-$HOME/.config/modprobed.db}

# Needed but rarely or never loaded while the list is collected
extra_modules=(
  wireguard overlay vhost_net vhost vhost_iotlb tap macvtap macvlan
  exfat ntfs3 udf isofs squashfs usb_storage uas cdc_ether rndis_host ipheth
  zram br_netfilter veth dummy tcp_bbr cifs nfs vfat loop snd_usb_audio
  nf_conntrack_netlink xt_addrtype xt_comment xt_conntrack xt_mark
  xt_MASQUERADE vfio_pci btrfs nbd xpad ip_tables ip6_tables
)
# localmodconfig drops these because nothing of them is loaded (the NET_* ones
# are used by libvirt for the default network bandwidth shaping)
extra_options=(EXT4_FS XFS_FS USB_IPHETH INPUT_UINPUT
  NET_SCH_HTB NET_SCH_INGRESS NET_CLS_U32 NET_CLS_FW NET_ACT_CSUM)

work=$(mktemp -d)
trap 'chmod -R u+w "$work"; rm -rf "$work"' EXIT

if [ -r "$db" ]; then
  cp "$db" "$work/lsmod.txt"
else
  echo "no module db at $db, using current lsmod" >&2
  lsmod > "$work/lsmod.txt"
fi
for m in "${extra_modules[@]}"; do echo "$m 0 0" >> "$work/lsmod.txt"; done

read -r config src < <(
  nix build --no-link --print-out-paths --inputs-from "$root" \
    nixpkgs#linux_zen.configfile nixpkgs#linux_zen.src | paste -sd' '
)

cp -r --no-preserve=mode "$src" "$work/src"
cp --no-preserve=mode "$config" "$work/src/.config"
cd "$work/src"
find . -type f \( -name '*.sh' -o -name '*.pl' -o -name '*.py' \) -exec chmod +x {} +
chmod +x scripts/*

nix-shell -p gcc gnumake flex bison bc perl openssl elfutils pkg-config ncurses python3 --run '
  yes "" | make LSMOD="'"$work"'/lsmod.txt" localmodconfig >/dev/null || true
  for o in '"${extra_options[*]}"'; do ./scripts/config --module "$o"; done
  make olddefconfig >/dev/null
'

cp .config "$out"
git -C "$root" add -N "$out"
echo "wrote $out: $(grep -c '=m$' "$out") modules, $(grep -c '=y$' "$out") built-in"
