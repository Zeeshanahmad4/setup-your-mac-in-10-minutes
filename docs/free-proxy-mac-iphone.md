# Free Proxy for Mac and iPhone Using a $4 Server You Already Have

Already paying about $4 a month for a small Linux server (VPS)? You can use it as a private proxy for your Mac and iPhone. There is no extra subscription, and websites see the server's IP address instead of yours.

| Device | Method | Extra app | What it covers |
|---|---|---|---|
| Mac | SSH SOCKS proxy | None, SSH is built into macOS | Browsers and apps that follow the Mac's proxy settings |
| iPhone | WireGuard | [WireGuard](https://www.wireguard.com/install/) (free) | The whole phone |

An iPhone has no built-in SSH proxy, so it uses WireGuard, a free and open-source VPN. WireGuard has a Mac app too, if you want to cover everything on your Mac.

**You need:** a server running Ubuntu or Debian, its IP address, and its login. In every command below, replace `SERVER_IP` with your server's address and `root` with your user name if it is different.

> **Keep it private.** Never put your server's IP address, password, `.key` files, WireGuard config or QR code in a public repo or screenshot.

## Mac: a free SOCKS proxy with SSH

### 1. Create a key, so you don't need the password each time

```bash
ssh-keygen -t ed25519 -f ~/.ssh/my-proxy
ssh-copy-id -i ~/.ssh/my-proxy.pub root@SERVER_IP
```

The second command asks for the server's password once.

### 2. Start the tunnel

```bash
ssh -N -D 127.0.0.1:10808 -i ~/.ssh/my-proxy -o ExitOnForwardFailure=yes -o ServerAliveInterval=15 root@SERVER_IP
```

It shows nothing while it works. Leave this window open.

### 3. Check it in a second terminal window

```bash
curl --socks5-hostname 127.0.0.1:10808 https://icanhazip.com
```

You should see your server's IP address.

### 4. Turn it on for your Mac

```bash
networksetup -setsocksfirewallproxy "Wi-Fi" 127.0.0.1 10808
```

You can also do it in **System Settings → Network → Wi-Fi → Details → Proxies → SOCKS proxy**.

### 5. Turn it off

```bash
networksetup -setsocksfirewallproxystate "Wi-Fi" off
```

Then press `Ctrl + C` in the tunnel window. **Always turn the setting off first.** If the tunnel stops while the setting is on, websites won't load.

## iPhone: a free VPN with WireGuard

### 1. Install WireGuard on the server

Log in with `ssh root@SERVER_IP`, then run:

```bash
apt update && apt install -y wireguard iptables qrencode
```

### 2. Create the keys and settings

Change `SERVER_IP` in the first line, then paste the whole block. If the server already uses WireGuard, stop here, because this replaces `wg0.conf`.

```bash
SERVER=SERVER_IP
umask 077
cd /etc/wireguard
wg genkey | tee server.key | wg pubkey > server.pub
wg genkey | tee phone.key | wg pubkey > phone.pub
NIC=$(ip route show default | awk '{print $5; exit}')

cat > wg0.conf <<EOF
[Interface]
Address = 10.8.0.1/24
ListenPort = 51820
PrivateKey = $(cat server.key)
PostUp = iptables -I FORWARD -i wg0 -j ACCEPT; iptables -I FORWARD -o wg0 -j ACCEPT; iptables -t nat -A POSTROUTING -s 10.8.0.0/24 -o $NIC -j MASQUERADE
PostDown = iptables -D FORWARD -i wg0 -j ACCEPT; iptables -D FORWARD -o wg0 -j ACCEPT; iptables -t nat -D POSTROUTING -s 10.8.0.0/24 -o $NIC -j MASQUERADE

[Peer]
PublicKey = $(cat phone.pub)
AllowedIPs = 10.8.0.2/32
EOF

cat > phone.conf <<EOF
[Interface]
PrivateKey = $(cat phone.key)
Address = 10.8.0.2/32
DNS = 1.1.1.1

[Peer]
PublicKey = $(cat server.pub)
Endpoint = $SERVER:51820
AllowedIPs = 0.0.0.0/0, ::/0
PersistentKeepalive = 25
EOF
```

### 3. Start it

```bash
echo 'net.ipv4.ip_forward = 1' > /etc/sysctl.d/99-wireguard.conf
sysctl --system
systemctl enable --now wg-quick@wg0
```

Open **UDP port 51820** in your provider's firewall, if it has one. If the server uses `ufw`, also run `ufw allow 51820/udp`.

### 4. Connect the iPhone

1. Install **WireGuard** from the App Store.
2. On the server, show the QR code: `qrencode -t ansiutf8 < /etc/wireguard/phone.conf`
3. In the app, tap **+ → Create from QR code** and scan it.
4. Turn the switch on, then open [icanhazip.com](https://icanhazip.com) in Safari. It should show your server's IP address.

To add another device, give it its own keys and its own address, such as `10.8.0.3`. Don't use one config on two devices at the same time.

## Fix common problems

| Problem | Try this |
|---|---|
| Mac: no websites load | The tunnel stopped. Turn the proxy setting off, then start again |
| Mac: "Address already in use" | A tunnel is already running. Close it, or use another port in every step |
| Mac: an app still shows your real IP | That app ignores proxy settings. Use WireGuard on the Mac instead |
| iPhone: connected, but nothing loads | Check that UDP port 51820 is open, and run `wg show` on the server. No "latest handshake" means the phone can't reach it |
| Slow | Pick a server closer to you. All traffic goes through it |

## Good to know

- **It is private, not anonymous.** Your provider knows the server is yours, and websites can still recognize you when you log in.
- **Some sites block server IPs** or show more captchas. Streaming services often do.
- **Check your provider's rules and traffic limit.** Follow local law and each website's terms.
- **Keep the server updated:** `apt update && apt upgrade`.

**Status:** these are the standard SSH and WireGuard steps. The full iPhone setup has not been tested on every server provider, so please open an issue if a step fails on yours.

[Back to the Mac setup guide](../README.md)
