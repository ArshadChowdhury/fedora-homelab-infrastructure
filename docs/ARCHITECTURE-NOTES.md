# Engineering Decisions & Troubleshooting Log

## 1. Decoupling Port 53 from `systemd-resolved` Without Breaking Host DNS
* **Problem:** Binding Pi-hole to host port `53` conflicts with Fedora's default `systemd-resolved` local stub listener (`127.0.0.53:53`).
* **Resolution:** Created `/etc/systemd/resolved.conf.d/pihole.conf` setting `DNSStubListener=no` while pinning host resolvers to `DNS=9.9.9.9 1.1.1.1`.

## 2. OpenSSH Drop-In Precedence (`00-hardening.conf`)
* **Problem:** OpenSSH evaluates `sshd_config.d/*.conf` in lexical order and honors the first matching directive.
* **Resolution:** Prefixed the security drop-in as `00-hardening.conf` so `PermitRootLogin no` and `PasswordAuthentication no` override distribution defaults.

## 3. SELinux Context Relabeling on Container Bind Mounts
* **Problem:** With SELinux in `Enforcing` mode, bind-mounted files fail with permission errors unless relabeled for container access.
* **Resolution:** Applied `:ro,Z` on bind mounts in `docker-compose.yml` to preserve SELinux confinement without disabling enforcement.
