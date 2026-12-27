### NextCloud multi-URL configuration
- enter multiple URLs for accessing your nextcloud server - mainly: external access, home access, direct cable access, mesh vpn access (like zerotier, tailscale, nebula) 
- set an order of priority 
- enable speedtesting the URLs and choosing the best connection if multiple are detected as available 
- enable pinning URL selections to wifi SSIDs. Each URL can have multiple SSIDs; each SSID can have multiple URLs 
- how it works: NetworkManager's Dispatcher daemon runs a script to cycle through the designated URLs list, and writes the determined URL to /etc/hosts
