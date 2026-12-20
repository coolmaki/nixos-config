# Ideas

Possible future improvements, not descriptions of the current configuration.
When an idea is implemented, update the relevant config documentation and
remove or revise its entry here.

## Multiple Proton VPN profiles

Keep the current on-demand VPN setup, but allow switching between profiles:
a nearby, faster server for everyday use and a Secure Core server when wanted.

- Define a separate `wg-quick` interface/service for each Proton-generated
  profile, with autostart disabled for all of them.
- Store each profile's private key with sops-nix. Keep its address, peer key,
  endpoint, allowed IPs, and DNS settings together when configuring it.
- Stop the active profile before starting another so full-tunnel routes cannot
  conflict. Keep the Quickshell indicator correct across profile changes.
- Consider keeping `Super+G` for on/off and using `Super+Shift+G` to switch
  profiles. Decide whether switching connects immediately or just selects the
  profile for the next toggle, and whether that selection survives a reboot.

Before relying on additional profiles for privacy, verify DNS and IPv6 routing.
The current setup has no kill switch; profile switching would briefly expose
the normal connection unless that is addressed separately.
