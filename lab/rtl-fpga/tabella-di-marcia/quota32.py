#!/usr/bin/env python3
"""Cost of using the 32 vCPU early, euro with VAT (ESTIMATE). Hourly price as lab/rtl-fpga/fase3a/costo.py (1 FPGA, 300 GB disk, IPv4).
Way 2 is quota32.awk. A synthesis is 9-20 euro as in the roadmap."""
hour = (1.98 + 300 * 0.08 / 730 + 0.005) / 1.0855 * 1.22
print(f"hour,{hour:.3f}")
print(f"short_run,1h,{hour:.2f},cap 2.25h,{2.25 * hour:.2f}")
print(f"small_engine,20h,{20 * hour:.2f},cap 30h,{30 * hour:.2f}")
print(f"total_with_synthesis,{21 * hour + 9:.0f}-{21 * hour + 20:.0f},cap,{32.25 * hour + 20:.0f}")
