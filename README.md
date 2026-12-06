<h1 align="center">NetPulse</h1>
<h3 align="center">Campus Wi-Fi and data-usage monitor</h3>

<p align="center">
<pre align="center">
  _   _      _   ___      _          
 | \ | | ___| |_| _ \_  _| |___ ___  
 |  \| |/ -_)  _|  _/ || | (_-&lt;/ -_) 
 |_|\_|\___|\___|_|   \_,_|_/__/\___| 
</pre>
</p>
<p align="center">
  <b>NetPulse</b> is an easy to use & powerful network utility.<br>
  Monitor your connection and track your data usage right from the terminal.<br><br>
  <i><b>Note:</b> This tool is specifically built for VIT students to monitor campus Wi-Fi.</i>
</p>

<p align="center">
  <a href="#features"><b>Features</b></a> - 
  <a href="#installation"><b>Installation</b></a> - 
  <a href="https://github.com/ryanfer123/NetPulse/issues"><b>Report Bug</b></a> - 
  <a href="https://github.com/ryanfer123/NetPulse/issues"><b>Request a Feature</b></a>
</p>

<p align="center">
  <a href="https://github.com/ryanfer123/NetPulse">
    <img src="https://img.shields.io/badge/Get_it_on-GitHub-181717?style=for-the-badge&logo=github&logoColor=white" alt="Get it on GitHub" />
  </a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-000000?style=for-the-badge&logo=apple&logoColor=white" alt="macOS" />
  <img src="https://img.shields.io/badge/Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black" alt="Linux" />
  <img src="https://img.shields.io/badge/Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white" alt="Bash" />
  <img src="https://img.shields.io/github/stars/ryanfer123/NetPulse?style=for-the-badge&color=ffb3b3" alt="Stars" />
  <img src="https://img.shields.io/github/issues/ryanfer123/NetPulse?style=for-the-badge&color=ffcccc" alt="Issues" />
</p>

<br>

### Features
- **Background Usage Monitor**: Runs as a LaunchAgent on macOS or a user systemd service on Linux to notify you when you exceed your data limit.
- **Menu Bar Plugin**: Generate a macOS (SwiftBar) or Linux (Argos) plugin to view status and data usage straight from the menu bar!
- **Smart WiFi Scanner**: Scan nearby access points and get recommendations on the strongest network to connect to.
- **Data Export**: Export your historical data usage to a CSV file for Excel/Numbers.
- **Fast Status Dashboard**: Real-time stats on your WiFi signal, SNR, channel, data usage, and latency.
- **Live Ping Monitor**: Trace packet loss and latency spikes in real-time.
- **Speed Test**: Built-in CLI speed test (using Cloudflare CDN) without requiring external packages.
- **Data Usage & History**: View daily download/upload totals and a 7-day historical sparkline graph directly from network interface counters.
- **Data Limits**: Get desktop notifications when you exceed a daily data limit.
- **Cross-Platform**: Zero external dependencies. Uses native system tools (`networksetup`, `ioreg`, `system_profiler` on macOS; `nmcli`, `ip` on Linux).

### Installation

Download `netpulse-wifi-5.0.10.tgz` and `SHA256SUMS.txt` from the [NetPulse v5.0.10 GitHub release](https://github.com/ryanfer123/NetPulse/releases/tag/v5.0.10). If you have an older version running, [stop it before upgrading](#upgrade-from-509-or-earlier).

From the download directory, verify the checksum and install the downloaded package:

```bash
shasum -a 256 -c SHA256SUMS.txt && npm install -g ./netpulse-wifi-5.0.10.tgz
```

On Linux, `sha256sum -c SHA256SUMS.txt` can be used in place of `shasum -a 256 -c SHA256SUMS.txt`.

**Use the GitHub download, not the npm registry package.** The registry's `netpulse-wifi` install still selects v5.0.9, which does not include the login safety fix.

**Manual Installation (No Node/NPM required):**
If you don't have Node installed, you can simply clone and link the bash script:

```bash
git clone https://github.com/ryanfer123/NetPulse.git
cd NetPulse
chmod +x netpulse.sh
mkdir -p ~/.local/bin
ln -sf $(pwd)/netpulse.sh ~/.local/bin/netpulse
```

### Upgrade from 5.0.9 or earlier

Run `netpulse uninstall` with your current installation and close any running NetPulse dashboards or manually started daemons **before** upgrading. Old processes or manual copies do not become safe just because a new CLI is installed. If you imported a menu-bar script, regenerate it with the new CLI. Use VIT’s official sign-in screen. If you used auto-login, consider changing that password through VIT.

The update does not automatically delete older saved credentials. If you no longer need them, remove NetPulse’s saved Wi-Fi username and password in Keychain Access on macOS, or remove those entries from `~/.netpulse-credentials` on Linux. The optional old usage limit can still be read separately.

### Setup

No campus credentials are needed. To configure optional usage alerts:

```bash
netpulse setup
```

### Usage
Run `netpulse` to open the interactive menu, or use direct commands:

```bash
netpulse                # Open interactive menu
netpulse setup          # Set an optional daily data limit
netpulse login          # Show official sign-in guidance
netpulse logout         # Show official portal guidance
netpulse status         # Print detailed network status
netpulse scan           # Smart WiFi Scanner
netpulse speedtest      # Run a quick ping/download/upload test
netpulse ping           # Live connection monitor
netpulse data           # View data usage stats & history
netpulse export         # Export data usage to CSV
netpulse dashboard      # Open live-updating network monitor
netpulse install        # Install the background usage monitor
netpulse uninstall      # Remove the background daemon
netpulse logs           # View logs from the background daemon
netpulse menubar        # Print macOS/Linux menubar plugin code
netpulse faq            # Troubleshooting & common questions
```

### FAQ

**Q: How do I sign in?**
**A:** Use VIT’s official Wi-Fi sign-in screen. NetPulse does not submit your password.

**Q: It says "Offline" but I have internet.**  
**A:** NetPulse checks Google, Apple, and Cloudflare to detect internet. Some networks or hotspots may block these. Try running `netpulse status` for a detailed check.

**Q: What is the daily data limit?**  
**A:** During setup, you can set a limit in MB (e.g. `500`). The daemon will send a desktop notification when you exceed it. Leave blank during setup to disable.
