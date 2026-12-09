## Apple Hotspot IE Injector (ksuhotspot)
Injects Apple Vendor Specific IE (DD0A0017F206010103010000) into Android SoftAP so macOS/iOS recognize it as Personal Hotspot.

Some manufacturers (Xiaomi) spoof it so they are shown like Personal Hotspot on macOS/iOS. That does it by injecting the IE into the SoftAP. 

When macOS or iOS detects a "00:17:F2 Type 6" signal over the air, the system identifies it as a mobile hotspot (a metered connection). Once connected, "Low Data Mode" is automatically applied, restricting background data usage: OS update downloads, iCloud Photos synchronization, backups, and resource-intensive background tasks are all paused.

That's it
