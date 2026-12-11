#!/bin/bash
# lz4 zram swap device, 8G
if ! swapon --show | grep -q zram; then
  modprobe zram 2>/dev/null
  dev=$(cat /sys/class/zram-control/hot_add 2>/dev/null || echo 0)
  echo lz4 > /sys/block/zram$dev/comp_algorithm 2>/dev/null
  echo 8G > /sys/block/zram$dev/disksize
  mkswap /dev/zram$dev >/dev/null && swapon -p 100 /dev/zram$dev
  echo $dev > zram.dev
fi
swapon --show
