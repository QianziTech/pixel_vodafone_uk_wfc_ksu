# Vodafone UK Wi-Fi Calling Fix

For Pixel devices using Shannon Qualified Networks Service.

The Vodafone UK QNS profile sets:

`vendor.vowifi_roaming_enabled=false`

This module injects only that one value into the running Shannon QNS service. It
does not replace the carrier XML, modify the QNS APK, or write to the app's
private data. It also enables the actual subscription-level WFC roaming setting
through `ImsMmTelManager`.

## Usage

1. Install the ZIP in KernelSU Manager and reboot.
2. The fix is enabled by default.
3. Tap the module **Action** button to switch between:
   - `ENABLED`: apply the Vodafone UK roaming WFC fix.
   - `STOCK`: remove the QNS override and disable the roaming WFC user setting.

The module locates the Vodafone UK subscription by Android carrier ID `28`, so
it does not depend on a fixed subscription ID or SIM slot.

The QNS override is intentionally in-memory and is replayed if the QNS process
restarts. Disabling the module and rebooting therefore returns to stock even if
the Action button was not used first.

Do not install the ZIP from custom recovery.
