# Fedora Server Homelab Infrastructure

Production-style self-hosted Linux infrastructure built on **Fedora 45 Server Edition** using Infrastructure-as-Code (IaC), reverse proxying with internal TLS, local DNS, encrypted mesh VPN access, and automated backups.

## Architecture & Traffic Flow

```mermaid
flowchart LR
    Client[LAN Workstation] -->|DNS :53| Pihole[Pi-hole Container]
    Client -->|HTTPS :443<br/>status.home.arpa / dns.home.arpa| Caddy[Caddy Reverse Proxy]
    Client -->|SSH :22 Ed25519| Host[Fedora 45 Server<br/>192.168.0.190/24]
    Client -->|HTTPS :9090| Cockpit[Cockpit Web Console]
    Remote[Remote Devices] -->|WireGuard VPN| Tailscale[Tailscale Subnet Router<br/>192.168.0.0/24]

    subgraph Docker Bridge: homelab_net
        Caddy -->|HTTP :3001| Kuma[Uptime Kuma]
        Caddy -->|HTTP :80| Pihole
    end

    Pihole -->|Upstream DNS| Quad9[9.9.9.9 / 1.1.1.1]
```

## Deployed Stack

| Layer | Technology | Purpose |
| :--- | :--- | :--- |
| **Host OS & Admin** | Fedora 45 Server (Headless) + Cockpit | Minimal attack surface, low RAM footprint, browser-based system administration (`:9090`) |
| **Networking** | NetworkManager (`nmcli`), Static IPv4 | Deterministic LAN addressing (`192.168.0.190/24` on `enp3s0`) |
| **Security & MAC** | SELinux (Enforcing), `firewalld`, OpenSSH | Mandatory Access Control (`:ro,Z` volume relabeling), strict service allowlist, Ed25519 key-only SSH |
| **Container Runtime** | Docker Engine + Docker Compose v2 | Declarative service orchestration on an isolated `homelab_net` bridge network |
| **Reverse Proxy** | Caddy 2 (`tls internal`) | Automatic internal HTTPS certificates and reverse proxying for `.home.arpa` domains |
| **Local DNS** | Pi-hole (Docker) | Network-wide DNS sinkhole and authoritative local DNS records (`*.home.arpa`) |
| **Monitoring** | Uptime Kuma | Continuous HTTP(S) health checks and uptime telemetry for internal services |
| **VPN & Backups** | Tailscale, Bash + `cron` | Encrypted mesh remote access (`192.168.0.0/24` subnet router) and nightly SQLite-safe backups |
