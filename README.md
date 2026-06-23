# Linux System Monitor Scripts

Linux System Monitor Scripts is a small Bash-based monitoring toolkit for checking system resource usage from the terminal. It includes a polished dashboard script and a simpler discussion/demo version for explaining the monitoring logic.

## What It Monitors

- CPU usage
- RAM usage
- Root disk usage
- System uptime
- Network interface summary
- Important service status
- Warning and critical alerts
- Optional alert logging under `/tmp`

## Scripts

| Script | Purpose |
| --- | --- |
| `sysmonitor_improved.sh` | Full dashboard with colors, progress bars, service checks, alert thresholds, and log mode. |
| `sysmonitor_simple_discussion.sh` | Shorter version designed for quick demos and code explanation. |

## Requirements

- Linux shell environment
- Bash
- Common system tools: `top`, `free`, `df`, `uptime`, `ip`
- Optional: `ifconfig`, `systemctl`

## Usage

Make the scripts executable:

```bash
chmod +x sysmonitor_improved.sh sysmonitor_simple_discussion.sh
```

Run the improved dashboard:

```bash
./sysmonitor_improved.sh
```

Run the improved script in logging mode:

```bash
./sysmonitor_improved.sh --log
```

Run the simple demo version:

```bash
./sysmonitor_simple_discussion.sh
```

Stop either script with `Ctrl+C`.

## Alert Thresholds

The improved script reports warnings and critical alerts for high CPU, memory, and disk usage:

- CPU warning at 70%, critical at 90%
- RAM warning at 75%, critical at 90%
- Disk warning at 80%, critical at 95%

## Notes

- Logs are written to `/tmp/sysmonitor.log` or `/tmp/simple_sysmonitor.log`.
- Service checks default to `sshd` and `cron` in the improved script.
- Some service status checks may require a Linux distribution that uses `systemctl`.
