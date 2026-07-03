#!/bin/bash
set -euxo pipefail

MOUNT_POINT="/data"

# Wait for the additional EBS volume to appear
for i in {1..30}; do
    DEVICE=$(lsblk -dpno NAME,TYPE | awk '$2=="disk"{print $1}' | grep -v "$(findmnt -n -o SOURCE / | sed 's/p[0-9]*$//')" | head -1)
    [ -n "$DEVICE" ] && break
    sleep 2
done

if [ -z "${DEVICE:-}" ]; then
    echo "No additional EBS volume found."
    exit 1
fi

echo "Using device: $DEVICE"

# Create GPT partition table
parted -s "$DEVICE" mklabel gpt

# Create a single primary partition
parted -s "$DEVICE" mkpart primary xfs 0% 100%

# Wait for kernel to recognize the partition
partprobe "$DEVICE"
sleep 5

PARTITION="${DEVICE}p1"

# Handle non-NVMe devices
if [ ! -b "$PARTITION" ]; then
    PARTITION="${DEVICE}1"
fi

# Format as XFS
mkfs.xfs -f "$PARTITION"

# Create mount point
mkdir -p "$MOUNT_POINT"

# Get UUID
UUID=$(blkid -s UUID -o value "$PARTITION")

# Add to fstab if not already present
grep -q "$UUID" /etc/fstab || \
echo "UUID=$UUID $MOUNT_POINT xfs defaults,nofail 0 2" >> /etc/fstab

# Mount
mount -a

# Verify
df -h
lsblk -f
